import 'dart:math';

import 'package:flame/components.dart';

import '../../utils/constants.dart';
import '../snow_rush_game.dart';
import 'obstacle.dart';

class ObstacleSpawner extends Component with HasGameReference<SnowRushGame> {
  static final Random _random = Random();
  double _elapsed = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    final progress = (game.score / 600).clamp(0.0, 1.0);
    final interval = 1.4 - (1.4 - minimumSpawnInterval) * progress;
    if (_elapsed < interval) return;
    _elapsed %= interval;
    _spawnRow();
  }

  void _spawnRow() {
    final laneWidth = game.trackWidth / laneCount;
    final lanes = List<int>.generate(laneCount, (index) => index)..shuffle(_random);
    final maxObstacles = (1 + (game.score / 150).floor()).clamp(1, laneCount - 1);
    // Never fill every lane: at least one lane always stays open.
    final obstacleCount = 1 + _random.nextInt(min(maxObstacles, laneCount - 1));
    for (final lane in lanes.take(obstacleCount)) {
      final asset = Obstacle.randomAsset;
      final obstacleSize = Obstacle.sizeForAsset(asset);
      game.add(Obstacle(
        position: Vector2(
          game.trackLeft + laneWidth * (lane + 0.5),
          game.size.y + obstacleSize.y,
        ),
        asset: asset,
      ));
    }
  }

  void reset() => _elapsed = 0;
}
