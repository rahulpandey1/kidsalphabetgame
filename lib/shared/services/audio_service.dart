import 'dart:typed_data';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Musical note frequencies (Hz) — standard equal temperament
class _Note {
  static const double c4 = 261.63;
  static const double d4 = 293.66;
  static const double e4 = 329.63;
  static const double f4 = 349.23;
  static const double g4 = 392.00;
  static const double a4 = 440.00;
  static const double b4 = 493.88;
  static const double c5 = 523.25;
  static const double d5 = 587.33;
  static const double e5 = 659.25;
  static const double f5 = 698.46;
  static const double g5 = 783.99;
  static const double a5 = 880.00;
  static const double rest = 0;
}

/// Provides fun, musical sound effects for kids games.
/// All audio is synthesized in-memory — no asset files needed.
class AudioService {
  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _player2 = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();
  bool _enabled = true;
  bool _ttsInitialized = false;

  bool get enabled => _enabled;
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    if (!_enabled) {
      stopBackgroundMusic();
      _flutterTts.stop();
    } else {
      // If re-enabled, we could optionally restart BGM here, 
      // but let's keep it simple for now.
    }
  }
  
  Future<void> _initTts() async {
    if (_ttsInitialized) return;
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.2);
    _ttsInitialized = true;
  }

  /// Play a short tap/click sound.
  Future<void> playTap() => _playTone(frequency: 800, durationMs: 80, wave: _WaveType.sine);
  
  Future<void> playPhonetic(String letter) async {
    if (!_enabled) return;
    await _initTts();
    await _flutterTts.speak(letter);
  }

  /// Play a cheerful "ding" for correct answers.
  Future<void> playCorrect() async {
    if (!_enabled) return;
    try {
      await _player.play(AssetSource('audio/success.mp3'));
    } catch (_) {}
  }

  /// Play a soft low buzz for wrong answers.
  Future<void> playWrong() async {
    if (!_enabled) return;
    try {
      await _player.play(AssetSource('audio/error.mp3'));
    } catch (_) {}
  }

  /// Play a countdown tick.
  Future<void> playTick() => _playTone(frequency: 600, durationMs: 50, wave: _WaveType.sine);

  String _currentBgm = '';

  Future<void> playHomeMusic() async {
    if (!_enabled) return;
    if (_currentBgm == 'home') return;
    _currentBgm = 'home';
    try {
      await _player2.setReleaseMode(ReleaseMode.loop);
      await _player2.play(AssetSource('audio/bg_music.mp3'), volume: 0.2);
    } catch (_) {}
  }

  Future<void> playGameMusic() async {
    if (!_enabled) return;
    if (_currentBgm == 'game') return;
    _currentBgm = 'game';
    try {
      await _player2.setReleaseMode(ReleaseMode.loop);
      await _player2.play(AssetSource('audio/game_music.mp3'), volume: 0.2);
    } catch (_) {}
  }

  Future<void> stopBackgroundMusic() async {
    _currentBgm = '';
    await _player2.stop();
  }

  Future<void> pauseBackgroundMusic() async {
    await _player2.pause();
  }

  Future<void> resumeBackgroundMusic() async {
    if (!_enabled) return;
    await _player2.resume();
  }

  /// Ode to Joy melody — recognizable existing song 🎵
  Future<void> playWin() async {
    if (!_enabled) return;
    // E E F G | G F E D | C C D E | E D D
    final melody = [
      (_Note.e5, 200), (_Note.e5, 200), (_Note.f5, 200), (_Note.g5, 200),
      (_Note.g5, 200), (_Note.f5, 200), (_Note.e5, 200), (_Note.d5, 200),
      (_Note.c5, 200), (_Note.c5, 200), (_Note.d5, 200), (_Note.e5, 200),
      (_Note.e5, 300), (_Note.d5, 100), (_Note.d5, 400),
    ];
    for (final (freq, dur) in melody) {
      if (freq > 0) await _playTone(frequency: freq, durationMs: dur, wave: _WaveType.sine);
      await Future.delayed(Duration(milliseconds: dur + 20));
    }
  }

  /// Triumphant fanfare for major rewards (unicorn/rainbow unlock) 🎺
  Future<void> playCelebration() async {
    if (!_enabled) return;
    // Rising arpeggio then trill
    final fanfare = [
      (_Note.c4, 120), (_Note.e4, 120), (_Note.g4, 120), (_Note.c5, 200),
      (_Note.e5, 120), (_Note.g5, 120), (_Note.a5, 400),
    ];
    for (final (freq, dur) in fanfare) {
      await _playTone(frequency: freq, durationMs: dur, wave: _WaveType.triangle);
      await Future.delayed(Duration(milliseconds: dur + 30));
    }
    // Final sparkle trill
    for (int i = 0; i < 3; i++) {
      await _playTone(frequency: _Note.a5, durationMs: 80, wave: _WaveType.sine);
      await Future.delayed(const Duration(milliseconds: 100));
      await _playTone(frequency: _Note.g5, durationMs: 80, wave: _WaveType.sine);
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Sparkly chime for collecting a sticker/flower 🌟
  Future<void> playCollect() async {
    if (!_enabled) return;
    // Quick ascending sparkle
    final sparkle = [_Note.c5, _Note.e5, _Note.g5, _Note.c5 * 2];
    for (final freq in sparkle) {
      await _playTone(frequency: freq, durationMs: 80, wave: _WaveType.sine);
      await Future.delayed(const Duration(milliseconds: 70));
    }
  }

  /// Magical ascending scale for level up 🪄
  Future<void> playLevelUp() async {
    if (!_enabled) return;
    final scale = [_Note.c4, _Note.d4, _Note.e4, _Note.f4, _Note.g4, _Note.a4, _Note.b4, _Note.c5];
    for (final freq in scale) {
      await _playTone(frequency: freq, durationMs: 100, wave: _WaveType.triangle);
      await Future.delayed(const Duration(milliseconds: 90));
    }
  }

  /// Happy "boing" for balloon pop / fun interactions
  Future<void> playBoing() async {
    if (!_enabled) return;
    try {
      await _player.play(AssetSource('audio/pop.mp3'));
    } catch (_) {}
  }

  /// Pop sound for bubbles/balloons
  Future<void> playPop() async {
    if (!_enabled) return;
    try {
      await _player.play(AssetSource('audio/pop.mp3'));
    } catch (_) {}
  }

  // -----------  Internal synthesis  -----------

  Future<void> _playChord(List<double> frequencies, {required int durationMs}) async {
    if (!_enabled) return;
    try {
      const sampleRate = 22050;
      final numSamples = (sampleRate * durationMs / 1000).round();
      final samples = Int16List(numSamples);
      for (var i = 0; i < numSamples; i++) {
        final t = i / sampleRate;
        final envelope = _envelope(i, numSamples);
        double value = 0;
        for (final freq in frequencies) {
          value += sin(2 * pi * freq * t);
        }
        samples[i] = (value / frequencies.length * 32767 * 0.45 * envelope)
            .round()
            .clamp(-32768, 32767);
      }
      final wavBytes = _buildWav(samples, sampleRate);
      await _player.play(BytesSource(wavBytes));
    } catch (_) {}
  }

  Future<void> _playTone({
    required double frequency,
    required int durationMs,
    _WaveType wave = _WaveType.sine,
  }) async {
    if (!_enabled) return;
    try {
      const sampleRate = 22050;
      final numSamples = (sampleRate * durationMs / 1000).round();
      final samples = Int16List(numSamples);
      for (var i = 0; i < numSamples; i++) {
        final t = i / sampleRate;
        final envelope = _envelope(i, numSamples);
        final raw = _waveValue(wave, frequency, t);
        samples[i] = (raw * 32767 * 0.45 * envelope).round().clamp(-32768, 32767);
      }
      final wavBytes = _buildWav(samples, sampleRate);
      await _player.play(BytesSource(wavBytes));
    } catch (_) {}
  }

  double _waveValue(_WaveType type, double freq, double t) {
    switch (type) {
      case _WaveType.sine:
        return sin(2 * pi * freq * t);
      case _WaveType.square:
        return sin(2 * pi * freq * t) >= 0 ? 0.6 : -0.6;
      case _WaveType.triangle:
        final phase = (freq * t) % 1.0;
        return phase < 0.5 ? (4 * phase - 1) : (3 - 4 * phase);
    }
  }

  double _envelope(int sample, int total) {
    const fadeLen = 0.12;
    final fadeSamples = (total * fadeLen).round().clamp(1, total);
    if (sample < fadeSamples) return sample / fadeSamples;
    if (sample > total - fadeSamples) return (total - sample) / fadeSamples;
    return 1.0;
  }

  Uint8List _buildWav(Int16List samples, int sampleRate) {
    final dataSize = samples.length * 2;
    final fileSize = 44 + dataSize;
    final buffer = ByteData(fileSize);
    buffer.setUint8(0, 0x52); buffer.setUint8(1, 0x49);
    buffer.setUint8(2, 0x46); buffer.setUint8(3, 0x46);
    buffer.setUint32(4, fileSize - 8, Endian.little);
    buffer.setUint8(8, 0x57); buffer.setUint8(9, 0x41);
    buffer.setUint8(10, 0x56); buffer.setUint8(11, 0x45);
    buffer.setUint8(12, 0x66); buffer.setUint8(13, 0x6D);
    buffer.setUint8(14, 0x74); buffer.setUint8(15, 0x20);
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    buffer.setUint8(36, 0x64); buffer.setUint8(37, 0x61);
    buffer.setUint8(38, 0x74); buffer.setUint8(39, 0x61);
    buffer.setUint32(40, dataSize, Endian.little);
    for (var i = 0; i < samples.length; i++) {
      buffer.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return buffer.buffer.asUint8List();
  }

  void dispose() {
    _player.dispose();
    _player2.dispose();
  }
}

enum _WaveType { sine, square, triangle }
