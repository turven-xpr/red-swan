import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

/// Synthesized bookshelf sound effects matching the React `createBookSounds()`
/// design — built from in-memory PCM WAV buffers so zero audio assets are
/// required.
///
/// - [pull]: dry finger tick + rising cloth-on-wood friction + papery thump.
/// - [push]: darkening friction sweep + woody seating tock.
/// - [tap]: soft dry spine-riffle tick, rate-limited to 45 ms.
class BookSounds {
  BookSounds({
    this.enabled = true,
    this.masterGain = 0.24,
  });

  final bool enabled;
  final double masterGain;

  static const int _sampleRate = 22050;
  static const int _minTapGapMs = 45;
  static const double _landAt = 0.20;
  static const double _seatAt = 0.22;

  AudioPlayer? _slidePlayer;
  AudioPlayer? _tapPlayer;
  Uint8List? _pullWav;
  Uint8List? _pushWav;
  final List<Uint8List> _tapWavs = [];
  final math.Random _rng = math.Random();
  DateTime _lastTap = DateTime.fromMillisecondsSinceEpoch(0);
  bool _disposed = false;

  void pull() {
    if (!enabled || _disposed) return;
    _pullWav ??= _encodeWav(_renderPull());
    _playBytes(_slidePlayer ??= _createPlayer(), _pullWav!);
  }

  void push() {
    if (!enabled || _disposed) return;
    _pushWav ??= _encodeWav(_renderPush());
    _playBytes(_slidePlayer ??= _createPlayer(), _pushWav!);
  }

  void tap() {
    if (!enabled || _disposed) return;
    final now = DateTime.now();
    if (now.difference(_lastTap).inMilliseconds < _minTapGapMs) return;
    _lastTap = now;

    if (_tapWavs.length < 4) {
      _tapWavs.add(_encodeWav(_renderTap()));
    }
    final wav = _tapWavs[_rng.nextInt(_tapWavs.length)];
    _playBytes(_tapPlayer ??= _createPlayer(), wav);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _slidePlayer?.dispose();
    _tapPlayer?.dispose();
    _slidePlayer = null;
    _tapPlayer = null;
  }

  AudioPlayer _createPlayer() {
    final player = AudioPlayer();
    player.setReleaseMode(ReleaseMode.stop);
    return player;
  }

  Future<void> _playBytes(AudioPlayer player, Uint8List wav) async {
    try {
      await player.stop();
      await player.play(BytesSource(wav, mimeType: 'audio/wav'));
    } catch (_) {
      // Fail silently on platforms/environments where audio output is blocked.
    }
  }

  Float32List _renderPull() {
    const duration = 0.56;
    final out = Float32List((_sampleRate * duration).ceil());
    final white = _whiteNoise(0.5);
    final friction = _frictionNoise(0.6);

    // 1. Finger catches spine: dry high-pass tick.
    _mixNoiseBurst(
      out,
      white,
      at: 0.0,
      type: _FilterType.highpass,
      freqStart: 3200,
      q: 0.8,
      attack: 0.001,
      decay: 0.012,
      gain: 0.30,
    );
    // 2. Book drags out, brightening as it frees from neighbours.
    _mixNoiseBurst(
      out,
      friction,
      at: 0.008,
      type: _FilterType.bandpass,
      freqStart: 850,
      freqEnd: 2000,
      q: 0.7,
      attack: 0.05,
      decay: 0.17,
      gain: 0.75,
    );
    // 3. Cover lands face-on: soft, papery, slightly hollow.
    _mixNoiseBurst(
      out,
      white,
      at: _landAt,
      type: _FilterType.lowpass,
      freqStart: 1100,
      q: 0.5,
      attack: 0.002,
      decay: 0.06,
      gain: 0.45,
    );
    _mixSineBody(out, at: _landAt, frequency: 190, decay: 0.07, gain: 0.22);
    return out;
  }

