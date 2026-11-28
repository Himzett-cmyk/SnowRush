import 'package:material_ui/material_ui.dart';

import 'ui_style.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.onResume, required this.onRestart});

  final VoidCallback onResume;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => Center(
    child: gamePanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('PAUSED', style: arcadeText(size: 40)),
          const SizedBox(height: 16),
          actionButton('RESUME', onResume),
          const SizedBox(height: 8),
          actionButton('RESTART', onRestart),
        ],
      ),
    ),
  );
}
