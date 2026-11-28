import 'package:flame/components.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/painting.dart';

import '../../utils/constants.dart';
import '../snow_rush_game.dart';

class SnowBackground extends ParallaxComponent<SnowRushGame> {
  @override
  Future<void> onLoad() async {
    final image = await game.images.load('background/snow_bg.png');
    parallax = Parallax(
      [
        ParallaxLayer(
          ParallaxImage(
            image,
            repeat: ImageRepeat.repeatY,
            fill: LayerFill.width,
          ),
        ),
      ],
      // Offset positif Flame menggerakkan tekstur ke atas, searah rintangan.
      baseVelocity: Vector2(0, baseSpeed),
    );
    await super.onLoad();
  }

  @override
  void update(double dt) {
    parallax?.baseVelocity.y = game.currentSpeed;
    super.update(dt);
  }
}
