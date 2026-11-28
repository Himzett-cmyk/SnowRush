import 'package:material_ui/material_ui.dart';

import 'ui_style.dart';

class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.score, required this.bestScore, required this.lives, required this.onPause});

  final int score;
  final int bestScore;
  final int lives;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: gamePanel(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SCORE  $score   BEST  $bestScore', style: arcadeText(size: 22)),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) => Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Opacity(
                        opacity: index < lives ? 1 : 0.3,
                        child: Image.asset('assets/images/heart/heart.png', width: 24, height: 24),
                      ),
                    )),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: IconButton.filled(
              onPressed: onPause,
              style: IconButton.styleFrom(backgroundColor: orange, foregroundColor: navy),
              icon: const Icon(Icons.pause),
              tooltip: 'Pause',
            ),
          ),
        ],
      ),
    ),
  );
}
