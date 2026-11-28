import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/services.dart' show KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart' show KeyEventResult;
import 'package:flutter/foundation.dart' show ValueNotifier;

import 'components/player.dart';
import 'components/obstacle.dart';
import 'components/obstacle_spawner.dart';
import 'components/snow_background.dart';
import '../utils/constants.dart';

class SnowRushGame extends FlameGame
    with HasCollisionDetection, DragCallbacks, TapCallbacks, KeyboardEvents {
  Player? _player;
  late final SnowBackground _background;
  ObstacleSpawner? _spawner;
  _SideBounds? _sideBounds;
  bool isGameOver = false;
  bool isPlaying = false;
  bool isMainMenu = true;
  bool isPaused = false;
  int lives = 3;
  double score = 0;
  int bestScore = 0;
  double currentSpeed = baseSpeed;
  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> livesNotifier = ValueNotifier<int>(3);
  Player get player => _player!;
  double get trackWidth => size.x * trackWidthRatio;
  double get trackLeft => (size.x - trackWidth) / 2;
  double get trackRight => trackLeft + trackWidth;

  @override
  void update(double dt) {
    if (isPlaying && !isGameOver && !isPaused) {
      score += dt;
      final displayedScore = score.floor();
      if (displayedScore > bestScore) bestScore = displayedScore;
      scoreNotifier.value = displayedScore;
      currentSpeed = (baseSpeed + score * speedIncreasePerSecond)
          .clamp(baseSpeed, maxSpeed)
          .toDouble();
    }
    super.update(dt);
  }
  int _touchDirection = 0;
  int _keyboardDirection = 0;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    _background = SnowBackground();
    await add(_background);
  }

  void finishSplash() {
    overlays.remove('splash');
    overlays.add('mainMenu');
  }

  void endGame() {
    if (isGameOver) return;
    isGameOver = true;
    isPlaying = false;
    _player?.setDirection(0);
    pauseEngine();
    overlays.remove('hud');
    overlays.add('gameOver');
  }

  Future<void> startGame() async {
    overlays.remove('mainMenu');
    await _beginRun();
  }

  Future<void> restartGame() async {
    overlays.remove('pause');
    overlays.remove('gameOver');
    await _beginRun();
  }

  Future<void> _beginRun() async {
    for (final obstacle in children.whereType<Obstacle>().toList()) {
      obstacle.removeFromParent();
    }
    _player?.removeFromParent();
    _spawner?.removeFromParent();
    isMainMenu = false;
    isGameOver = false;
    isPaused = false;
    isPlaying = true;
    score = 0;
    scoreNotifier.value = 0;
    lives = 3;
    livesNotifier.value = lives;
    currentSpeed = baseSpeed;
    _player = Player();
    await add(_player!);
    _spawner = ObstacleSpawner();
    await add(_spawner!);
    _sideBounds?.removeFromParent();
    _sideBounds = _SideBounds();
    await add(_sideBounds!);
    overlays.remove('gameOver');
    overlays.remove('pause');
    overlays.add('hud');
    resumeEngine();
  }

  void pauseGame() {
    if (!isPlaying || isPaused) return;
    isPaused = true;
    pauseEngine();
    overlays.remove('hud');
    overlays.add('pause');
  }

  void playerHit(Obstacle obstacle) {
    if (!isPlaying || isPaused || isGameOver || player.isInvincible) return;
    obstacle.removeFromParent();
    lives = (lives - 1).clamp(0, 3);
    livesNotifier.value = lives;
    player.startInvincibility();
    if (lives == 0) endGame();
  }

  void resumeGame() {
    if (!isPaused) return;
    isPaused = false;
    overlays.remove('pause');
    overlays.add('hud');
    resumeEngine();
  }

  Future<void> returnToMainMenu() async {
    overlays.remove('gameOver');
    overlays.remove('pause');
    overlays.remove('hud');
    for (final obstacle in children.whereType<Obstacle>().toList()) {
      obstacle.removeFromParent();
    }
    _player?.removeFromParent();
    _spawner?.removeFromParent();
    _sideBounds?.removeFromParent();
    _player = null;
    _spawner = null;
    _sideBounds = null;
    isPlaying = false;
    isPaused = false;
    isGameOver = false;
    isMainMenu = true;
    score = 0;
    scoreNotifier.value = 0;
    lives = 3;
    livesNotifier.value = lives;
    currentSpeed = baseSpeed;
    overlays.add('mainMenu');
    resumeEngine();
  }

  @override
  void onTapDown(TapDownEvent event) {
    // Menu and game-state actions are handled by Flutter overlay buttons.
  }

  void _updatePlayerDirection() {
    if (isPlaying && !isPaused && !isGameOver) {
      player.setDirection(_keyboardDirection != 0 ? _keyboardDirection : _touchDirection);
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    if (!isPlaying || isPaused || isGameOver) return;
    super.onDragStart(event);
    _touchDirection = event.canvasPosition.x < size.x / 2 ? -1 : 1;
    _updatePlayerDirection();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (!isPlaying || isPaused || isGameOver) return;
    _touchDirection = event.canvasEndPosition.x < size.x / 2 ? -1 : 1;
    _updatePlayerDirection();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    _touchDirection = 0;
    _updatePlayerDirection();
    super.onDragEnd(event);
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (!isPlaying || isPaused || isGameOver) return KeyEventResult.handled;
    if (keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA)) {
      _keyboardDirection = -1;
    } else if (keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD)) {
      _keyboardDirection = 1;
    } else {
      _keyboardDirection = 0;
    }
    _updatePlayerDirection();
    return KeyEventResult.handled;
  }
}

class _SideBounds extends PositionComponent with HasGameReference<SnowRushGame> {
  @override
  Future<void> onLoad() async {
    final wallWidth = 2.0;
    await addAll([
      RectangleHitbox(
        position: Vector2(game.trackLeft - wallWidth / 2, 0),
        size: Vector2(wallWidth, game.size.y),
      ),
      RectangleHitbox(
        position: Vector2(game.trackRight - wallWidth / 2, 0),
        size: Vector2(wallWidth, game.size.y),
      ),
    ]);
  }
}
