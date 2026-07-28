import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/fal_context.dart';
import '../models/fal_focus.dart';
import '../models/fal_reading.dart';
import '../models/relationship_status.dart';
import '../config/app_config.dart';
import '../config/subscription_plans.dart';
import '../services/auth_service.dart';
import '../services/billing_service.dart';
import '../services/fal_service.dart';
import '../services/history_service.dart';
import '../services/notification_service.dart';
import '../services/pending_reveal_service.dart';
import '../services/profile_service.dart';
import '../services/quota_service.dart';
import '../services/rewarded_ad_service.dart';
import '../models/expert_reader.dart';
import '../theme/app_theme.dart';
import '../theme/brand_theme.dart';

class AppState extends ChangeNotifier {
  AppState({
    ProfileService? profileService,
    HistoryService? historyService,
    QuotaService? quotaService,
    FalService? falService,
    AuthService? authService,
    RewardedAdService? rewardedAdService,
    BillingService? billingService,
  })  : _profileService = profileService ?? ProfileService(),
        _historyService = historyService ?? HistoryService(),
        _quotaService = quotaService ?? QuotaService(),
        _falService = falService ?? FalService(),
        _authService = authService ?? AuthService(),
        _rewardedAds = rewardedAdService ?? RewardedAdService(),
        _billing = billingService ?? BillingService();

  final ProfileService _profileService;
  final HistoryService _historyService;
  final QuotaService _quotaService;
  final FalService _falService;
  final AuthService _authService;
  final RewardedAdService _rewardedAds;
  final BillingService _billing;

  bool loading = true;
  bool onboardingDone = false;
  FalContext? profile;
  List<FalReading> history = [];
  int remainingQuota = 0;
  DateTime? quotaRenewAt;
  bool isPremium = false;
  String? premiumProductId;
  bool billingBusy = false;
  String? errorMessage;
  FalReading? lastReading;
  /// Süre dolmuş, henüz sonuç ekranında açılmamış fal.
  FalReading? readyUnseenReading;
  RitualKind ritual = RitualKind.coffee;

  AuthService get auth => _authService;
  RewardedAdService get rewardedAds => _rewardedAds;
  BillingService get billing => _billing;

  bool get needsLogin {
    if (AppConfig.useMock) return false;
    return !_authService.isLoggedIn;
  }

  Future<void> bootstrap({bool light = false}) async {
    loading = true;
    notifyListeners();
    onboardingDone = await _profileService.isOnboardingDone();
    profile = await _profileService.loadProfile();
    await syncProfileFromAuth();
    history = await _historyService.load();

    if (!light) {
      // Reklam yükünü açılışı kilitlemesin
      unawaited(_rewardedAds.preload());
      await _billing.init(onPremiumChanged: _applyPremium);
    }

    await _quotaService.refreshPremiumFlag();
    isPremium = await _quotaService.isPremium();

    if (_authService.isLoggedIn || AppConfig.useMock) {
      remainingQuota = await _quotaService.remaining();
      if (!light) await _syncQuotaRenewal();
    } else {
      remainingQuota = 0;
      quotaRenewAt = null;
    }
    await refreshPendingReveal();
    loading = false;
    notifyListeners();
  }

  Future<void> refreshPendingReveal() async {
    readyUnseenReading = await PendingRevealService().loadReadyReading();
    notifyListeners();
  }

  Future<void> clearPendingReveal() async {
    await PendingRevealService().clear();
    readyUnseenReading = null;
    notifyListeners();
  }

  Future<void> _syncQuotaRenewal() async {
    try {
      if (isPremium) {
        quotaRenewAt = null;
        await NotificationService.instance.cancelQuotaRenew();
        return;
      }
      final renewed = _quotaService.takeJustRenewedFlag();
      quotaRenewAt = await _quotaService.nextRenewalAt();
      if (renewed) {
        await NotificationService.instance.cancelQuotaRenew();
      } else if (quotaRenewAt != null) {
        await NotificationService.instance.scheduleQuotaRenew(quotaRenewAt!);
      }
    } catch (e) {
      debugPrint('kota yenileme bildirimi atlandı: $e');
    }
  }

  Future<void> _afterQuotaChange({DateTime? newPeriodEnd}) async {
    remainingQuota = await _quotaService.remaining();
    if (newPeriodEnd != null) {
      quotaRenewAt = newPeriodEnd;
      await NotificationService.instance.scheduleQuotaRenew(newPeriodEnd);
    } else {
      await _syncQuotaRenewal();
    }
  }

