import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

class DayNightFilter extends RectangleComponent {
  DayNightFilter({required Vector2 size})
      : super(
          position: Vector2.zero(),
          size: size,
          priority: 1,
          paint: Paint()..color = const Color(0x00000000),
        );

  static const _clear = Color(0x00000000);
  static const _dusk = Color(0x403B1D38); // target alpha ~0.25
  static const _night = Color(0x8C0A1128); // target alpha ~0.55

  final _stars = _NightStars()..priority = 2;

  @override
  Future<void> onLoad() async {
    await add(_stars);
    _updateColor(0);
  }

  void setScore(double score) {
    final phaseScore = score % 150;
    _updateColor(phaseScore);
    _stars.isNight = phaseScore >= 100 && phaseScore < 150;
  }

  void _updateColor(double phaseScore) {
    // Hold each phase, then interpolate around the boundaries to avoid abrupt
    // changes: day -> dusk -> night -> day.
    const fadeDuration = 4.0;
    Color color;
    if (phaseScore < 50 - fadeDuration) {
      color = _clear;
    } else if (phaseScore < 50 + fadeDuration) {
      color = Color.lerp(
        _clear,
        _dusk,
        ((phaseScore - (50 - fadeDuration)) / (2 * fadeDuration)).clamp(0, 1),
      )!;
    } else if (phaseScore < 100 - fadeDuration) {
      color = _dusk;
    } else if (phaseScore < 100 + fadeDuration) {
      color = Color.lerp(
        _dusk,
        _night,
        ((phaseScore - (100 - fadeDuration)) / (2 * fadeDuration)).clamp(0, 1),
      )!;
    } else if (phaseScore < 150 - fadeDuration) {
      color = _night;
    } else {
      color = Color.lerp(
        _night,
        _clear,
        ((phaseScore - (150 - fadeDuration)) / fadeDuration).clamp(0, 1),
      )!;
    }
    paint.color = color;
  }
}

class _NightStars extends PositionComponent {
  _NightStars() : super(position: Vector2.zero(), priority: 2);

  bool isNight = false;
  double _elapsed = 0;
  final Random _random = Random(9);
  final List<Vector2> _points = [];

  @override
  void onGameResize(Vector2 gameSize) {
    super.onGameResize(gameSize);
    size = gameSize;
    if (_points.isEmpty) {
      for (var i = 0; i < 48; i++) {
        _points.add(Vector2(_random.nextDouble() * gameSize.x, _random.nextDouble() * gameSize.y * 0.42));
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
  }

  @override
  void render(Canvas canvas) {
    if (!isNight) return;
    for (var i = 0; i < _points.length; i++) {
      final brightness = (sin(_elapsed * 2.4 + i * 1.7) + 1) * 0.35 + 0.3;
      final starPaint = Paint()..color = Color.fromRGBO(255, 255, 255, brightness);
      final point = _points[i];
      canvas.drawRect(Rect.fromLTWH(point.x, point.y, i % 4 == 0 ? 2 : 1, i % 4 == 0 ? 2 : 1), starPaint);
    }
  }
}
