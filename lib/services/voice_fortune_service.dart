import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Sesli fal iskeleti — TTS entegrasyonu sonra bağlanacak.
class VoiceFortuneService {
  final _player = AudioPlayer();

  Future<void> speakPlaceholder() async {
    // Prod: Cloud TTS / Gemini audio URL buraya gelecek.
    debugPrint('Sesli fal: TTS yakında');
    await _player.stop();
  }

  Future<void> dispose() => _player.dispose();
}
