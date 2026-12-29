import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme.dart';

/// Décor des maquettes : fond de jour (ciel, collines, feuillage), fond de
/// nuit, ou fond crème uni avec un peu de feuillage.
enum Scene { day, dayMosque, night, sand, soft }

class SceneBackground extends StatelessWidget {
  final Scene scene;
  final Widget child;
  const SceneBackground({
    super.key,
    this.scene = Scene.day,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (scene == Scene.sand || scene == Scene.soft) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: scene == Scene.soft
                ? const [
                    Color(0xFFD9ECF4),
                    Color(0xFFF1F7F3),
                    Color(0xFFFFF7EA),
                  ]
                : const [
                    Color(0xFFFFF8EC),
                    Color(0xFFFFF6E6),
                    Color(0xFFFBEBD2),
                  ],
          ),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              start: -30,
              bottom: -14,
              width: 160,
              child: Image.asset('assets/images/feuillage.webp'),
            ),
            PositionedDirectional(
              end: -40,
              bottom: -10,
              width: 140,
              child: Transform.flip(
                flipX: true,
                child: Image.asset('assets/images/feuillage.webp'),
              ),
            ),
            Positioned.fill(child: child),
          ],
        ),
      );
    }
    final night = scene == Scene.night;
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            night
                ? 'assets/images/fond_nuit.webp'
                : 'assets/images/fond_jour.webp',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Pastille de langue : « A » pour l'arabe, drapeaux pour le français et
/// l'anglais.
class LangBadge extends StatelessWidget {
  final String lang;
  final double size;
  const LangBadge({super.key, required this.lang, this.size = 34});

  @override
  Widget build(BuildContext context) {
    if (lang == 'ar') {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(
            'A',
            style: TextStyle(
              fontSize: size * 0.9,
              height: 1,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FlagPainter(lang)),
    );
  }
}

class _FlagPainter extends CustomPainter {
  final String lang;
  _FlagPainter(this.lang);
  @override
  void paint(Canvas canvas, Size s) {
    final r = s.width / 2;
    final c = Offset(r, r);
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    if (lang == 'fr') {
      final third = s.width / 3;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, third, s.height),
        Paint()..color = const Color(0xFF1F4FBF),
      );
      canvas.drawRect(
        Rect.fromLTWH(third, 0, third, s.height),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        Rect.fromLTWH(third * 2, 0, third, s.height),
        Paint()..color = const Color(0xFFE0313A),
      );
    } else {
      canvas.drawRect(
        Offset.zero & s,
        Paint()..color = const Color(0xFF1B3A8C),
      );
      final white = Paint()
        ..color = Colors.white
        ..strokeWidth = s.width * 0.2;
      final red = Paint()
        ..color = const Color(0xFFD62B36)
        ..strokeWidth = s.width * 0.08;
      canvas.drawLine(Offset.zero, Offset(s.width, s.height), white);
      canvas.drawLine(Offset(s.width, 0), Offset(0, s.height), white);
      canvas.drawLine(Offset.zero, Offset(s.width, s.height), red);
      canvas.drawLine(Offset(s.width, 0), Offset(0, s.height), red);
      canvas.drawLine(
        Offset(r, 0),
        Offset(r, s.height),
        white..strokeWidth = s.width * 0.3,
      );
      canvas.drawLine(Offset(0, r), Offset(s.width, r), white);
      canvas.drawLine(
        Offset(r, 0),
        Offset(r, s.height),
        red..strokeWidth = s.width * 0.16,
      );
      canvas.drawLine(Offset(0, r), Offset(s.width, r), red);
    }
    canvas.restore();
    canvas.drawCircle(
      c,
      r - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0x22000000),
    );
  }

  @override
  bool shouldRepaint(covariant _FlagPainter old) => old.lang != lang;
}

/// Cercle avec la première lettre du prénom de l'enfant.
class InitialAvatar extends StatelessWidget {
  final String name;
  final double size;
  const InitialAvatar({super.key, required this.name, this.size = 52});