  Future<void> _applyPremium(bool premium, String? productId) async {
    isPremium = premium;
    premiumProductId = productId;
    await _quotaService.setPremium(premium);
    remainingQuota = await _quotaService.remaining();
    notifyListeners();
  }

  /// Auth displayName → lokal profil (isim boşsa).
  Future<void> syncProfileFromAuth() async {
    await _authService.syncDisplayNameToProfile();
    profile = await _profileService.loadProfile();
    notifyListeners();
  }

  String? get displayName {
    final p = profile?.name.trim();
    if (p != null && p.isNotEmpty && p != 'Canım') return p;
    final auth = _authService.currentUser?.displayName?.trim();
    if (auth != null && auth.isNotEmpty) return auth;
    if (p != null && p.isNotEmpty) return p;
    return null;
  }

  Future<void> completeOnboarding() async {
    await _profileService.setOnboardingDone();
    onboardingDone = true;
    notifyListeners();
  }

  Future<void> saveProfile({
    required String name,
    int? birthYear,
    required FalFocus focus,
    String intention = '',
    RelationshipStatus? relationship,
  }) async {
    final ctx = FalContext(
      name: name.trim(),
      birthYear: birthYear,
      focus: focus,
      intention: intention.trim(),
      relationship: relationship ??
          profile?.relationship ??
          RelationshipStatus.alone,
    );
    await _profileService.saveProfile(ctx);
    profile = ctx;
    notifyListeners();
  }

  Future<bool> canReadFortune() async {
    if (isPremium) return true;
    return _quotaService.canRead();
  }

  Future<String?> purchasePremium(SubscriptionPlan plan) async {
    billingBusy = true;
    errorMessage = null;
    notifyListeners();
    try {
      final ok = await _billing.buy(plan);
      if (!ok) {
        return _billing.lastError ?? 'Satın alma tamamlanamadı.';
      }
      // Mock: anında premium. Gerçek Play: purchaseStream _applyPremium çağırır.
      if (AppConfig.useMock) {
        await _applyPremium(true, plan.playProductId);
      }
      return null;
    } finally {
      billingBusy = false;
      notifyListeners();
    }
  }

