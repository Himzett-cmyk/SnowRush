import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

const Color navy = Color(0xE6162A45);
const Color orange = Color(0xFFF59E0B);
const Color paleBlue = Color(0xFFB9E6FF);

TextStyle arcadeText({double size = 18, Color color = Colors.white}) =>
    GoogleFonts.vt323(fontSize: size, color: color, fontWeight: FontWeight.bold);

Widget gamePanel({required Widget child}) => Container(
  padding: const EdgeInsets.all(24),
  decoration: BoxDecoration(
    color: navy,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: paleBlue, width: 2),
  ),
  child: child,
);

Widget actionButton(String label, VoidCallback onPressed) => ElevatedButton(
  onPressed: onPressed,
  style: ElevatedButton.styleFrom(
    backgroundColor: orange,
    foregroundColor: const Color(0xFF162A45),
    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
    textStyle: arcadeText(size: 24, color: const Color(0xFF162A45)),
  ),
  child: Text(label),
);

Widget logoOrTitle({double height = 110}) => Image.asset(
  'assets/images/logo/logo.png',
  height: height,
  errorBuilder: (context, error, stackTrace) => Text(
    'SNOW RUSH',
    style: arcadeText(size: 48, color: Colors.white),
  ),
);
