import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/fal_context.dart';
import '../models/fal_focus.dart';

class ProfileService {
  static const _profileKey = 'fal_profile_v1';
  static const _onboardingKey = 'onboarding_done';
  static const _guestKey = 'guest_mode';

  Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> setOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  Future<bool> isGuest() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_guestKey) ?? false;
  }

  Future<void> setGuest(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guestKey, value);
  }

  Future<FalContext?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return null;
    return FalContext.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(FalContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(context.toJson()));
  }

  /// Profil yoksa veya isim boşsa verilen adı yazar; diğer alanları korur.
  Future<FalContext> ensureNameProfile(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty) {
      final existing = await loadProfile();
      if (existing != null) return existing;
      final fallback = const FalContext(name: 'Canım', focus: FalFocus.genel);
      await saveProfile(fallback);
      return fallback;
    }
    final existing = await loadProfile();
    if (existing == null) {
      final ctx = FalContext(name: cleaned, focus: FalFocus.genel);
      await saveProfile(ctx);
      return ctx;
    }
    if (existing.name.trim().isEmpty || existing.name.trim() == 'Canım') {
      final updated = FalContext(
        name: cleaned,
        birthYear: existing.birthYear,
        focus: existing.focus,
        intention: existing.intention,
        relationship: existing.relationship,
      );
      await saveProfile(updated);
      return updated;
    }
    return existing;
  }

  Future<void> clearAllLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    await prefs.remove(_onboardingKey);
    await prefs.remove(_guestKey);
    await prefs.remove('fal_history_v1');
    await prefs.remove('quota_date');
    await prefs.remove('quota_count');
    await prefs.remove('quota_bonus');
  }
}
