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
            'mainMenu': (context, game) => ValueListenableBuilder<int>(
              valueListenable: game.bestScoreNotifier,
              builder: (context, bestScore, _) => ValueListenableBuilder<bool>(
                valueListenable: game.mutedNotifier,
                builder: (context, isMuted, _) => MainMenuOverlay(
                  bestScore: bestScore,
                  onPlay: game.startGame,
                  isMuted: isMuted,
                  onToggleMute: game.toggleMute,
                ),
              ),
            ),
            'hud': (context, game) => ValueListenableBuilder<int>(
              valueListenable: game.scoreNotifier,
              builder: (context, score, _) => ValueListenableBuilder<int>(
                valueListenable: game.livesNotifier,
                builder: (context, lives, _) => ValueListenableBuilder<bool>(
                  valueListenable: game.mutedNotifier,
                  builder: (context, isMuted, _) => HudOverlay(
                    score: score,
                    bestScore: game.bestScore,
                    lives: lives,
                    onPause: game.pauseGame,
                    onDirectionDown: game.setTouchDirection,
                    onDirectionUp: game.releaseTouchDirection,
                    isMuted: isMuted,
                    onToggleMute: game.toggleMute,
                  ),
                ),
              ),
            ),
            'pause': (context, game) => PauseOverlay(
              onResume: game.resumeGame,
              onRestart: game.restartGame,
            ),
            'gameOver': (context, game) => ValueListenableBuilder<int>(
              valueListenable: game.bestScoreNotifier,
              builder: (context, bestScore, _) => GameOverOverlay(
                score: game.score.floor(),
                bestScore: bestScore,
                onPlayAgain: game.restartGame,
                onMainMenu: game.returnToMainMenu,
              ),
            ),
          },
        ),
      ),
    );
  }
}
