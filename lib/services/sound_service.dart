import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Açılış, tuş ve bekleme müzikleri.
/// Asset → temp dosya yolu: Android emülatörde daha güvenilir.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  static const _prefKey = 'sound_enabled';

  static const openAsset = 'assets/sounds/mystic_open.mp3';
  static const tingAsset = 'assets/sounds/mystic_ting.mp3';
  static const waitingAsset = 'assets/sounds/mystic_waiting.mp3';

  AudioPlayer? _splash;
  AudioPlayer? _tap;
  AudioPlayer? _waiting;

  String? _openPath;
  String? _tingPath;
  String? _waitingPath;

  bool _enabled = true;
  bool _prefsLoaded = false;
  bool _filesReady = false;
  bool _sessionReady = false;

  bool get enabled => _enabled;

  Future<void> _ensureSession() async {
    if (_sessionReady) return;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));
      await session.setActive(true);
    } catch (e) {
      debugPrint('SoundService session: $e');
    }
    _sessionReady = true;
  }

  Future<String> _materialize(String asset) async {
    final data = await rootBundle.load(asset);
    final dir = await getTemporaryDirectory();
    final name = asset.split('/').last;
    final file = File('${dir.path}/falci_$name');
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file.path;
  }

  Future<void> _ensureFiles() async {
    if (_filesReady) return;
    _openPath = await _materialize(openAsset);
    _tingPath = await _materialize(tingAsset);
    _waitingPath = await _materialize(waitingAsset);
    _filesReady = true;
    debugPrint('SoundService files: $_openPath');
  }

  Future<void> init() async {
    if (!_prefsLoaded) {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_prefKey) ?? true;
      _prefsLoaded = true;
    }
    await _ensureSession();
    await _ensureFiles();
    _splash ??= AudioPlayer();
    _tap ??= AudioPlayer();
    _waiting ??= AudioPlayer();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, value);
    if (!value) {
      await stopAll();
    }
  }

  Future<void> stopAll() async {
    await stopWaiting();
    try {
      await _splash?.stop();
    } catch (_) {}
    try {
      await _tap?.stop();
    } catch (_) {}
  }

  Future<void> playSplash() async {
    if (!_enabled) return;
    try {
      await init();
      await stopWaiting();
      final p = _splash!;
      await p.stop();
      await p.setFilePath(_openPath!);
      await p.setVolume(1.0);
      await p.play();
    } catch (e, st) {
      debugPrint('SoundService playSplash HATA: $e\n$st');
    }
  }

  Future<void> playTap() async {
    if (!_enabled) return;
    try {
      await init();
      final p = _tap!;
      await p.stop();
      await p.setFilePath(_tingPath!);
      await p.setVolume(1.0);
      await p.play();
    } catch (e, st) {
      debugPrint('SoundService playTap HATA: $e\n$st');
    }
  }

  Future<void> startWaiting() async {
    if (!_enabled) return;
    try {
      await init();
      try {
        await _splash?.stop();
      } catch (_) {}
      final p = _waiting!;
      await p.stop();
      await p.setLoopMode(LoopMode.one);
      await p.setFilePath(_waitingPath!);
      await p.setVolume(0.9);
      await p.play();
    } catch (e, st) {
      debugPrint('SoundService startWaiting HATA: $e\n$st');
    }
  }

  Future<void> stopWaiting() async {
    try {
      await _waiting?.stop();
    } catch (_) {}
  }

  /// Ayarlardan manuel test.
  Future<String> testAll() async {
    try {
      await init();
      if (!_enabled) {
        await setEnabled(true);
      }
      await playTap();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await playSplash();
      return 'Sesler çalınıyor. Emülatör/telefon sesini aç.';
    } catch (e) {
      return 'Ses hatası: $e';
    }
  }

  Future<void> dispose() async {
    await _splash?.dispose();
    await _tap?.dispose();
    await _waiting?.dispose();
    _splash = null;
    _tap = null;
    _waiting = null;
  }
}
