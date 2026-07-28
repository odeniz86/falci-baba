import 'dart:io';

import 'package:flutter/foundation.dart';

import 'app_config.dart';

/// AdMob kimlikleri — FALCI BABA (AdMob konsolu).
class AdConfig {
  static const _prodAppAndroid = 'ca-app-pub-4788084392546336~7016775966';
  static const _prodRewarded = 'ca-app-pub-4788084392546336/6442060890';
  static const _prodInterstitial = 'ca-app-pub-4788084392546336/8418441833';

  static const _testAppAndroid = 'ca-app-pub-3940256099942544~3347511713';
  static const _testRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const _testRewardedIos = 'ca-app-pub-3940256099942544/1712485313';
  static const _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const _testInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';

  /// İsteğe bağlı override: --dart-define=ADMOB_APP_ID=...
  static const String appIdAndroid = String.fromEnvironment(
    'ADMOB_APP_ID',
    defaultValue: _prodAppAndroid,
  );
  static const String rewardedId = String.fromEnvironment(
    'ADMOB_REWARDED_ID',
    defaultValue: _prodRewarded,
  );
  static const String interstitialId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: _prodInterstitial,
  );

  static bool get _useTestAds => kDebugMode || AppConfig.useMock;

  static bool get hasProdIds =>
      appIdAndroid.isNotEmpty &&
      rewardedId.isNotEmpty &&
      interstitialId.isNotEmpty;

  static String get androidAppId =>
      _useTestAds ? _testAppAndroid : appIdAndroid;

  static String get rewardedUnitId {
    if (_useTestAds) {
      return Platform.isAndroid ? _testRewardedAndroid : _testRewardedIos;
    }
    return rewardedId;
  }

  static String get interstitialUnitId {
    if (_useTestAds) {
      return Platform.isAndroid
          ? _testInterstitialAndroid
          : _testInterstitialIos;
    }
    return interstitialId;
  }
}
