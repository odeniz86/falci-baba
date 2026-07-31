import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../config/app_config.dart';

/// Rewarded ads — ödül alındıysa true.
class RewardedAdService {
  RewardedAd? _ad;
  bool _loading = false;
  Completer<void>? _loadCompleter;

  static String get _unitId => AdConfig.rewardedUnitId;

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  Future<void> preload() async {
    // Mock / emülatör denemesinde AdMob ağı yok — gereksiz hata logu üretme
    if (AppConfig.useMock) return;
    if (_ad != null) return;
    if (_loading) {
      await _loadCompleter?.future;
      return;
    }
    _loading = true;
    final completer = Completer<void>();
    _loadCompleter = completer;
    try {
      await RewardedAd.load(
        adUnitId: _unitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _ad = ad;
            _loading = false;
            if (!completer.isCompleted) completer.complete();
          },
          onAdFailedToLoad: (err) {
            debugPrint('Rewarded yüklenemedi: $err');
            _loading = false;
            if (!completer.isCompleted) completer.complete();
          },
        ),
      );
      await completer.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () {
          _loading = false;
        },
      );
    } catch (e) {
      debugPrint('Rewarded preload hata: $e');
      _loading = false;
      if (!completer.isCompleted) completer.complete();
    } finally {
      _loadCompleter = null;
    }
  }

  /// Reklamı gösterir; kapanana kadar bekler. Ödül alındıysa true.
  Future<bool> showForReward() async {
    if (_ad == null) await preload();
    final ad = _ad;
    if (ad == null) {
      // Emülatör / mock / reklam yok: akışı bozma
      if (kDebugMode || AppConfig.useMock) return true;
      return false;
    }

    var rewarded = false;
    final done = Completer<bool>();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!done.isCompleted) done.complete(rewarded);
        preload();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        debugPrint('Rewarded gösterilemedi: $e');
        a.dispose();
        if (!done.isCompleted) done.complete(false);
        preload();
      },
    );

    try {
      _ad = null;
      await ad.show(
        onUserEarnedReward: (_, __) {
          rewarded = true;
        },
      );
    } catch (e) {
      debugPrint('Rewarded show hata: $e');
      ad.dispose();
      if (!done.isCompleted) done.complete(false);
      preload();
      return false;
    }

    // show() genelde hemen döner; ödül + kapanmayı bekle
    return done.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () => rewarded,
    );
  }
}
