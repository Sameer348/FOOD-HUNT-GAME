// Synthesises every sound and the music loop from pure maths (no samples),
// so all audio is original. Run from the project root:
//   dart run tool/generate_audio.dart
//   afconvert -f m4af -d aac -b 64000 assets/audio/music.wav assets/audio/music.m4a && rm assets/audio/music.wav
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const sr = 44100;
final rng = Random(11);

void main() {
  Directory('assets/audio').createSync(recursive: true);
  _write('tap', _tap(), level: 0.5);
  _write('eat', _eat(), level: 0.5);
  _write('march', _march(), level: 0.45);
  _write('win', _win(), level: 0.8);
  _write('fail', _fail(), level: 0.6);
  _write('star', _star(), level: 0.6);
  _write('hint', _hint(), level: 0.5);
  _write('undo', _undo(), level: 0.45);
  _write('music', _music(), rate: 22050, level: 0.7);
  stdout.writeln('Audio written to assets/audio/');
}

Float64List _buf(double s) => Float64List((s * sr).round());

void _bell(Float64List o, double start, double f, double amp, double decay) {
  const parts = [1.0, 2.0, 3.01];
  const amps = [1.0, 0.25, 0.08];
  final s0 = (start * sr).round();
  final n = min(o.length - s0, (decay * 6 * sr).round());
  for (var i = 0; i < n; i++) {
    final t = i / sr;
    var v = 0.0;
    for (var p = 0; p < parts.length; p++) {
      v += amps[p] * sin(2 * pi * f * parts[p] * t) * exp(-t / (decay / (1 + p * 0.7)));
    }
    o[s0 + i] += amp * v * min(1.0, t / 0.002);
  }
}

/// Bubbly pop for buttons.
Float64List _tap() {
  final o = _buf(0.12);
  var ph = 0.0;
  for (var i = 0; i < o.length; i++) {
    final t = i / sr;
    ph += 2 * pi * (500 + 900 * t / 0.12) / sr;
    o[i] = sin(ph) * exp(-t / 0.03);
  }
  return o;
}

/// Tiny crunchy nibble.
Float64List _eat() {
  final o = _buf(0.09);
  for (var i = 0; i < o.length; i++) {
    final t = i / sr;
    final crunch = (rng.nextDouble() * 2 - 1) * exp(-t / 0.015);
    o[i] = 0.6 * crunch + 0.5 * sin(2 * pi * (900 - 3000 * t) * t) * exp(-t / 0.03);
  }
  return o;
}

/// Pitter-patter of little feet.
Float64List _march() {
  final o = _buf(0.5);
  for (var k = 0; k < 6; k++) {
    final s0 = (k * 0.08 * sr).round();
    for (var i = 0; i < (0.03 * sr).round() && s0 + i < o.length; i++) {
      final t = i / sr;
      o[s0 + i] += (rng.nextDouble() * 2 - 1) * 0.5 * exp(-t / 0.006) + 0.4 * sin(2 * pi * 300 * t) * exp(-t / 0.01);
    }
  }
  return o;
}

/// Happy major arpeggio and a sparkle chord.
Float64List _win() {
  final o = _buf(1.8);
  const arp = [523.25, 659.25, 783.99, 1046.5];
  for (var k = 0; k < arp.length; k++) {
    _bell(o, k * 0.1, arp[k], 0.45, 0.25);
  }
  for (final f in [1046.5, 1318.51, 1567.98]) {
    _bell(o, 0.45, f, 0.25, 0.5);
  }
  return o;
}

/// Sad slide down.
Float64List _fail() {
  final o = _buf(1.0);
  var ph = 0.0;
  for (var i = 0; i < o.length; i++) {
    final t = i / sr;
    ph += 2 * pi * (440 - 220 * t) / sr;
    o[i] = (sin(ph) + 0.3 * sin(2 * ph)) * exp(-t / 0.4) * (1 + 0.3 * sin(2 * pi * 7 * t));
  }
  return o;
}

Float64List _star() {
  final o = _buf(0.6);
  _bell(o, 0, 1318.51, 0.5, 0.12);
  _bell(o, 0.06, 1975.53, 0.4, 0.15);
  return o;
}

