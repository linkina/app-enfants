import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:material_ui/material_ui.dart';

import 'mascot.dart';

/// Animation d'entrée : la nuit, une lanterne descend en se balançant,
/// s'allume dans une pluie d'étoiles, le jour se lève, Layth bondit et le
/// logo rebondit. Un toucher passe l'animation.
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6200),
  );
  // Sur le web, la même animation est jouée par la page pendant le chargement.
  bool done = !Motion.enabled || kIsWeb;

  @override
  void initState() {
    super.initState();
    if (!done) {
      c.forward().whenComplete(() {
        if (mounted) setState(() => done = true);
      });
    }
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void skip() {
    if (c.value < 0.9) {
      c.animateTo(1, duration: const Duration(milliseconds: 350));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (done) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        GestureDetector(
          onTap: skip,
          child: AnimatedBuilder(
            animation: c,
            builder: (context, _) => _frame(context, c.value),
          ),
        ),
      ],
    );
  }

  double _iv(double t, double a, double b, [Curve curve = Curves.linear]) =>
      curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  Widget _frame(BuildContext context, double t) {
    final size = MediaQuery.sizeOf(context);
    final h = size.height;
    final unit = math.min(size.width, h * 0.62);

    // Le spectacle dure environ 4,5 s, puis l'image reste un peu avant le
    // fondu vers l'app.
    final a = (t / 0.72).clamp(0.0, 1.0);
    final drop = _iv(a, 0.0, 0.32, Curves.easeOutBack); // la lanterne descend
    final swing = math.sin(a * 16) * 0.18 * (1 - _iv(a, 0.25, 0.65));
    final lit = _iv(a, 0.33, 0.45, Curves.easeOut); // elle s'allume
    final day = _iv(a, 0.43, 0.68, Curves.easeInOut); // le jour se lève
    final burst = _iv(a, 0.36, 0.74, Curves.easeOut); // étoiles
    final jump = _iv(a, 0.55, 0.83); // Layth bondit
    final logo = _iv(a, 0.76, 1.0, Curves.elasticOut); // le logo rebondit
    final out = _iv(t, 0.9, 1.0, Curves.easeIn); // fondu vers l'app

    // Saut de Layth : monte, dépasse un peu, retombe en s'écrasant.
    final jumpY = jump == 0
        ? 1.0
        : (1 - Curves.easeOutBack.transform(jump)) +
              math.sin(jump * math.pi) * -0.25;
    final squash = 1 + math.sin(_iv(a, 0.79, 0.9) * math.pi) * 0.08;

    final lanternH = unit * 0.36;
    final lanternTop = -lanternH + drop * (h * 0.14 + lanternH);
    // Le logo se place à égale distance de la lanterne et de Layth.
    final laythH = unit * 0.5;
    final logoH = unit * 0.4;
    final lanternBottom = h * 0.14 + lanternH;
    final laythTop = h - h * 0.04 - laythH;
    final logoTop = (lanternBottom + laythTop) / 2 - logoH / 2;

    return Opacity(
      opacity: 1 - out,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/fond_nuit.webp', fit: BoxFit.cover),
          Opacity(
            opacity: day,
            child: Image.asset(
              'assets/images/fond_jour.webp',
              fit: BoxFit.cover,
            ),
          ),
          // Halo de la lanterne.
          Positioned(
            left: size.width / 2 - lanternH * 1.4,
            top: lanternTop + lanternH * 0.55 - lanternH * 1.4,
            width: lanternH * 2.8,
            height: lanternH * 2.8,
            child: IgnorePointer(
              child: Opacity(
                opacity: lit * (1 - day * 0.4),
                child: Transform.scale(
                  scale: 0.6 + lit * 0.4 + math.sin(t * 30) * 0.03,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0xCCFFD36B), Color(0x00FFD36B)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Pluie d'étoiles.
          Positioned.fill(
            child: CustomPaint(
              painter: _StarBurst(
                progress: burst,
                center: Offset(size.width / 2, lanternTop + lanternH * 0.55),
                reach: unit * 0.7,
              ),
            ),
          ),
          // La lanterne, suspendue à son fil.
          Positioned(
            left: 0,
            right: 0,
            top: lanternTop,
            child: Transform.rotate(
              angle: swing,
              alignment: Alignment.topCenter,
              child: Center(
                child: SizedBox(
                  height: lanternH,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'assets/images/lanterne_eteinte.webp',
                        height: lanternH,
                      ),
                      Opacity(
                        opacity: lit,
                        child: Image.asset(
                          'assets/images/lanterne_icone.webp',
                          height: lanternH,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Layth.
          Positioned(
            left: 0,
            right: 0,
            bottom: h * 0.04,
            child: Transform.translate(
              offset: Offset(0, jumpY * h * 0.5),
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(squash, 2 - squash, 1),
                child: Image.asset(
                  'assets/images/layth_bravo.webp',
                  height: laythH,
                ),
              ),
            ),
          ),
          // Le logo.
          Positioned(
            left: 0,
            right: 0,
            top: logoTop,
            child: Center(
              child: Transform.scale(
                scale: logo,
                child: Transform.rotate(
                  angle: (1 - logo) * -0.3,
                  child: Image.asset('assets/images/logo.webp', height: logoH),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarBurst extends CustomPainter {
  final double progress;
  final Offset center;
  final double reach;
  _StarBurst({
    required this.progress,
    required this.center,
    required this.reach,
  });

  static final _rand = math.Random(7);
  static final _stars = List.generate(
    16,
    (i) => (
      angle: i / 16 * 2 * math.pi + _rand.nextDouble() * 0.3,
      dist: 0.55 + _rand.nextDouble() * 0.45,
      size: 6 + _rand.nextDouble() * 9,
      gold: i.isEven,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final fade = progress < 0.7 ? 1.0 : (1 - progress) / 0.3;
    for (final s in _stars) {
      final d = reach * s.dist * progress;
      final p = center + Offset(math.cos(s.angle), math.sin(s.angle)) * d;
      final paint = Paint()
        ..color = (s.gold ? const Color(0xFFFFC94A) : Colors.white).withValues(
          alpha: fade,
        );
      _star(canvas, p, s.size * (0.6 + progress * 0.6), paint);
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final rr = i.isEven ? r : r * 0.35;
      final a = i * math.pi / 4 - math.pi / 2;
      final pt = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(_StarBurst old) => old.progress != progress;
}
