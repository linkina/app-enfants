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
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color = AppColors.primary,
    this.shadow = AppColors.primaryDark,
    this.textColor = Colors.white,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 56,
          decoration: BoxDecoration(
            color: enabled ? color : const Color(0xFFD6D2CA),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: enabled ? shadow : const Color(0xFFB9B4AA),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: enabled ? textColor : const Color(0xFF7D786F),
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(
                  icon,
                  color: enabled ? textColor : const Color(0xFF7D786F),
                ),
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
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

/// Bulle de la mascotte, avec bouton de lecture à voix haute.
class MascotBubble extends StatelessWidget {
  final String text;
  final String speakLang;
  final double mascotSize;
  final bool happy;
  final TextDirection? textDirection;
  const MascotBubble({
    super.key,
    required this.text,
    required this.speakLang,
    this.mascotSize = 78,
    this.happy = false,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Mascot(size: mascotSize, happy: happy, lantern: false),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    text,
                    textDirection: textDirection,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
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

class StatChip extends StatelessWidget {
  final Widget icon;
  final String value;
  final Color background;
  const StatChip({
    super.key,
    required this.icon,
    required this.value,
    this.background = Colors.white,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 5),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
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
      backgroundColor: const Color(0xFFEDE7DC),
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
