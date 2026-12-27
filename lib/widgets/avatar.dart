import 'package:material_ui/material_ui.dart';

/// Petits personnages dessinés en code : teint, cheveux et style.
class AvatarSpec {
  final Color skin;
  final Color hair;
  final int style; // 0 court, 1 bouclé, 2 long, 3 foulard
  final Color shirt;
  const AvatarSpec(this.skin, this.hair, this.style, this.shirt);
}

const avatars = <AvatarSpec>[
  AvatarSpec(Color(0xFFF3C9A1), Color(0xFF2B1D14), 0, Color(0xFF0F6E74)),
  AvatarSpec(Color(0xFFD9A07A), Color(0xFF1B1B1B), 1, Color(0xFFF2A93B)),
  AvatarSpec(Color(0xFFF6D2B0), Color(0xFF6B3E1F), 2, Color(0xFFE8664A)),
  AvatarSpec(Color(0xFFE2B08A), Color(0xFF7D4E9E), 3, Color(0xFF7D4E9E)),
  AvatarSpec(Color(0xFF9C6B4A), Color(0xFF151515), 1, Color(0xFF2FA36B)),
  AvatarSpec(Color(0xFFF0C29B), Color(0xFFB5651D), 0, Color(0xFF4C6FD8)),
  AvatarSpec(Color(0xFFC88B63), Color(0xFF2B1D14), 2, Color(0xFF0B5357)),
  AvatarSpec(Color(0xFFF6D2B0), Color(0xFF0F6E74), 3, Color(0xFF0F6E74)),
];

class Avatar extends StatelessWidget {
  final int index;
  final double size;
  final Color? background;
  const Avatar({
    super.key,
    required this.index,
    this.size = 56,
    this.background,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? const Color(0xFFFFF0D6),
      shape: BoxShape.circle,
    ),
    clipBehavior: Clip.antiAlias,
    child: CustomPaint(
      painter: _AvatarPainter(avatars[index % avatars.length]),
    ),
  );
}

class _AvatarPainter extends CustomPainter {
  final AvatarSpec a;
  _AvatarPainter(this.a);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.scale(s);
    final skin = Paint()..color = a.skin;
    final hair = Paint()..color = a.hair;
    final ink = Paint()..color = const Color(0xFF1F2A37);
    // Épaules
    canvas.drawOval(
      const Rect.fromLTWH(18, 78, 64, 44),
      Paint()..color = a.shirt,
    );
    if (a.style == 3) {
      // Foulard
      canvas.drawOval(const Rect.fromLTWH(22, 18, 56, 66), hair);
      canvas.drawOval(const Rect.fromLTWH(31, 30, 38, 44), skin);
    } else {
      if (a.style == 2) {
        canvas.drawRRect(
          RRect.fromLTRBR(24, 30, 76, 78, const Radius.circular(18)),
          hair,
        );
      }
      canvas.drawOval(const Rect.fromLTWH(28, 26, 44, 50), skin);
      if (a.style == 0) {
        canvas.drawPath(
          Path()
            ..moveTo(27, 46)
            ..quadraticBezierTo(30, 18, 52, 20)
            ..quadraticBezierTo(74, 20, 73, 46)
            ..quadraticBezierTo(60, 32, 27, 46)
            ..close(),
          hair,
        );
      } else if (a.style == 1) {
        for (final c in const [
          Offset(32, 34),
          Offset(40, 25),
          Offset(50, 22),
          Offset(60, 25),
          Offset(68, 34),
        ]) {
          canvas.drawCircle(c, 9, hair);
        }
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(27, 50)
            ..quadraticBezierTo(28, 18, 50, 20)
            ..quadraticBezierTo(72, 18, 73, 50)
            ..quadraticBezierTo(62, 30, 50, 32)
            ..quadraticBezierTo(38, 30, 27, 50)
            ..close(),
          hair,
        );
      }
    }
    canvas.drawCircle(const Offset(42, 52), 3.4, ink);
    canvas.drawCircle(const Offset(58, 52), 3.4, ink);
    canvas.drawCircle(
      const Offset(37, 60),
      3.5,
      Paint()..color = const Color(0x55F08A73),
    );
    canvas.drawCircle(
      const Offset(63, 60),
      3.5,
      Paint()..color = const Color(0x55F08A73),
    );
    final mouth = Paint()
      ..color = ink.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(44, 64)
        ..quadraticBezierTo(50, 69, 56, 64),
      mouth,
    );
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter old) => old.a != a;
}
