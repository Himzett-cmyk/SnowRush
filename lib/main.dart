import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'game/snow_rush_game.dart';
import 'ui/overlays/game_over_overlay.dart';
import 'ui/overlays/hud_overlay.dart';
import 'ui/overlays/main_menu_overlay.dart';
import 'ui/overlays/pause_overlay.dart';
import 'ui/overlays/splash_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const SnowRushApp());
}

class SnowRushApp extends StatelessWidget {
  const SnowRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    final game = SnowRushGame();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: GameWidget<SnowRushGame>(
          game: game,
          initialActiveOverlays: const ['splash'],
          overlayBuilderMap: {
            'splash': (context, game) => SplashOverlay(
              onFinished: game.finishSplash,
            ),
            'mainMenu': (context, game) => MainMenuOverlay(
              bestScore: game.bestScore,
              onPlay: game.startGame,
            ),
            'hud': (context, game) => ValueListenableBuilder<int>(
              valueListenable: game.scoreNotifier,
              builder: (context, score, _) => ValueListenableBuilder<int>(
                valueListenable: game.livesNotifier,
                builder: (context, lives, _) => HudOverlay(
                  score: score,
                  bestScore: game.bestScore,
                  lives: lives,
                  onPause: game.pauseGame,
                ),
              ),
            ),
            'pause': (context, game) => PauseOverlay(
              onResume: game.resumeGame,
              onRestart: game.restartGame,
            ),
            'gameOver': (context, game) => GameOverOverlay(
              score: game.score.floor(),
              bestScore: game.bestScore,
              onPlayAgain: game.restartGame,
              onMainMenu: game.returnToMainMenu,
            ),
          },
        ),
      ),
    );
  }
}