  Float32List _renderPush() {
    const duration = 0.56;
    final out = Float32List((_sampleRate * duration).ceil());
    final white = _whiteNoise(0.5);
    final friction = _frictionNoise(0.6);

    // 1. Slides back in, darkening between neighbours.
    _mixNoiseBurst(
      out,
      friction,
      at: 0.0,
      type: _FilterType.bandpass,
      freqStart: 1800,
      freqEnd: 750,
      q: 0.7,
      attack: 0.04,
      decay: 0.17,
      gain: 0.65,
    );
    // 2. Seats with a woody tock.
    _mixNoiseBurst(
      out,
      white,
      at: _seatAt,
      type: _FilterType.highpass,
      freqStart: 2200,
      q: 0.8,
      attack: 0.001,
      decay: 0.01,
      gain: 0.35,
    );
    _mixNoiseBurst(
      out,
      white,
      at: _seatAt,
      type: _FilterType.lowpass,
      freqStart: 600,
      q: 0.6,
      attack: 0.002,
      decay: 0.08,
      gain: 0.75,
    );
    _mixSineBody(out, at: _seatAt, frequency: 115, decay: 0.09, gain: 0.40);
    return out;
  }

  Float32List _renderTap() {
    const duration = 0.12;
    final out = Float32List((_sampleRate * duration).ceil());
    final friction = _frictionNoise(0.2);

    _mixNoiseBurst(
      out,
      friction,
      at: 0.0,
      type: _FilterType.bandpass,
      freqStart: 2600 + _rng.nextDouble() * 900,
      freqEnd: 1800,
      q: 0.8,
      attack: 0.004,
      decay: 0.04,
      gain: 0.30,
    );
    return out;
  }

  Float32List _whiteNoise(double seconds) {
    final len = (_sampleRate * seconds).ceil();
    final data = Float32List(len);
    for (var i = 0; i < len; i++) {
      data[i] = _rng.nextDouble() * 2 - 1;
    }
    return data;
  }

  /// Stick-slip friction grain mimicking cloth juddering across wood.
  Float32List _frictionNoise(double seconds) {
    final len = (_sampleRate * seconds).ceil();
    final data = Float32List(len);
    final grain = math.max(1, (_sampleRate * 0.003).round());
    var target = 0.6;
    var amp = 0.6;
    for (var i = 0; i < len; i++) {
      if (i % grain == 0) {
        target = _rng.nextDouble() < 0.06 ? 1.5 : 0.3 + _rng.nextDouble() * 0.7;
      }
      amp += (target - amp) * 0.02;
      data[i] = (_rng.nextDouble() * 2 - 1) * amp;
    }
    return data;
  }

  void _mixNoiseBurst(
    Float32List out,
    Float32List source, {
    required double at,
    required _FilterType type,
    required double freqStart,
    double? freqEnd,
    required double q,
    required double attack,
    required double decay,
    required double gain,
  }) {
    final startIdx = (at * _sampleRate).round();
    final peakAt = at + attack;
    final endAt = peakAt + decay * 1.6;
    final totalSamples = ((endAt - at) * _sampleRate).round();
    final maxOffset = math.max(0, source.length - totalSamples - 1);
    final offset = maxOffset > 0 ? _rng.nextInt(maxOffset) : 0;

    final tau = decay / 3.0;
    var x1 = 0.0;
    var x2 = 0.0;
    var y1 = 0.0;
    var y2 = 0.0;

    for (var i = 0; i < totalSamples; i++) {
      final outIdx = startIdx + i;
      if (outIdx >= out.length) break;

      final t = i / _sampleRate;
      final env = t < attack
          ? (attack > 0 ? gain * (t / attack) : gain)
          : gain * math.exp(-(t - attack) / tau);

      final sweepProgress =
          (freqEnd != null && decay > 0) ? (t / (attack + decay)).clamp(0.0, 1.0) : 0.0;
      final freq = freqEnd != null
          ? freqStart * math.pow(freqEnd / freqStart, sweepProgress).toDouble()
          : freqStart;

      // RBJ biquad filter coefficients
      final w0 = 2.0 * math.pi * (freq / _sampleRate).clamp(0.001, 0.45);
      final cosW0 = math.cos(w0);
      final sinW0 = math.sin(w0);
      final alpha = sinW0 / (2.0 * q);

      double b0;
      double b1;
      double b2;
      switch (type) {
        case _FilterType.lowpass:
          b0 = (1.0 - cosW0) / 2.0;
          b1 = 1.0 - cosW0;
          b2 = (1.0 - cosW0) / 2.0;
          break;
        case _FilterType.highpass:
          b0 = (1.0 + cosW0) / 2.0;
          b1 = -(1.0 + cosW0);
          b2 = (1.0 + cosW0) / 2.0;
          break;
        case _FilterType.bandpass:
          b0 = alpha;
          b1 = 0.0;
          b2 = -alpha;
          break;
      }
      final a0 = 1.0 + alpha;
      final a1 = -2.0 * cosW0;
      final a2 = 1.0 - alpha;

      final x0 = source[offset + i];
      final y0 = (b0 / a0) * x0 +
          (b1 / a0) * x1 +
          (b2 / a0) * x2 -
          (a1 / a0) * y1 -
          (a2 / a0) * y2;

      x2 = x1;
      x1 = x0;
      y2 = y1;
      y1 = y0;

      out[outIdx] += (y0 * env * masterGain).toDouble();
    }
  }

