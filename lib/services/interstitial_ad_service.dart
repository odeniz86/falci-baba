import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../config/app_config.dart';

/// Kısa tam ekran reklam (interstitial) — rüya tabiri vb.
class InterstitialAdService {
  InterstitialAd? _ad;
  bool _loading = false;

  static String get _unitId => AdConfig.interstitialUnitId;

  Future<void> preload() async {
    if (AppConfig.useMock) return;
    if (_loading || _ad != null) return;
    _loading = true;
    await InterstitialAd.load(
      adUnitId: _unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
        },
        onAdFailedToLoad: (err) {
          debugPrint('Interstitial yüklenemedi: $err');
          _loading = false;
        },
      ),
    );
  }

  /// Kısa reklam. Emülatörde yüklenmezse debug'ta true.
  Future<bool> show() async {
    if (_ad == null) await preload();
    final ad = _ad;
    if (ad == null) {
      if (kDebugMode) return true;
      return false;
    }

    final done = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!done.isCompleted) done.complete(true);
        preload();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        if (!done.isCompleted) done.complete(false);
        preload();
      },
    );

    try {
      _ad = null;
      await ad.show();
    } catch (e) {
      debugPrint('Interstitial show hata: $e');
      ad.dispose();
      if (!done.isCompleted) done.complete(false);
      return false;
    }

    return done.future.timeout(
      const Duration(minutes: 3),
      onTimeout: () => true,
    );
  }
}