  static const _palette = [
    (Color(0xFFFFE3D3), Color(0xFFD9572B)),
    (Color(0xFFDDF0EE), Color(0xFF0F6E74)),
    (Color(0xFFFFF0D6), Color(0xFFC98316)),
    (Color(0xFFE7E4FA), Color(0xFF6B4FD8)),
    (Color(0xFFE3F5EB), Color(0xFF1E8E5A)),
    (Color(0xFFDDE8FB), Color(0xFF3A63C8)),
  ];

  @override
  Widget build(BuildContext context) {
    final clean = name.trim();
    final letter = clean.isEmpty || clean == '…'
        ? '?'
        : String.fromCharCode(clean.runes.first).toUpperCase();
    final colors =
        _palette[clean.runes.fold(0, (a, b) => a + b) % _palette.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.$1,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: size * 0.05),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          fontSize: size * 0.46,
          height: 1.1,
          fontWeight: FontWeight.w800,
          color: colors.$2,
        ),
      ),
    );
  }
}

/// Matière d'après son identifiant (« cm2-arabe » → « arabe »).
String subjectKind(SubjectRef s) => s.id.split('-').last;

const _pictos = {
  'arabe',
  'maths',
  'francais',
  'anglais',
  'islam',
  'social',
  'sciences',
};

/// Fond illustré de la page d'une matière.
String subjectBackground(SubjectRef s) {
  switch (subjectKind(s)) {
    case 'arabe':
    case 'islam':
      return 'assets/images/fond_arabe.webp';
    case 'maths':
      return 'assets/images/fond_maths.webp';
    case 'francais':
      return 'assets/images/fond_francais.webp';
    case 'anglais':
      return 'assets/images/fond_anglais.webp';
    case 'sciences':
      return 'assets/images/fond_sciences.webp';
    case 'social':
      return 'assets/images/fond_social.webp';
  }
  return 'assets/images/fond_jour.webp';
}

/// Picto illustré d'une matière (repli : tuile colorée avec son sigle).
class SubjectPicto extends StatelessWidget {
  final SubjectRef subject;
  final double size;
  const SubjectPicto({super.key, required this.subject, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final kind = subjectKind(subject);
    if (_pictos.contains(kind)) {
      return Image.asset(
        'assets/images/picto_$kind.webp',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.fromHex(subject.color),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      alignment: Alignment.center,
      child: Text(
        subject.icon,
        textDirection: subject.isRtl ? TextDirection.rtl : TextDirection.ltr,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Fond plein écran à partir d'une image.
class ImageBackground extends StatelessWidget {
  final String asset;
  final Widget child;

  /// Voile beige pastel par-dessus l'image, pour ne pas gêner la lecture.
  final double veil;
  const ImageBackground({
    super.key,
    required this.asset,
    required this.child,
    this.veil = 0,
  });
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
        ),
      ),
      if (veil > 0)
        Positioned.fill(
          child: ColoredBox(
            color: const Color(0xFFFBF3E4).withValues(alpha: veil),
          ),
        ),
      Positioned.fill(child: child),
    ],
  );
}

/// Texture discrète pour les cartes foncées : halo clair en haut, petites
/// étoiles et points à peine visibles.
class SoftTexturePainter extends CustomPainter {
  const SoftTexturePainter();
  @override
  void paint(Canvas canvas, Size s) {
    final halo = Offset(s.width * 0.85, -s.height * 0.2);
    canvas.drawCircle(
      halo,
      s.width * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: halo, radius: s.width * 0.55)),
    );
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.07);
    const step = 18.0;
    for (var y = 6.0; y < s.height; y += step) {
      final shift = ((y / step).floor().isEven) ? 0.0 : step / 2;
      for (var x = 6.0 + shift; x < s.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.3, dot);
      }
    }
    final star = Paint()
      ..color = const Color(0xFFFFE9A6).withValues(alpha: 0.35);
    for (final p in const [
      Offset(0.93, 0.18),
      Offset(0.62, 0.12),
      Offset(0.97, 0.75),
    ]) {
      final c = Offset(p.dx * s.width, p.dy * s.height);
      final path = Path()
        ..moveTo(c.dx, c.dy - 5)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + 5, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + 5)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - 5, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - 5)
        ..close();
      canvas.drawPath(path, star);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
