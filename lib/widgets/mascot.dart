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
