import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../utils/constants.dart';
import '../snow_rush_game.dart';

class Obstacle extends SpriteComponent
    with CollisionCallbacks, HasGameReference<SnowRushGame> {
  Obstacle({required super.position, required this._asset})
    : super(
        size: sizeForAsset(_asset),
        anchor: Anchor.center,
        priority: 3,
      );

  static const _assets = <String>[
    'obstacles/tree-removebg-preview.png',
    'obstacles/rock-removebg-preview.png',
    'obstacles/barrier-removebg-preview.png',
    'obstacles/crsytal-removebg-preview.png',
    'obstacles/snowman-removebg-preview.png',
    'obstacles/warning-removebg-preview.png',
  ];
  static final Random _random = Random();
  static const double sizeInPixels = 84;
  final String _asset;

  static String get randomAsset => _assets[_random.nextInt(_assets.length)];

  static Vector2 sizeForAsset(String asset) {
    if (asset.contains('tree')) return Vector2(56, 78);
    if (asset.contains('snowman')) return Vector2(50, 56);
    if (asset.contains('crsytal')) return Vector2(46, 55);
    if (asset.contains('warning')) return Vector2(44, 55);
    if (asset.contains('barrier')) return Vector2(52, 53);
    if (asset.contains('rock')) return Vector2(46, 48);
    return Vector2.all(obstacleSize);
  }

  static ({Vector2 size, Vector2 offset}) _hitboxFor(String asset, Vector2 spriteSize) {
    if (asset.contains('snowman')) {
      final hitboxSize = Vector2(spriteSize.x * 0.68, spriteSize.y * 0.55);
      return (size: hitboxSize, offset: Vector2((spriteSize.x - hitboxSize.x) / 2, spriteSize.y * 0.38));
    }
    if (asset.contains('crsytal')) {
      final hitboxSize = Vector2(spriteSize.x * 0.58, spriteSize.y * 0.52);
      return (size: hitboxSize, offset: Vector2((spriteSize.x - hitboxSize.x) / 2, spriteSize.y * 0.4));
    }
    if (asset.contains('warning')) {
      final hitboxSize = Vector2(spriteSize.x * 0.75, spriteSize.y * 0.72);
      return (size: hitboxSize, offset: Vector2((spriteSize.x - hitboxSize.x) / 2, spriteSize.y * 0.16));
    }
    final ratio = asset.contains('tree') ? 0.62 : 0.72;
    final hitboxSize = spriteSize * ratio;
    return (size: hitboxSize, offset: (spriteSize - hitboxSize) / 2);
  }

  @override
  Future<void> onLoad() async {
    sprite = await game.loadSprite(_asset);
    final hitbox = _hitboxFor(_asset, size);
    add(RectangleHitbox(
      size: hitbox.size,
      position: hitbox.offset,
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= game.currentSpeed * dt;
    if (position.y < -size.y) removeFromParent();
  }
}
