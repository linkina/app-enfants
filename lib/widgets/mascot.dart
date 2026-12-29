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

/// Réglage global des animations (coupées dans les tests).
class Motion {
  static bool enabled = true;
}

/// Fait flotter doucement son contenu de haut en bas, en boucle.
class Floating extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration period;
  const Floating({
    super.key,
    required this.child,
    this.amplitude = 8,
    this.period = const Duration(milliseconds: 2400),
  });
  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void initState() {
    super.initState();
    if (Motion.enabled) c.repeat(reverse: true);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (_, child) => Transform.translate(
      offset: Offset(
        0,
        -widget.amplitude * Curves.easeInOut.transform(c.value),
      ),
      child: child,
    ),
    child: widget.child,
  );
}

/// Fait apparaître son contenu avec un petit rebond.
class PopIn extends StatelessWidget {
  final Widget child;
  const PopIn({super.key, required this.child});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: Motion.enabled ? 0.5 : 1, end: 1),
    duration: const Duration(milliseconds: 700),
    curve: Curves.elasticOut,
    builder: (_, v, child) => Transform.scale(scale: v, child: child),
    child: child,
  );
}

/// Grande lanterne allumée (illustration), avec ou sans feuillage. Avec
/// [animate], elle flotte doucement et son halo respire.
class LanternArt extends StatefulWidget {
  final double height;
  final bool leaves;
  final bool glow;
  final bool animate;
  const LanternArt({
    super.key,
    this.height = 160,
    this.leaves = false,
    this.glow = false,
    this.animate = false,
  });
  @override
  State<LanternArt> createState() => _LanternArtState();
}

class _LanternArtState extends State<LanternArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate && Motion.enabled) c.repeat(reverse: true);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final img = Image.asset(
      widget.leaves
          ? 'assets/images/lanterne_feuilles.webp'
          : 'assets/images/lanterne.webp',
      height: h,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
    if (!widget.glow && !widget.animate) return img;
    return AnimatedBuilder(
      animation: c,
      builder: (_, _) {
        final t = Curves.easeInOut.transform(c.value);
        return SizedBox(
          width: h * 1.6,
          height: h * 1.6,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.glow)
                Transform.scale(
                  scale: 0.9 + 0.2 * t,
                  child: Opacity(
                    opacity: 0.65 + 0.35 * t,
                    child: Container(
                      width: h * 1.5,
                      height: h * 1.5,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [Color(0x99FFE27A), Color(0x00FFE27A)],
                        ),
                      ),
                    ),
                  ),
                ),
              Transform.translate(offset: Offset(0, -10 * t), child: img),
            ],
          ),
        );
      },
    );
  }
}

/// Petite lanterne de la série de jours : éteinte tant que l'enfant n'a pas
/// appris aujourd'hui, allumée dès qu'il a fait une leçon ou une révision.
class LanternIcon extends StatelessWidget {
  final double size;
  final double light;
  const LanternIcon({super.key, this.size = 28, this.light = 1});
  @override
  Widget build(BuildContext context) {
    final lit = light > 0;
    final img = Image.asset(
      lit
          ? 'assets/images/lanterne_icone.webp'
          : 'assets/images/lanterne_eteinte.webp',
      width: size,
      height: size * 1.8,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
    if (!lit) return img;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD36B).withValues(alpha: 0.7),
            blurRadius: size * 0.9,
            spreadRadius: size * 0.05,
          ),
        ],
      ),
      child: img,
    );
  }
}
