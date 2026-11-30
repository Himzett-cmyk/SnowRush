import 'dart:async';

import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/services.dart' show KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart' show KeyEventResult;
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flame_audio/flame_audio.dart';

import 'components/player.dart';
import 'components/obstacle.dart';
import 'components/obstacle_spawner.dart';
import 'components/snow_background.dart';
import 'components/day_night_filter.dart';
import '../utils/constants.dart';

class SnowRushGame extends FlameGame
    with HasCollisionDetection, DragCallbacks, TapCallbacks, KeyboardEvents {
  Player? _player;
  late final SnowBackground _background;
  late final DayNightFilter _dayNightFilter;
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
  final ValueNotifier<int> bestScoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<bool> mutedNotifier = ValueNotifier<bool>(false);
  static const String _bestScoreKey = 'best_score';
  static const String _mutedKey = 'is_muted';
  SharedPreferences? _preferences;
  Player get player => _player!;
  double get trackWidth => size.x * trackWidthRatio;
  double get trackLeft => (size.x - trackWidth) / 2;
  double get trackRight => trackLeft + trackWidth;

  @override
  void update(double dt) {
    if (isPlaying && !isGameOver && !isPaused) {
      score += dt;
      final displayedScore = score.floor();
      if (displayedScore > bestScore) {
        bestScore = displayedScore;
        bestScoreNotifier.value = bestScore;
      }
      scoreNotifier.value = displayedScore;
      currentSpeed = (baseSpeed + score * speedIncreasePerSecond)
          .clamp(baseSpeed, maxSpeed)
          .toDouble();
      _dayNightFilter.setScore(score);
    }
    super.update(dt);
  }
  int _touchDirection = 0;
  int _keyboardDirection = 0;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    _preferences = await SharedPreferences.getInstance();
    bestScore = _preferences?.getInt(_bestScoreKey) ?? 0;
    bestScoreNotifier.value = bestScore;
    mutedNotifier.value = _preferences?.getBool(_mutedKey) ?? false;
    await FlameAudio.bgm.initialize();
    _background = SnowBackground();
    await add(_background);
    _dayNightFilter = DayNightFilter(size: size);
    await add(_dayNightFilter);
  }

  void finishSplash() {
    overlays.remove('splash');
    overlays.add('mainMenu');
  }

  void endGame() {
    if (isGameOver) return;
    final finalScore = score.floor();
    if (finalScore > bestScore) {
      bestScore = finalScore;
      bestScoreNotifier.value = bestScore;
      _preferences?.setInt(_bestScoreKey, bestScore);
    }
    isGameOver = true;
    isPlaying = false;
    _player?.setDirection(0);
    unawaited(FlameAudio.bgm.stop());
    playSfx('gameover.wav');
    pauseEngine();
    overlays.remove('hud');
    overlays.add('gameOver');
  }

  Future<void> startGame() async {
    playClick();
    overlays.remove('mainMenu');
    await _beginRun();
  }

  Future<void> restartGame() async {
    playClick();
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
    _dayNightFilter.setScore(0);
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
    if (!mutedNotifier.value) unawaited(FlameAudio.bgm.play('bgm.wav'));
  }

  void pauseGame() {
    if (!isPlaying || isPaused) return;
    isPaused = true;
    playClick();
    unawaited(FlameAudio.bgm.pause());
    pauseEngine();
    overlays.remove('hud');
    overlays.add('pause');
  }

  void playerHit(Obstacle obstacle) {
    if (!isPlaying || isPaused || isGameOver || player.isInvincible) return;
    obstacle.removeFromParent();
    playSfx('hit.wav');
    lives = (lives - 1).clamp(0, 3);
    livesNotifier.value = lives;
    player.startInvincibility();
    if (lives == 0) endGame();
  }

  void resumeGame() {
    if (!isPaused) return;
    isPaused = false;
    playClick();
    overlays.remove('pause');
    overlays.add('hud');
    resumeEngine();
    if (!mutedNotifier.value) unawaited(FlameAudio.bgm.resume());
  }

  Future<void> toggleMute() async {
    if (!mutedNotifier.value) playClick();
    mutedNotifier.value = !mutedNotifier.value;
    await _preferences?.setBool(_mutedKey, mutedNotifier.value);
    if (mutedNotifier.value) {
      await FlameAudio.bgm.pause();
    } else if (isPlaying && !isPaused && !isGameOver) {
      await FlameAudio.bgm.resume();
    }
  }

  void playClick() => playSfx('click.wav');

  void playSfx(String file) {
    if (mutedNotifier.value) return;
    unawaited(_playSfxSafely(file));
  }

  Future<void> _playSfxSafely(String file) async {
    try {
      await FlameAudio.play(file);
    } catch (_) {
      // Audio failures should not interrupt gameplay.
    }
  }

  Future<void> returnToMainMenu() async {
    playClick();
    unawaited(FlameAudio.bgm.stop());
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

  void setTouchDirection(int direction) {
    if (!isPlaying || isPaused || isGameOver) return;
    _touchDirection = direction.sign.toInt();
    _updatePlayerDirection();
  }

  void releaseTouchDirection(int direction) {
    if (_touchDirection != direction.sign.toInt()) return;
    _touchDirection = 0;
    _updatePlayerDirection();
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
