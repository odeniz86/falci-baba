import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../data/cup_symbols.dart';
import '../models/fal_context.dart';
import '../models/fal_reading.dart';
import 'mock_fal_service.dart';

class FalService {
  FalService({MockFalService? mock}) : _mock = mock ?? MockFalService();

  final MockFalService _mock;
  final _uuid = const Uuid();

  static const _brandingAssets = [
    'assets/branding/splash.png',
    'assets/branding/app_icon.png',
    'assets/img/falcibabahosgeldiniz.jpeg',
    'assets/img/falcibabaikon.jpeg',
  ];

  static const _retakeDefault =
      'Canım, bu karede fal bakılacak bir fincan ve telve göremedim. '
      'Fincanın içini net çekip tekrar dene.';

  Future<FalReading> readCup({
    required FalContext context,
    required List<File> imageFiles,
    bool special = false,
  }) async {
    final maxFiles = special ? 2 : 2;
    final files = imageFiles.where((f) => f.existsSync()).take(maxFiles).toList();
    if (files.isEmpty) {
      throw Exception('En az bir fotoğraf gerekli.');
    }

    String? assignedSymbolId;
    CupSymbol? pickSymbol() {
      final s = CupSymbolCatalog.pickForReading(
        focusName: context.focus.name,
        personName: context.name,
      );
      assignedSymbolId = s.id;
      return s;
    }

    for (final f in files) {
      if (await _isNonCupTestImage(f)) {
        return FalReading(
          id: _uuid.v4(),
          text: _retakeDefault,
          createdAt: DateTime.now(),
          context: context,
          imagePath: f.path,
          needsRetake: true,
          isSpecial: special,
        );
      }
    }

    if (AppConfig.useMock) {
      pickSymbol();
      return _mock.generate(
        context: context,
        imagePath: files.first.path,
        special: special,
        cupSymbolId: assignedSymbolId,
      );
    }

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        throw StateError('Giriş gerekli');
      }

      final storagePaths = <String>[];
      for (final file in files) {
        final storagePath =
            'cups/$uid/${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4()}.jpg';
        final ref = FirebaseStorage.instance.ref(storagePath);
        await ref.putFile(
          file,
          SettableMetadata(contentType: _guessMime(file.path)),
        );
        storagePaths.add(storagePath);
      }

      final callable = FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable(
        'readCoffeeFortune',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 90)),
      );
      final result = await callable.call(<String, dynamic>{
        'storagePath': storagePaths.first,
        'storagePaths': storagePaths,
        'context': context.toJson(),
        'tier': special ? 'special' : 'standard',
        'readingSeed': _uuid.v4(),
      });

      final data = Map<String, dynamic>.from(result.data as Map);
      final text = data['text'] as String? ?? '';
      final needsRetake = data['needsRetake'] as bool? ?? false;
      final sections = <String, String>{};
      final rawSections = data['sections'];
      if (rawSections is Map) {
        rawSections.forEach((k, v) {
          if (v != null) sections['$k'] = '$v';
        });
      }

      if (!needsRetake) pickSymbol();

      return FalReading(
        id: data['id'] as String? ?? _uuid.v4(),
        text: needsRetake ? _retakeMessage(text) : text,
        createdAt: DateTime.now(),
        context: context,
        imagePath: files.first.path,
        needsRetake: needsRetake,
        sections: sections,
        remainingQuota: (data['remaining'] as num?)?.toInt(),
        isSpecial: data['isSpecial'] as bool? ?? special,
        cupSymbolId: needsRetake ? null : assignedSymbolId,
      );
    } catch (e, st) {
      debugPrint('FalService Firebase hata: $e\n$st');
      rethrow;
    }
  }

  /// Tarot — yerel şablon (AI maliyeti yok).
  Future<FalReading> readTarot({
    required FalContext context,
    required List<String> cards,
    required String spread,
  }) async {
    return _mock.generateTarot(
      context: context,
      cards: cards,
      spread: spread,
    );
  }

  String _guessMime(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<bool> _isNonCupTestImage(File imageFile) async {
    final name = imageFile.path.toLowerCase();
    if (RegExp(r'cup_test_[123]\.jpe?g$').hasMatch(name) ||
        RegExp(r'test[123]\.jpe?g$').hasMatch(name)) {
      return false;
    }
    if (name.contains('test_fincan_degil') ||
        name.contains('ornek_fincan') ||
        name.contains('falcibabahosgeldiniz') ||
        name.contains('falcibabaikon') ||
        name.contains('splash.png') ||
        name.contains('app_icon.png')) {
      return true;
    }
    try {
      final bytes = await imageFile.readAsBytes();
      for (final asset in _brandingAssets) {
        final data = await rootBundle.load(asset);
        final assetBytes = data.buffer.asUint8List();
        if (bytes.length == assetBytes.length &&
            listEquals(bytes, Uint8List.fromList(assetBytes))) {
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  String _retakeMessage(String text) {
    final cleaned = text
        .replaceFirst(RegExp(r'^YENIDEN_CEKIM\s*', caseSensitive: false), '')
        .trim();
    return cleaned.isEmpty ? _retakeDefault : cleaned;
  }
}