  void _mixSineBody(
    Float32List out, {
    required double at,
    required double frequency,
    required double decay,
    required double gain,
  }) {
    final startIdx = (at * _sampleRate).round();
    final totalSamples = (decay * _sampleRate).ceil();
    var phase = 0.0;

    for (var i = 0; i < totalSamples; i++) {
      final outIdx = startIdx + i;
      if (outIdx >= out.length) break;

      final t = i / _sampleRate;
      final progress = (t / decay).clamp(0.0, 1.0);
      final currentFreq = frequency * math.pow(0.88, progress).toDouble();
      phase += 2.0 * math.pi * currentFreq / _sampleRate;

      final env = t < 0.003
          ? gain * (t / 0.003)
          : gain * math.exp(-((t - 0.003) / (decay / 5.0)));

      out[outIdx] += (math.sin(phase) * env * masterGain).toDouble();
    }
  }

  /// Encodes mono floating-point samples into a 16-bit PCM WAV byte buffer.
  Uint8List _encodeWav(Float32List samples) {
    final numSamples = samples.length;
    final dataSize = numSamples * 2;
    final bytes = ByteData(44 + dataSize);

    // RIFF header
    bytes.setUint8(0, 0x52); // R
    bytes.setUint8(1, 0x49); // I
    bytes.setUint8(2, 0x46); // F
    bytes.setUint8(3, 0x46); // F
    bytes.setUint32(4, 36 + dataSize, Endian.little);
    bytes.setUint8(8, 0x57); // W
    bytes.setUint8(9, 0x41); // A
    bytes.setUint8(10, 0x56); // V
    bytes.setUint8(11, 0x45); // E

    // fmt chunk
    bytes.setUint8(12, 0x66); // f
    bytes.setUint8(13, 0x6D); // m
    bytes.setUint8(14, 0x74); // t
    bytes.setUint8(15, 0x20); // ' '
    bytes.setUint32(16, 16, Endian.little); // PCM chunk size
    bytes.setUint16(20, 1, Endian.little); // PCM format
    bytes.setUint16(22, 1, Endian.little); // mono
    bytes.setUint32(24, _sampleRate, Endian.little);
    bytes.setUint32(28, _sampleRate * 2, Endian.little); // byte rate
    bytes.setUint16(32, 2, Endian.little); // block align
    bytes.setUint16(34, 16, Endian.little); // bits per sample

    // data chunk
    bytes.setUint8(36, 0x64); // d
    bytes.setUint8(37, 0x61); // a
    bytes.setUint8(38, 0x74); // t
    bytes.setUint8(39, 0x61); // a
    bytes.setUint32(40, dataSize, Endian.little);

    for (var i = 0; i < numSamples; i++) {
      final clamped = samples[i].clamp(-1.0, 1.0);
      bytes.setInt16(44 + i * 2, (clamped * 32767).round(), Endian.little);
    }

    return bytes.buffer.asUint8List();
  }
}

enum _FilterType { lowpass, highpass, bandpass }
