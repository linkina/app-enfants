import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Layth (ليث), le petit lion à la lanterne. Dessiné en code (pas d'image).
class Mascot extends StatelessWidget {
  final double size;
  final bool happy;
  final bool lantern;
  const Mascot({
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
      painter: _LionPainter(happy: happy, lantern: lantern),
    ),
  );
}

class _LionPainter extends CustomPainter {
  final bool happy;
  final bool lantern;
  _LionPainter({required this.happy, required this.lantern});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    canvas.scale(s);
    final fur = Paint()..color = const Color(0xFFF6C46B);
    final mane = Paint()..color = const Color(0xFFD9822B);
    final maneDark = Paint()..color = const Color(0xFFB9641C);
    final cream = Paint()..color = const Color(0xFFFFF2DE);
    final inner = Paint()..color = const Color(0xFFF9DDB0);
    final ink = Paint()..color = const Color(0xFF1F2A37);

    // Corps et ventre
    canvas.drawOval(const Rect.fromLTWH(56, 132, 88, 62), fur);
    canvas.drawOval(const Rect.fromLTWH(78, 148, 44, 42), cream);
    // Crinière : une couronne de boucles
    const c = Offset(100, 98);
    for (var i = 0; i < 14; i++) {
      final a = i * 2 * math.pi / 14;
      canvas.drawCircle(
        c + Offset(math.cos(a) * 62, math.sin(a) * 58),
        22,
        maneDark,
      );
    }
    for (var i = 0; i < 14; i++) {
      final a = (i + 0.5) * 2 * math.pi / 14;
      canvas.drawCircle(
        c + Offset(math.cos(a) * 56, math.sin(a) * 52),
        20,
        mane,
      );
    }
    canvas.drawOval(Rect.fromCenter(center: c, width: 128, height: 120), mane);
    // Oreilles rondes
    for (final x in const [64.0, 136.0]) {
      canvas.drawCircle(Offset(x, 56), 15, fur);
      canvas.drawCircle(Offset(x, 57), 8, inner);
    }
    // Tête
    canvas.drawOval(const Rect.fromLTWH(52, 56, 96, 92), fur);
    // Petite mèche
    final tuft = Path()
      ..moveTo(90, 60)
      ..quadraticBezierTo(96, 44, 108, 50)
      ..quadraticBezierTo(100, 54, 104, 62)
      ..close();
    canvas.drawPath(tuft, mane);
    // Museau
    canvas.drawOval(const Rect.fromLTWH(72, 108, 56, 38), cream);
    // Yeux
    if (happy) {
      final eye = Paint()
        ..color = ink.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        const Rect.fromLTWH(68, 88, 24, 18),
        math.pi,
        math.pi,
        false,
        eye,
      );
      canvas.drawArc(
        const Rect.fromLTWH(108, 88, 24, 18),
        math.pi,
        math.pi,
        false,
        eye,
      );
    } else {
      canvas.drawCircle(const Offset(80, 98), 10, ink);
      canvas.drawCircle(const Offset(120, 98), 10, ink);
      final shine = Paint()..color = Colors.white;
      canvas.drawCircle(const Offset(83, 94), 3.5, shine);
      canvas.drawCircle(const Offset(123, 94), 3.5, shine);
    }
    // Joues
    final cheek = Paint()..color = const Color(0x66F08A73);
    canvas.drawCircle(const Offset(66, 118), 8, cheek);
    canvas.drawCircle(const Offset(134, 118), 8, cheek);
    // Nez et bouche
    final nose = Path()
      ..moveTo(91, 114)
      ..quadraticBezierTo(100, 110, 109, 114)
      ..quadraticBezierTo(104, 124, 100, 125)
      ..quadraticBezierTo(96, 124, 91, 114)
      ..close();
    canvas.drawPath(nose, Paint()..color = const Color(0xFF7A4A2A));
    final mouth = Paint()
      ..color = ink.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(100, 125)
        ..lineTo(100, 130)
        ..moveTo(89, 131)
        ..quadraticBezierTo(94, happy ? 140 : 136, 100, 130)
        ..quadraticBezierTo(106, happy ? 140 : 136, 111, 131),
      mouth,
    );
    // Foulard sarcelle à pois safran
    final scarf = Path()
      ..moveTo(62, 146)
      ..quadraticBezierTo(100, 164, 138, 146)
      ..lineTo(140, 158)
      ..quadraticBezierTo(100, 176, 60, 158)
      ..close();
    canvas.drawPath(scarf, Paint()..color = const Color(0xFF0F6E74));
    canvas.drawPath(
      Path()
        ..moveTo(118, 160)
        ..lineTo(132, 184)
        ..lineTo(114, 180)
        ..close(),
      Paint()..color = const Color(0xFF0B5357),
    );
    final dot = Paint()..color = const Color(0xFFF2A93B);
    for (final d in const [
      Offset(76, 156),
      Offset(92, 161),
      Offset(108, 161),
      Offset(124, 156),
    ]) {
      canvas.drawCircle(d, 3, dot);
    }

    if (lantern) {
      canvas.save();
      canvas.translate(146, 128);
      paintLantern(canvas, 46, glow: true);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LionPainter old) =>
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
