import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const sampleRate = 22050;

void main() {
  final directory = Directory('assets/audio')..createSync(recursive: true);
  _write(directory, 'bgm.wav', _bgm(16));
  _write(directory, 'click.wav', _tone(0.08, [880]));
  _write(directory, 'hit.wav', _hit(0.25));
  _write(directory, 'gameover.wav', _gameOver(0.8));
  stdout.writeln('Generated audio in ${directory.path}');
}

List<int> _bgm(double seconds) {
  const melody = [523.25, 659.25, 783.99, 659.25, 587.33, 698.46, 880.0, 698.46];
  final total = (seconds * sampleRate).round();
  return List<int>.generate(total, (i) {
    final time = i / sampleRate;
    final note = melody[(time * 4).floor() % melody.length];
    final bass = [130.81, 164.81, 196.0, 164.81][(time * 2).floor() % 4];
    final envelope = min(1.0, min(time % 0.25, 0.25 - time % 0.25) * 20);
    return ((sin(2 * pi * note * time) * 0.22 +
                sin(2 * pi * bass * time) * 0.16) * envelope * 32767).round();
  });
}

List<int> _tone(double seconds, List<double> frequencies) {
  final total = (seconds * sampleRate).round();
  return List<int>.generate(total, (i) {
    final time = i / sampleRate;
    final wave = frequencies.map((f) => sin(2 * pi * f * time)).reduce((a, b) => a + b) /
        frequencies.length;
    final envelope = exp(-time * 28);
    return (wave * envelope * 26000).round();
  });
}

List<int> _hit(double seconds) {
  final total = (seconds * sampleRate).round();
  final random = Random(8);
  return List<int>.generate(total, (i) {
    final time = i / sampleRate;
    final noise = random.nextDouble() * 2 - 1;
    final tone = sin(2 * pi * (130 - time * 280) * time);
    return ((noise * 0.45 + tone * 0.55) * exp(-time * 14) * 28000).round();
  });
}

List<int> _gameOver(double seconds) {
  const notes = [392.0, 330.0, 262.0, 196.0];
  final total = (seconds * sampleRate).round();
  return List<int>.generate(total, (i) {
    final time = i / sampleRate;
    final note = notes[min(3, (time / 0.2).floor())];
    return (sin(2 * pi * note * time) * exp(-time * 2.5) * 26000).round();
  });
}

void _write(Directory directory, String name, List<int> samples) {
  final data = BytesBuilder();
  for (final sample in samples) {
    final value = sample.clamp(-32768, 32767);
    data.addByte(value & 0xff);
    data.addByte((value >> 8) & 0xff);
  }
  final pcm = data.takeBytes();
  final header = BytesBuilder()
    ..add('RIFF'.codeUnits)
    ..add(_u32(36 + pcm.length))
    ..add('WAVE'.codeUnits)
    ..add('fmt '.codeUnits)
    ..add(_u32(16))
    ..add(_u16(1))
    ..add(_u16(1))
    ..add(_u32(sampleRate))
    ..add(_u32(sampleRate * 2))
    ..add(_u16(2))
    ..add(_u16(16))
    ..add('data'.codeUnits)
    ..add(_u32(pcm.length));
  File('${directory.path}/$name').writeAsBytesSync([...header.takeBytes(), ...pcm]);
}

List<int> _u16(int value) => [value & 0xff, (value >> 8) & 0xff];
List<int> _u32(int value) => [
      value & 0xff,
      (value >> 8) & 0xff,
      (value >> 16) & 0xff,
      (value >> 24) & 0xff,
    ];
