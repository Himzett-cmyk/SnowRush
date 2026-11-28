import 'package:material_ui/material_ui.dart';

import 'ui_style.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({super.key, required this.score, required this.bestScore, required this.onPlayAgain, required this.onMainMenu});

  final int score;
  final int bestScore;
  final VoidCallback onPlayAgain;
  final VoidCallback onMainMenu;

  @override
  Widget build(BuildContext context) => Center(
    child: gamePanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('GAME OVER', style: arcadeText(size: 40)),
          const SizedBox(height: 8),
          Text('SCORE  $score', style: arcadeText(size: 24)),
          Text('BEST  $bestScore', style: arcadeText(size: 24)),
          const SizedBox(height: 12),
          actionButton('PLAY AGAIN', onPlayAgain),
          const SizedBox(height: 8),
          actionButton('MAIN MENU', onMainMenu),
        ],
      ),
    ),
  );
}
