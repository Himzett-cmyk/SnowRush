import 'package:material_ui/material_ui.dart';

import 'ui_style.dart';

class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.score, required this.bestScore, required this.lives, required this.onPause, required this.onDirectionDown, required this.onDirectionUp, required this.isMuted, required this.onToggleMute});

  final int score;
  final int bestScore;
  final int lives;
  final VoidCallback onPause;
  final ValueChanged<int> onDirectionDown;
  final ValueChanged<int> onDirectionUp;
  final bool isMuted;
  final VoidCallback onToggleMute;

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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filled(
                  onPressed: onToggleMute,
                  style: IconButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                  icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
                  tooltip: isMuted ? 'Unmute' : 'Mute',
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: onPause,
                  style: IconButton.styleFrom(backgroundColor: orange, foregroundColor: navy),
                  icon: const Icon(Icons.pause),
                  tooltip: 'Pause',
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: _DirectionHoldButton(
              icon: Icons.arrow_left,
              direction: -1,
              onDown: onDirectionDown,
              onUp: onDirectionUp,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _DirectionHoldButton(
              icon: Icons.arrow_right,
              direction: 1,
              onDown: onDirectionDown,
              onUp: onDirectionUp,
            ),
          ),
        ],
      ),
    ),
  );
}

class _DirectionHoldButton extends StatefulWidget {
  const _DirectionHoldButton({required this.icon, required this.direction, required this.onDown, required this.onUp});

  final IconData icon;
  final int direction;
  final ValueChanged<int> onDown;
  final ValueChanged<int> onUp;

  @override
  State<_DirectionHoldButton> createState() => _DirectionHoldButtonState();
}

class _DirectionHoldButtonState extends State<_DirectionHoldButton> {
  bool _pressed = false;

  void _release() {
    if (!_pressed) return;
    setState(() => _pressed = false);
    widget.onUp(widget.direction);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) {
      setState(() => _pressed = true);
      widget.onDown(widget.direction);
    },
    onTapUp: (_) => _release(),
    onTapCancel: _release,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      width: 64,
      height: 58,
      decoration: BoxDecoration(
        color: navy.withValues(alpha: _pressed ? 0.9 : 0.55),
        border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(widget.icon, color: Colors.white.withValues(alpha: _pressed ? 1 : 0.8), size: 38),
    ),
  );
}