Float64List _hint() {
  final o = _buf(0.7);
  for (final (k, f) in [(0, 880.0), (1, 1108.73), (2, 1318.51)]) {
    _bell(o, k * 0.07, f, 0.35, 0.15);
  }
  return o;
}

Float64List _undo() {
  final o = _buf(0.3);
  _bell(o, 0, 783.99, 0.4, 0.06);
  _bell(o, 0.07, 587.33, 0.4, 0.08);
  return o;
}

/// Cheerful picnic tune in C major, rendered circularly so it loops seamlessly.
Float64List _music() {
  const rate = 22050;
  const beat = 60 / 112.0;
  const bars = 8;
  final len = (bars * 4 * beat * rate).round();
  final o = Float64List(len);
  void add(int i, double v) => o[i % len] += v;

  void note(double start, double f, double dur, double amp, {bool square = false}) {
    final s0 = (start * rate).round();
    final n = ((dur + 0.3) * rate).round();
    for (var i = 0; i < n; i++) {
      final t = i / rate;
      final env = min(1.0, t / 0.01) * (t < dur ? exp(-t / (dur * 1.5)) : exp(-dur / (dur * 1.5)) * exp(-(t - dur) / 0.05));
      final s = sin(2 * pi * f * t);
      final v = square ? (s >= 0 ? 0.6 : -0.6) * 0.5 + 0.5 * s : s + 0.2 * sin(4 * pi * f * t);
      add(s0 + i, amp * env * v);
    }
  }

  void hat(double start, double amp) {
    final s0 = (start * rate).round();
    for (var i = 0; i < (0.04 * rate).round(); i++) {
      add(s0 + i, amp * (rng.nextDouble() * 2 - 1) * exp(-i / rate / 0.01));
    }
  }

  // C – Am – F – G
  const bass = [130.81, 110.0, 87.31, 98.0];
  const chords = [
    [261.63, 329.63, 392.0],
    [220.0, 261.63, 329.63],
    [174.61, 220.0, 261.63],
    [196.0, 246.94, 293.66],
  ];
  const scale = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5];
  final r = Random(3);
  var idx = 2;
  for (var bar = 0; bar < bars; bar++) {
    final t0 = bar * 4 * beat;
    for (var b = 0; b < 4; b++) {
      note(t0 + b * beat, bass[bar % 4] * (b.isOdd ? 2 : 1), beat * 0.45, 0.22);
      for (final f in chords[bar % 4]) {
        note(t0 + b * beat + beat / 2, f, beat * 0.3, 0.05);
      }
      hat(t0 + b * beat + beat / 2, 0.05);
    }
    // Melody: a gentle random walk on the pentatonic-ish scale.
    for (var e = 0; e < 8; e++) {
      if (r.nextDouble() < 0.3 && e.isOdd) continue;
      idx = (idx + r.nextInt(3) - 1).clamp(0, scale.length - 1);
      note(t0 + e * beat / 2, scale[idx], beat * 0.4, 0.09, square: true);
    }
  }
  return o;
}

void _write(String name, Float64List data, {int rate = sr, double level = 0.9}) {
  var peak = 0.0;
  for (final v in data) {
    peak = max(peak, v.abs());
  }
  final gain = peak > 0 ? level / peak : 1.0;
  final dataLen = data.length * 2;
  final b = ByteData(44 + dataLen);
  void str(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      b.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  b.setUint32(4, 36 + dataLen, Endian.little);
  str(8, 'WAVEfmt ');
  b.setUint32(16, 16, Endian.little);
  b.setUint16(20, 1, Endian.little);
  b.setUint16(22, 1, Endian.little);
  b.setUint32(24, rate, Endian.little);
  b.setUint32(28, rate * 2, Endian.little);
  b.setUint16(32, 2, Endian.little);
  b.setUint16(34, 16, Endian.little);
  str(36, 'data');
  b.setUint32(40, dataLen, Endian.little);
  for (var i = 0; i < data.length; i++) {
    b.setInt16(44 + i * 2, (data[i] * gain * 32767).round().clamp(-32768, 32767), Endian.little);
  }
  File('assets/audio/$name.wav').writeAsBytesSync(b.buffer.asUint8List());
}
