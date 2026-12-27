import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Fenno, le petit fennec à la lanterne. Dessiné en code (pas d'image).
class Fenno extends StatelessWidget {
  final double size;
  final bool happy;
  final bool lantern;
  const Fenno({
    super.key,
    this.size = 120,
    this.happy = false,
    this.lantern = true,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _FennoPainter(happy: happy, lantern: lantern),
    ),
  );
}

class _FennoPainter extends CustomPainter {
  final bool happy;
  final bool lantern;
  _FennoPainter({required this.happy, required this.lantern});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    canvas.scale(s);
    final fur = Paint()..color = const Color(0xFFEFAE62);
    final furDark = Paint()..color = const Color(0xFFD98F3F);
    final inner = Paint()..color = const Color(0xFFF9D3A8);
    final face = Paint()..color = const Color(0xFFFFF2DE);
    final ink = Paint()..color = const Color(0xFF1F2A37);

    // Corps
    canvas.drawOval(const Rect.fromLTWH(58, 128, 84, 62), fur);
    canvas.drawOval(const Rect.fromLTWH(76, 140, 48, 46), face);
    // Grandes oreilles
    final earL = Path()
      ..moveTo(44, 92)
      ..lineTo(24, 12)
      ..quadraticBezierTo(66, 30, 90, 66)
      ..close();
    final earR = Path()
      ..moveTo(156, 92)
      ..lineTo(176, 12)
      ..quadraticBezierTo(134, 30, 110, 66)
      ..close();
    canvas.drawPath(earL, furDark);
    canvas.drawPath(earR, furDark);
    final earLi = Path()
      ..moveTo(50, 82)
      ..lineTo(36, 30)
      ..quadraticBezierTo(64, 44, 80, 68)
      ..close();
    final earRi = Path()
      ..moveTo(150, 82)
      ..lineTo(164, 30)
      ..quadraticBezierTo(136, 44, 120, 68)
      ..close();
    canvas.drawPath(earLi, inner);
    canvas.drawPath(earRi, inner);
    // Tête
    canvas.drawOval(const Rect.fromLTWH(38, 56, 124, 96), fur);
    final muzzle = Path()
      ..moveTo(62, 112)
      ..quadraticBezierTo(100, 84, 138, 112)
      ..quadraticBezierTo(130, 150, 100, 152)
      ..quadraticBezierTo(70, 150, 62, 112)
      ..close();
    canvas.drawPath(muzzle, face);
    // Yeux
    if (happy) {
      final eye = Paint()
        ..color = ink.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        const Rect.fromLTWH(64, 92, 24, 18),
        math.pi,
        math.pi,
        false,
        eye,
      );
      canvas.drawArc(
        const Rect.fromLTWH(112, 92, 24, 18),
        math.pi,
        math.pi,
        false,
        eye,
      );
    } else {
      canvas.drawCircle(const Offset(77, 102), 10, ink);
      canvas.drawCircle(const Offset(123, 102), 10, ink);
      final shine = Paint()..color = Colors.white;
      canvas.drawCircle(const Offset(80, 98), 3.5, shine);
      canvas.drawCircle(const Offset(126, 98), 3.5, shine);
    }
    // Joues
    final cheek = Paint()..color = const Color(0x66F08A73);
    canvas.drawCircle(const Offset(66, 122), 8, cheek);
    canvas.drawCircle(const Offset(134, 122), 8, cheek);
    // Nez et bouche
    canvas.drawOval(const Rect.fromLTWH(92, 116, 16, 11), ink);
    final mouth = Paint()
      ..color = ink.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final m = Path()
      ..moveTo(90, 133)
      ..quadraticBezierTo(100, happy ? 145 : 140, 110, 133);
    canvas.drawPath(m, mouth);

    if (lantern) {
      canvas.save();
      canvas.translate(146, 128);
      paintLantern(canvas, 46, glow: true);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FennoPainter old) =>
      old.happy != happy || old.lantern != lantern;
}

/// Dessine une lanterne marocaine dont le coin haut-gauche est (0,0), largeur [w].
void paintLantern(
  Canvas canvas,
  double w, {
  bool glow = true,
  double light = 1,
}) {
  final h = w * 1.45;
  if (glow && light > 0) {
    final g = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFFFD36B).withValues(alpha: 0.75 * light),
              const Color(0x00FFD36B),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(w / 2, h * 0.58), radius: w * 1.1),
          );
    canvas.drawCircle(Offset(w / 2, h * 0.58), w * 1.1, g);
  }
  final metal = Paint()..color = const Color(0xFF0B5357);
  final glass = Paint()
    ..color = Color.lerp(
      const Color(0xFF7A6A55),
      const Color(0xFFFFC94A),
      light,
    )!;
  // Anneau
  final ring = Paint()
    ..color = metal.color
    ..style = PaintingStyle.stroke
    ..strokeWidth = w * 0.06;
  canvas.drawCircle(Offset(w / 2, h * 0.06), w * 0.08, ring);
  // Toit
  final roof = Path()
    ..moveTo(w * 0.5, h * 0.1)
    ..lineTo(w * 0.86, h * 0.3)
    ..lineTo(w * 0.14, h * 0.3)
    ..close();
  canvas.drawPath(roof, metal);
  // Verre
  final body = RRect.fromRectAndRadius(
    Rect.fromLTWH(w * 0.18, h * 0.3, w * 0.64, h * 0.52),
    Radius.circular(w * 0.12),
  );
  canvas.drawRRect(body, glass);
  // Barreaux
  final bar = Paint()
    ..color = metal.color
    ..strokeWidth = w * 0.05;
  canvas.drawLine(Offset(w * 0.5, h * 0.3), Offset(w * 0.5, h * 0.82), bar);
  canvas.drawLine(Offset(w * 0.18, h * 0.56), Offset(w * 0.82, h * 0.56), bar);
  // Flamme
  if (light > 0.2) {
    final flame = Path()
      ..moveTo(w * 0.5, h * 0.42)
      ..quadraticBezierTo(w * 0.62, h * 0.56, w * 0.5, h * 0.66)
      ..quadraticBezierTo(w * 0.38, h * 0.56, w * 0.5, h * 0.42)
      ..close();
    canvas.drawPath(flame, Paint()..color = const Color(0xFFFFF4D1));
  }
  // Base
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.82, w * 0.8, h * 0.1),
      Radius.circular(w * 0.05),
    ),
    metal,
  );
}

class LanternIcon extends StatelessWidget {
  final double size;
  final double light;
  const LanternIcon({super.key, this.size = 28, this.light = 1});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size * 1.45,
    child: CustomPaint(painter: _LanternPainter(light)),
  );
}

class _LanternPainter extends CustomPainter {
  final double light;
  _LanternPainter(this.light);
  @override
  void paint(Canvas canvas, Size size) =>
      paintLantern(canvas, size.width, glow: light > 0, light: light);
  @override
  bool shouldRepaint(covariant _LanternPainter old) => old.light != light;
}
