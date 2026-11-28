import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashOverlay extends StatefulWidget {
  const SplashOverlay({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2500), widget.onFinished);
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFF162A45),
    child: _SplashContent(),
  );
}

class _SplashContent extends StatelessWidget {
  const _SplashContent();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FractionallySizedBox(
          widthFactor: 0.42,
          child: AspectRatio(
            aspectRatio: 2.4,
            child: Image.asset(
              'assets/images/logo/logo.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Center(
                child: Text(
                  'SNOW RUSH',
                  style: GoogleFonts.vt323(
                    color: Colors.white,
                    fontSize: 58,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'LOADING...',
          style: GoogleFonts.vt323(
            color: Colors.white,
            fontSize: 24,
            letterSpacing: 3,
          ),
        ),
      ],
    ),
  );
}
