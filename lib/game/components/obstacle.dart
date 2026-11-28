import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../utils/constants.dart';
import '../snow_rush_game.dart';

class Obstacle extends SpriteComponent
    with CollisionCallbacks, HasGameReference<SnowRushGame> {
  Obstacle({required super.position, required this._asset})
    : super(
        size: Vector2.all(obstacleSize),
        anchor: Anchor.center,
      );

  static const _assets = [
    'obstacles/tree-removebg-preview.png',
    'obstacles/rock-removebg-preview.png',
    'obstacles/barrier-removebg-preview.png',
  ];
  static final Random _random = Random();
  static const double sizeInPixels = obstacleSize;
  final String _asset;

  static String get randomAsset => _assets[_random.nextInt(_assets.length)];

  @override
  Future<void> onLoad() async {
    sprite = await game.loadSprite(_asset);
    add(RectangleHitbox(
      size: size * 0.75,
      position: size * 0.125,
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= game.currentSpeed * dt;
    if (position.y < -size.y) removeFromParent();
  }
}