  Future<String?> restorePremium() async {
    billingBusy = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _billing.restorePurchases(onPremiumChanged: _applyPremium);
      if (!isPremium && _billing.lastError != null) {
        return _billing.lastError;
      }
      if (!isPremium) {
        return 'Geri yüklenecek aktif abonelik bulunamadı.';
      }
      return null;
    } finally {
      billingBusy = false;
      notifyListeners();
    }
  }

  Future<FalReading?> readFortune(
    List<File> imageFiles, {
    bool special = false,
    ExpertReader? expert,
  }) async {
    errorMessage = null;
    var ctx = profile ??
        FalContext(
          name: displayName ?? 'Canım',
          focus: FalFocus.genel,
        );
    if (expert != null) {
      ctx = ctx.copyWith(
        readerName: expert.name,
        readerId: expert.id,
      );
    }

    if (!AppConfig.useMock && !_authService.isLoggedIn) {
      errorMessage = 'Fal bakmak için giriş yapmalısın.';
      notifyListeners();
      return null;
    }

    // Premium: özel fal / uzman seans serbest.
    if ((special || expert != null) && !isPremium) {
      errorMessage = 'Özel seans Premium üyeliğe özeldir.';
      notifyListeners();
      return null;
    }

    final allowed = isPremium || await _quotaService.canRead();
    if (!allowed) {
      errorMessage =
          'Bugünkü ücretsiz fal hakkın doldu. Reklam izleyerek hak kazanabilir, '
          'Premium ile sınırsız bakabilir veya yarın tekrar deneyebilirsin.';
      notifyListeners();
      return null;
    }

    if (imageFiles.isEmpty) {
      errorMessage = 'En az bir fincan fotoğrafı seç.';
      notifyListeners();
      return null;
    }

    try {
      final reading = await _falService.readCup(
        context: ctx,
        imageFiles: imageFiles,
        special: special || expert != null || isPremium,
      );
      if (!reading.needsRetake) {
        if (AppConfig.useMock && AppConfig.enforceDailyQuota && !isPremium) {
          final started = await _quotaService.consume();
          await _afterQuotaChange(newPeriodEnd: started);
        }
        await _historyService.save(reading);
        history = await _historyService.load();
      }
      if (reading.remainingQuota != null && !isPremium) {
        await _quotaService.applyServerRemaining(reading.remainingQuota);
        remainingQuota = reading.remainingQuota!;
        await _syncQuotaRenewal();
      } else if (!isPremium) {
        remainingQuota = await _quotaService.remaining();
        await _syncQuotaRenewal();
      } else {
        remainingQuota = await _quotaService.remaining();
      }
      lastReading = reading;
      notifyListeners();
      return reading;
    } catch (e) {
      errorMessage = _friendlyError(e);
      notifyListeners();
      return null;
    }
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('unauthenticated') ||
        msg.contains('Giriş gerekli') ||
        msg.contains('giriş yap')) {
      return 'Devam etmek için giriş yapmalısın.';
    }
    if (msg.contains('resource-exhausted') || msg.contains('kota')) {
      return 'Fal hakkın doldu. Reklam izleyerek hak kazanabilir veya Premium’a geçebilirsin.';
    }
    if (msg.contains('permission-denied') || msg.contains('izin')) {
      return 'Fotoğraf yüklenemedi. İnternetini kontrol edip tekrar dene.';
    }
    if (msg.contains('Fal sunucuya') || msg.contains('Firebase')) {
      return 'Fal sunucusuna ulaşılamadı. Biraz sonra tekrar dene.';
    }
    return 'Fal bakılırken bir sorun oluştu. Lütfen tekrar dene.';
  }

  Future<void> setRitual(RitualKind kind) async {
    ritual = kind;
    setActiveRitual(kind);
    notifyListeners();
  }

  Future<bool> watchAdForFortune() async {
    if (isPremium) return true;
    if (!AppConfig.useMock && !_authService.isLoggedIn) {
      errorMessage = 'Hak kazanmak için giriş yapmalısın.';
      notifyListeners();
      return false;
    }
    final ok = await _rewardedAds.showForReward();
    if (ok) {
      try {
        remainingQuota = await _quotaService.grantBonus(1);
        await _syncQuotaRenewal();
        notifyListeners();
      } catch (e) {
        errorMessage = _friendlyError(e);
        notifyListeners();
        return false;
      }
    }
    return ok;
  }

  Future<FalReading?> readTarot({
    required List<String> cards,
    required String spread,
    ExpertReader? expert,
  }) async {
    errorMessage = null;
    var ctx = profile ??
        FalContext(
          name: displayName ?? 'Canım',
          focus: FalFocus.genel,
        );
    if (expert != null) {
      ctx = ctx.copyWith(
        readerName: expert.name,
        readerId: expert.id,
      );
    }

    if (!AppConfig.useMock && !_authService.isLoggedIn) {
      errorMessage = 'Fal bakmak için giriş yapmalısın.';
      notifyListeners();
      return null;
    }

    if (expert != null && !isPremium) {
      errorMessage = 'Uzman falcı ile seans Premium’a özeldir.';
      notifyListeners();
      return null;
    }

    final allowed = isPremium || await _quotaService.canRead();
    if (!allowed) {
      errorMessage =
          'Bugünkü hakkın doldu. Reklam izleyerek hak kazanabilir veya Premium’a geçebilirsin.';
      notifyListeners();
      return null;
    }
    try {
      final reading = await _falService.readTarot(
        context: ctx,
        cards: cards,
        spread: spread,
      );
      if (AppConfig.useMock && AppConfig.enforceDailyQuota && !isPremium) {
        final started = await _quotaService.consume();
        await _afterQuotaChange(newPeriodEnd: started);
      }
      await _historyService.save(reading);
      history = await _historyService.load();
      if (reading.remainingQuota != null && !isPremium) {
        await _quotaService.applyServerRemaining(reading.remainingQuota);
        remainingQuota = reading.remainingQuota!;
        await _syncQuotaRenewal();
      } else {
        remainingQuota = await _quotaService.remaining();
        await _syncQuotaRenewal();
      }
      lastReading = reading;
      notifyListeners();
      return reading;
    } catch (e) {
      errorMessage = _friendlyError(e);
      notifyListeners();
      return null;
    }
  }

  Future<void> refreshQuota() async {
    remainingQuota = await _quotaService.remaining();
    isPremium = await _quotaService.isPremium();
    notifyListeners();
  }

  Future<void> deleteAccountAndData() async {
    await _authService.deleteAccountAndData();
    await _historyService.clear();
    await _billing.clearLocalPremium();
    await _quotaService.setPremium(false);
    profile = null;
    history = [];
    onboardingDone = false;
    remainingQuota = 0;
    isPremium = false;
    premiumProductId = null;
    lastReading = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    remainingQuota = 0;
    notifyListeners();
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _billing.dispose();
    super.dispose();
  }
}
