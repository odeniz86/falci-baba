import 'package:cloud_functions/cloud_functions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

/// Kota: 24 saatlik dönem. Premium: sınırsız.
class QuotaService {
  static const _countKey = 'quota_count';
  static const _bonusKey = 'quota_bonus';
  static const _premiumKey = 'is_premium_v1';
  static const _periodEndKey = 'quota_period_end_ms';
  /// Eski takvim-gün anahtarı (göç).
  static const _legacyDateKey = 'quota_date';

  int? _cachedRemaining;
  bool _premium = false;
  DateTime? _cachedRenewAt;
  var _justRenewed = false;

  bool get isPremiumCached => _premium;
  DateTime? get cachedRenewAt => _cachedRenewAt;

  /// Son [remaining] çağrısında dönem yenilendiyse true (bir kez okunur).
  bool takeJustRenewedFlag() {
    final v = _justRenewed;
    _justRenewed = false;
    return v;
  }

  Future<void> refreshPremiumFlag() async {
    final prefs = await SharedPreferences.getInstance();
    _premium = prefs.getBool(_premiumKey) ?? false;
  }

  Future<bool> isPremium() async {
    await refreshPremiumFlag();
    return _premium;
  }

  Future<void> setPremium(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, value);
    _premium = value;
  }

  Future<int> remaining() async {
    if (!AppConfig.enforceDailyQuota) return 999;
    if (await isPremium()) return 999;
    if (AppConfig.useMock) return _localRemaining();

    try {
      final callable = FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('getQuota');
      final result = await callable.call();
      final data = Map<String, dynamic>.from(result.data as Map);
      final rem = (data['remaining'] as num?)?.toInt() ?? 0;
      _cachedRemaining = rem;
      final renewMs = (data['renewAt'] as num?)?.toInt();
      _cachedRenewAt =
          renewMs == null || renewMs <= 0 ? null : DateTime.fromMillisecondsSinceEpoch(renewMs);
      return rem;
    } catch (_) {
      return _cachedRemaining ?? 0;
    }
  }

  Future<DateTime?> nextRenewalAt() async {
    if (await isPremium()) return null;
    if (AppConfig.useMock) {
      await _localRemaining();
      return _cachedRenewAt;
    }
    await remaining();
    return _cachedRenewAt;
  }

  Future<bool> canRead() async {
    if (!AppConfig.enforceDailyQuota) return true;
    if (await isPremium()) return true;
    return (await remaining()) > 0;
  }

  /// Tüketir; yeni 24s dönem başladıysa bitiş zamanını döner.
  Future<DateTime?> consume() async {
    if (!AppConfig.enforceDailyQuota) return null;
    if (await isPremium()) return null;
    if (AppConfig.useMock) {
      final prefs = await SharedPreferences.getInstance();
      await _ensurePeriod(prefs);
      final used = prefs.getInt(_countKey) ?? 0;
      await prefs.setInt(_countKey, used + 1);
      var endMs = prefs.getInt(_periodEndKey);
      if (endMs == null) {
        endMs = DateTime.now()
            .add(AppConfig.quotaPeriod)
            .millisecondsSinceEpoch;
        await prefs.setInt(_periodEndKey, endMs);
        _cachedRenewAt = DateTime.fromMillisecondsSinceEpoch(endMs);
        return _cachedRenewAt;
      }
      _cachedRenewAt = DateTime.fromMillisecondsSinceEpoch(endMs);
      return null;
    }
    // Sunucu callable içinde tüketir; istemci yenileme bilgisini remaining ile alır.
    return null;
  }

  Future<int> grantBonus([int amount = 1]) async {
    if (await isPremium()) return 999;
    if (AppConfig.useMock) {
      final prefs = await SharedPreferences.getInstance();
      await _ensurePeriod(prefs);
      final bonus = prefs.getInt(_bonusKey) ?? 0;
      await prefs.setInt(_bonusKey, bonus + amount);
      // Dönem yoksa reklam hakkıyla da 24s pencereyi başlat
      if (prefs.getInt(_periodEndKey) == null) {
        final endMs = DateTime.now()
            .add(AppConfig.quotaPeriod)
            .millisecondsSinceEpoch;
        await prefs.setInt(_periodEndKey, endMs);
        _cachedRenewAt = DateTime.fromMillisecondsSinceEpoch(endMs);
      }
      return _localRemaining();
    }
    final callable = FirebaseFunctions.instanceFor(region: 'us-central1')
        .httpsCallable('grantAdBonus');
    final result = await callable.call(<String, dynamic>{'amount': amount});
    final data = Map<String, dynamic>.from(result.data as Map);
    final rem = (data['remaining'] as num?)?.toInt() ?? 0;
    _cachedRemaining = rem;
    final renewMs = (data['renewAt'] as num?)?.toInt();
    if (renewMs != null && renewMs > 0) {
      _cachedRenewAt = DateTime.fromMillisecondsSinceEpoch(renewMs);
    }
    return rem;
  }

  Future<void> applyServerRemaining(int? remaining) async {
    if (remaining != null) _cachedRemaining = remaining;
  }

  Future<int> _localRemaining() async {
    final prefs = await SharedPreferences.getInstance();
    await _ensurePeriod(prefs);
    final used = prefs.getInt(_countKey) ?? 0;
    final bonus = prefs.getInt(_bonusKey) ?? 0;
    return (AppConfig.dailyFreeQuota + bonus - used)
        .clamp(0, AppConfig.dailyFreeQuota + bonus);
  }

  Future<void> _ensurePeriod(SharedPreferences prefs) async {
    // Eski takvim-gün verisini 24s modele taşı
    final legacy = prefs.getString(_legacyDateKey);
    if (legacy != null && prefs.getInt(_periodEndKey) == null) {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      if (legacy != today) {
        await prefs.setInt(_countKey, 0);
        await prefs.setInt(_bonusKey, 0);
      } else {
        final endOfDay = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        ).add(const Duration(days: 1));
        await prefs.setInt(_periodEndKey, endOfDay.millisecondsSinceEpoch);
      }
      await prefs.remove(_legacyDateKey);
    }

    final endMs = prefs.getInt(_periodEndKey);
    if (endMs == null) {
      _cachedRenewAt = null;
      return;
    }
    final end = DateTime.fromMillisecondsSinceEpoch(endMs);
    if (DateTime.now().isBefore(end)) {
      _cachedRenewAt = end;
      return;
    }
    // 24 saat doldu → yenile
    await prefs.setInt(_countKey, 0);
    await prefs.setInt(_bonusKey, 0);
    await prefs.remove(_periodEndKey);
    _cachedRenewAt = null;
    _justRenewed = true;
  }
}
