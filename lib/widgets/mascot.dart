import 'package:material_ui/material_ui.dart';

/// Les poses de Layth (illustrations fournies par Sarah).
enum MascotPose { head, lantern, book, cheer, night, cheerBooks }

/// Layth (ليث), le petit lion à la lanterne.
class Mascot extends StatelessWidget {
  final double size;
  final MascotPose? pose;
  final bool happy;
  final bool lantern;
  const Mascot({
    super.key,
    this.size = 120,
    this.pose,
    this.happy = false,
    this.lantern = true,
  });

  MascotPose get _pose =>
      pose ??
      (happy
          ? MascotPose.cheer
          : lantern
          ? MascotPose.lantern
          : MascotPose.head);

  static const _files = {
    MascotPose.head: 'layth_tete',
    MascotPose.lantern: 'layth_lanterne',
    MascotPose.book: 'layth_livre',
    MascotPose.cheer: 'layth_bravo',
    MascotPose.night: 'layth_nuit',
    MascotPose.cheerBooks: 'layth_bravo_livres',
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Image.asset(
      'assets/images/${_files[_pose]}.webp',
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Layth',
    ),
  );
}

/// Grande lanterne allumée (illustration), avec ou sans feuillage.
class LanternArt extends StatelessWidget {
  final double height;
  final bool leaves;
  final bool glow;
  const LanternArt({
    super.key,
    this.height = 160,
    this.leaves = false,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      leaves
          ? 'assets/images/lanterne_feuilles.webp'
          : 'assets/images/lanterne.webp',
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
    if (!glow) return img;
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: height * 1.5,
          height: height * 1.5,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0x88FFE27A), Color(0x00FFE27A)],
            ),
          ),
        ),
        img,
      ],
    );
  }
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
