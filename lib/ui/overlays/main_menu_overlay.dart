import 'package:material_ui/material_ui.dart';

import 'ui_style.dart';

class MainMenuOverlay extends StatelessWidget {
  const MainMenuOverlay({super.key, required this.bestScore, required this.onPlay});

  final int bestScore;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => Center(
    child: gamePanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          logoOrTitle(),
          const SizedBox(height: 8),
          Text('BEST SCORE  $bestScore', style: arcadeText(size: 24)),
          const SizedBox(height: 12),
          actionButton('PLAY', onPlay),
          const SizedBox(height: 8),
          Text('Tap Kiri / Kanan untuk Menghindar', style: arcadeText(size: 18)),
        ],
      ),
    ),
  );
}
