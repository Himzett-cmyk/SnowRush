import 'package:flame/components.dart';
import 'package:flame/collisions.dart';

import '../../utils/constants.dart';
import 'obstacle.dart';
import '../snow_rush_game.dart';

class Player extends SpriteComponent
    with CollisionCallbacks, HasGameReference<SnowRushGame> {
  Player()
        : super(
          size: Vector2(playerWidth, playerHeight),
          anchor: Anchor.center,
          priority: 3,
        );

  int _direction = 0;
  double _invincibilityRemaining = 0;
  double _blinkElapsed = 0;
  bool isInvincible = false;
  static const String _straightSprite = 'player/lurus-removebg-preview.png';

  @override
  Future<void> onLoad() async {
    position = Vector2(game.size.x / 2, game.size.y * 0.22);
    sprite = await game.loadSprite('player/lurus-removebg-preview.png');
    add(RectangleHitbox(size: size * 0.7, position: size * 0.15));
  }

  void setDirection(int direction) {
    if (game.isGameOver) return;
    final nextDirection = direction.sign.toInt();
    if (_direction == nextDirection) return;

    _direction = nextDirection;
    if (_direction == 0) {
      game.loadSprite(_straightSprite).then((value) {
        sprite = value;
        if (isFlippedHorizontally) flipHorizontally();
      });
    } else {
      game.loadSprite('player/slide-kanan-removebg-preview.png').then((value) {
        sprite = value;
        if (_direction < 0) {
          flipHorizontally();
        } else if (isFlippedHorizontally) {
          flipHorizontally();
        }
      });
    }
  }

  void resetPosition() {
    _direction = 0;
    isInvincible = false;
    _invincibilityRemaining = 0;
    _blinkElapsed = 0;
    opacity = 1;
    position = Vector2(game.size.x / 2, game.size.y * 0.22);
    if (isFlippedHorizontally) flipHorizontally();
    game.loadSprite(_straightSprite).then((value) => sprite = value);
  }

  void startInvincibility() {
    isInvincible = true;
    _invincibilityRemaining = 1.5;
    _blinkElapsed = 0;
    opacity = 1;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isInvincible) {
      _invincibilityRemaining -= dt;
      _blinkElapsed += dt;
      opacity = (_blinkElapsed % 0.2) < 0.1 ? 0.25 : 1;
      if (_invincibilityRemaining <= 0) {
        isInvincible = false;
        opacity = 1;
      }
    }
    position.x = (position.x + _direction * playerSpeed * dt)
        .clamp(game.trackLeft + size.x / 2, game.trackRight - size.x / 2)
        .toDouble();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is Obstacle) game.playerHit(other);
  }
}
