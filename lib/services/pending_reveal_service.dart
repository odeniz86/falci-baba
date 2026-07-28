import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/fal_reading.dart';

/// Geri sayım bitmeden / sonuç görülmeden uygulama kapanırsa fal kaybolmasın.
class PendingReveal {
  const PendingReveal({
    required this.reading,
    required this.revealAt,
  });

  final FalReading reading;
  final DateTime revealAt;

  bool get isReady => !DateTime.now().isBefore(revealAt);
  bool get needsRetake => reading.needsRetake;

  Map<String, dynamic> toJson() => {
        'reading': reading.toJson(),
        'revealAt': revealAt.toIso8601String(),
      };

  factory PendingReveal.fromJson(Map<String, dynamic> json) {
    return PendingReveal(
      reading: FalReading.fromJson(
        Map<String, dynamic>.from(json['reading'] as Map),
      ),
      revealAt: DateTime.parse(json['revealAt'] as String),
    );
  }
}

class PendingRevealService {
  static const _key = 'pending_reveal_v1';

  Future<void> save(FalReading reading, {required DateTime revealAt}) async {
    if (reading.needsRetake) {
      await clear();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final pending = PendingReveal(reading: reading, revealAt: revealAt);
    await prefs.setString(_key, jsonEncode(pending.toJson()));
  }

  Future<PendingReveal?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return PendingReveal.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      await clear();
      return null;
    }
  }

  /// Süre dolmuş, gösterilmeye hazır fal (retake değil).
  Future<FalReading?> loadReadyReading() async {
    final pending = await load();
    if (pending == null || pending.needsRetake) return null;
    if (!pending.isReady) return null;
    return pending.reading;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
