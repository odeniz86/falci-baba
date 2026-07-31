/// Uygulama yapılandırması.
///
/// Deneme / emülatör:
/// `flutter run --dart-define=USE_MOCK=true`
///
/// Play / gerçek sürüm (AAB):
/// `flutter build appbundle --release --dart-define=USE_MOCK=false`
class AppConfig {
  /// Varsayılan false — yanlışlıkla mock’un Play’e girmesini engeller.
  /// Yerel deneme için açıkça USE_MOCK=true ver.
  static const bool useMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: false,
  );

  static const int dailyFreeQuota = 1;

  /// Ücretsiz hakların yenilenme periyodu.
  static const Duration quotaPeriod = Duration(hours: 24);

  /// Kahve falı gizli bekleme (ücretsiz). Kullanıcıya süre gösterilmez.
  static const Duration fortuneWait = Duration(minutes: 20);

  /// Premium / özel seans — daha kısa gizli bekleme.
  static const Duration fortuneWaitPremium = Duration(minutes: 7);

  /// TR pazarı: günlük hak + reklam ile ek hak.
  static const bool enforceDailyQuota = true;

  /// Standart kahve falında gönderilecek max görsel.
  static const int maxCupImages = 2;

  /// Özel seans max görsel.
  static const int maxSpecialCupImages = 2;

  static const String appName = 'FALCI BABA';
  static const String inviteLink = 'https://falcibaba.app';
  static const String entertainmentNote =
      'Bu uygulama eğlence ve ilham amaçlıdır; fal sonuçları kesin bilgi veya tavsiye değildir.';
}
