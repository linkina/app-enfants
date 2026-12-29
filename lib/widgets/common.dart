import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../data/content_repository.dart';
import '../i18n.dart';
import '../models/app_state.dart';
import '../theme.dart';
import 'mascot.dart';

/// Donne accès à l'état et au contenu partout dans l'app.
class AppScope extends InheritedNotifier<AppState> {
  final ContentRepository repo;
  const AppScope({
    super.key,
    required AppState state,
    required this.repo,
    required super.child,
  }) : super(notifier: state);

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;
  AppState get state => notifier!;
}

extension Ctx on BuildContext {
  AppState get app => AppScope.of(this).state;
  ContentRepository get repo => AppScope.of(this).repo;
  String tr(String key, [Map<String, Object>? args]) =>
      Tr.t(key, app.uiLang, args);
}

/// Lecture à voix haute (synthèse vocale de l'appareil).
class Speaker {
  static final FlutterTts _tts = FlutterTts();
  static const _codes = {'ar': 'ar-SA', 'fr': 'fr-FR', 'en': 'en-GB'};

  static Future<void> say(String text, String lang) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(_codes[lang] ?? 'fr-FR');
      await _tts.setSpeechRate(0.45);
      await _tts.speak(text);
    } catch (_) {
      // Pas de voix disponible : on ignore sans bloquer l'enfant.
    }
  }

  static Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color shadow;
  final Color textColor;
  final IconData? icon;

  /// Flèche « suivant » au bout du bouton, comme sur les maquettes.
  final bool arrow;
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color = AppColors.primary,
    this.shadow = AppColors.primaryDark,
    this.textColor = Colors.white,
    this.icon,
    this.arrow = false,
  });

  /// Bouton jaune (écran de la série de jours).
  const PrimaryButton.gold({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.arrow = true,
  }) : color = const Color(0xFFFFCF4A),
       shadow = const Color(0xFFE0A520),
       textColor = AppColors.primaryDark;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fg = enabled ? textColor : const Color(0xFF8A877F);
    final text = Text(
      label,
      style: TextStyle(color: fg, fontSize: 20, fontWeight: FontWeight.w800),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: enabled
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color.lerp(color, Colors.white, 0.08)!, shadow],
                  )
                : null,
            color: enabled ? null : const Color(0xFFD9D6CF),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: Colors.white.withValues(alpha: enabled ? 0.55 : 0.8),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (enabled ? shadow : const Color(0xFFB9B4AA)).withValues(
                  alpha: 0.35,
                ),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: arrow
              ? Row(
                  children: [
                    const SizedBox(width: 24),
                    Expanded(child: Center(child: text)),
                    Icon(Icons.arrow_forward_rounded, color: fg, size: 24),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    text,
                    if (icon != null) ...[
                      const SizedBox(width: 8),
                      Icon(icon, color: fg),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: color, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}

/// Bouton retour sur une pastille blanche, lisible sur les fonds illustrés.
class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 10),
    child: Center(
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: const Color(0x550B5357),
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
        ),
      ),
    ),
  );
}

/// En-tête des étapes : flèche retour et barre de progression dans une
/// pastille blanche.
class StepHeader extends StatelessWidget {
  final double progress;
  final VoidCallback? onBack;
  final Widget? leading;
  const StepHeader({
    super.key,
    required this.progress,
    this.onBack,
    this.leading,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: softCard(radius: 30),
    child: Row(
      children: [
        ?leading,
        if (onBack != null)
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          ),
        const SizedBox(width: 4),
        Expanded(child: ProgressBar(value: progress, height: 12)),
        const SizedBox(width: 14),
      ],
    ),
  );
}

/// Carte blanche légèrement transparente avec ombre douce (maquettes).
BoxDecoration softCard({double radius = 24, Color? border}) => BoxDecoration(
  color: Colors.white.withValues(alpha: 0.92),
  borderRadius: BorderRadius.circular(radius),
  border: border == null ? null : Border.all(color: border, width: 2.5),
  boxShadow: const [
    BoxShadow(color: Color(0x1A0B5357), blurRadius: 18, offset: Offset(0, 6)),
  ],
);

/// Bulle de la mascotte, avec bouton de lecture à voix haute.
class MascotBubble extends StatelessWidget {
  final String text;
  final String speakLang;
  final double mascotSize;
  final bool happy;
  final MascotPose pose;
  final TextDirection? textDirection;
  const MascotBubble({
    super.key,
    required this.text,
    required this.speakLang,
    this.mascotSize = 78,
    this.happy = false,
    this.pose = MascotPose.head,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Mascot(size: mascotSize, pose: happy ? MascotPose.cheer : pose),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            decoration: softCard(radius: 26),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    text,
                    textDirection: textDirection,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Écouter',
                  onPressed: () => Speaker.say(text, speakLang),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Grand titre « Bravo ! » avec des petits traits jaunes autour.
class BravoTitle extends StatelessWidget {
  final String text;
  const BravoTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: CustomPaint(
      painter: _SparkPainter(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 46,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
      ),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFFFFC53D)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(4, s.height * 0.86), Offset(30, s.height * 0.92), p);
    canvas.drawLine(
      Offset(s.width - 30, s.height * 0.9),
      Offset(s.width - 2, s.height * 0.84),
      p,
    );
    canvas.drawLine(Offset(10, s.height * 0.08), Offset(20, s.height * 0.2), p);
    canvas.drawLine(
      Offset(s.width - 12, s.height * 0.06),
      Offset(s.width - 22, s.height * 0.2),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class StatChip extends StatelessWidget {
  final Widget icon;
  final String value;
  final Color background;
  final double valueSize;
  const StatChip({
    super.key,
    required this.icon,
    required this.value,
    this.background = Colors.white,
    this.valueSize = 15,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: AppColors.line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x120B5357),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 5),
        Text(
          value,
          style: TextStyle(
            fontFamily: kNumberFont,
            fontWeight: FontWeight.w700,
            fontSize: valueSize,
            height: 1.1,
          ),
        ),
      ],
    ),
  );
}

Widget coinIcon([double size = 20]) => Container(
  width: size,
  height: size,
  decoration: const BoxDecoration(
    color: AppColors.saffron,
    shape: BoxShape.circle,
  ),
  alignment: Alignment.center,
  child: Container(
    width: size * 0.5,
    height: size * 0.5,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.saffronDark, width: size * 0.08),
    ),
  ),
);

Widget xpIcon([double size = 20]) => Text(
  'XP',
  style: TextStyle(
    fontSize: size * 0.72,
    fontWeight: FontWeight.w800,
    color: const Color(0xFF4C6FD8),
  ),
);

class ProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const ProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.primary,
    this.height = 10,
  });
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: height,
      color: color,
      backgroundColor: const Color(0xFFD7E3E3),
    ),
  );
}

String formatDuration(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

/// Carte blanche pour des ListTile (le Material garde les effets de toucher).
class TileCard extends StatelessWidget {
  final List<Widget> children;
  const TileCard({super.key, required this.children});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kRadius),
      side: const BorderSide(color: AppColors.line, width: 1.5),
    ),
    child: Column(children: children),
  );
}

/// Zone de page : marges du système, et contenu centré avec une largeur
/// maximale, pour que l'app reste agréable sur tablette et ordinateur.
class PageArea extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const PageArea({super.key, required this.child, this.maxWidth = 640});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    ),
  );
}

/// Écran large (tablette, ordinateur).
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 700;
