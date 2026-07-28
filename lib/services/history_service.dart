import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/fal_reading.dart';

class HistoryService {
  static const _key = 'fal_history_v1';

  Future<List<FalReading>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((e) => FalReading.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> save(FalReading reading) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    list.insert(0, jsonEncode(reading.toJson()));
    // Son 50 fal
    final trimmed = list.take(50).toList();
    await prefs.setStringList(_key, trimmed);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
