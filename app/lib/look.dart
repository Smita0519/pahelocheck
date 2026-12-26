import 'package:flutter/material.dart';

// Soft colours for fills, one dark colour for text so it stays easy to read.
const teal = Color(0xFF62BBAD);
const darkTeal = Color(0xFF123F39);
const sun = Color(0xFFFFD261);
const softTeal = Color(0xFFE1F3EF);
const softSun = Color(0xFFFFF0C2);
const softRed = Color(0xFFFCE0DC);
const red = Color(0xFFEE8F85);
const darkRed = Color(0xFF8E2A22);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
      seedColor: teal, primary: darkTeal, onSurface: darkTeal),
  scaffoldBackgroundColor: softTeal,
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 18, height: 1.5, color: darkTeal),
  ),
  filledButtonTheme: FilledButtonThemeData(style: bigButton(teal, darkTeal)),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      foregroundColor: darkTeal,
      side: const BorderSide(color: teal, width: 2),
      textStyle: const TextStyle(
          fontFamily: 'Roboto', fontSize: 18, fontWeight: FontWeight.w600),
    ),
  ),
);

ButtonStyle bigButton(Color back, Color front) => FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      backgroundColor: back,
      foregroundColor: front,
      textStyle: const TextStyle(
          fontFamily: 'Roboto', fontSize: 20, fontWeight: FontWeight.w600),
    );

// Teal top with the title and progress, soft page below, button at the bottom.
class AppPage extends StatelessWidget {
  const AppPage(
      {super.key,
      required this.title,
      required this.step,
      required this.children,
      required this.bottom});

  final String title;
  final int step; // 1 to 4
  final List<Widget> children;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: darkTeal,
        scrolledUnderElevation: 0, // keep the same colour while scrolling
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                for (var i = 1; i <= 4; i++)
                  Expanded(
                    child: Container(
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i <= step ? sun : Colors.white54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: children),
      bottomNavigationBar: SafeArea(
        child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: bottom),
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: child,
      );
}

class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon,
      {super.key, this.back = softSun, this.front = darkTeal, this.size = 48});

  final IconData icon;
  final Color back;
  final Color front;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: back, shape: BoxShape.circle),
        child: Icon(icon, color: front, size: size * 0.55),
      );
}

// A big row the parent can tap, with an icon and a tick.
class TickCard extends StatelessWidget {
  const TickCard(
      {super.key,
      required this.icon,
      required this.text,
      required this.ticked,
      required this.onTap,
      this.colour = teal,
      this.soft = softTeal});

  final IconData icon;
  final String text;
  final bool ticked;
  final VoidCallback onTap;
  final Color colour;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        checked: ticked,
        child: Material(
          color: ticked ? soft : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
                color: ticked ? colour : Colors.transparent, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  RoundIcon(icon,
                      back: ticked ? colour : softSun,
                      front: darkTeal),
                  const SizedBox(width: 14),
                  Expanded(child: Text(text)),
                  const SizedBox(width: 8),
                  Icon(ticked ? Icons.check_circle : Icons.circle_outlined,
                      color: ticked ? darkTeal : Colors.black38, size: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The smiling baby from the app logo.
class BabyFace extends StatelessWidget {
  const BabyFace({super.key, this.size = 180});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _BabyPainter());
}

class _BabyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 84);
    canvas.translate(-12, -10);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(54, 56), 32, Paint()..color = sun);
    canvas.drawPath(
        Path()
          ..moveTo(54, 24)
          ..quadraticBezierTo(52, 13, 63, 13),
        line..color = sun);
    final cheek = Paint()..color = const Color(0xFFF9C08F);
    canvas.drawCircle(const Offset(34, 62), 4.5, cheek);
    canvas.drawCircle(const Offset(74, 62), 4.5, cheek);
    final eye = Paint()..color = darkTeal;
    canvas.drawCircle(const Offset(42, 51), 4, eye);
    canvas.drawCircle(const Offset(66, 51), 4, eye);
    canvas.drawPath(
        Path()
          ..moveTo(42, 66)
          ..quadraticBezierTo(54, 77, 66, 66),
        line..color = darkTeal);
  }

  @override
  bool shouldRepaint(_BabyPainter old) => false;
}
