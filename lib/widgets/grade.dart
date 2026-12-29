import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'common.dart';

/// Niveau en mots d'après la note sur 20.
String gradeLevelKey(double g) => g >= 18
    ? 'gVeryGood'
    : g >= 16
    ? 'gGood'
    : g >= 12
    ? 'gOk'
    : g >= 8
    ? 'gFragile'
    : 'gRework';

Color gradeColor(double g) => g >= 16
    ? AppColors.good
    : g >= 12
    ? AppColors.primary
    : g >= 8
    ? AppColors.saffronDark
    : AppColors.bad;

/// Note arrondie à l'entier (« 14 »), ou au demi point avec [precise].
String formatGrade(double g, {bool precise = false, String lang = 'fr'}) {
  if (!precise) return '${g.round()}';
  final v = (g * 2).round() / 2;
  final s = v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
  return lang == 'fr' ? s.replaceAll('.', ',') : s;
}

/// Petit rond avec la note, pour les cartes des matières.
class GradeBadge extends StatelessWidget {
  final double grade;
  final double size;
  const GradeBadge({super.key, required this.grade, this.size = 34});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: gradeColor(grade),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2.5),
      boxShadow: const [
        BoxShadow(
          color: Color(0x330B5357),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Text(
      formatGrade(grade),
      style: TextStyle(
        fontFamily: kNumberFont,
        color: Colors.white,
        fontSize: size * 0.42,
        fontWeight: FontWeight.w700,
        height: 1.1,
      ),
    ),
  );
}

/// Pastille « Mon niveau : 14/20 · Satisfaisant » de l'accueil.
class LevelChip extends StatelessWidget {
  final double? grade;
  const LevelChip({super.key, required this.grade});
  @override
  Widget build(BuildContext context) {
    final g = grade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Icon(
            Icons.insights_rounded,
            size: 20,
            color: g == null ? AppColors.muted : gradeColor(g),
          ),
          const SizedBox(width: 6),
          Text(
            '${context.tr('myLevel')} : ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
          if (g == null)
            Text(
              context.tr('toDiscover'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            )
          else ...[
            Text(
              '${formatGrade(g)}/20',
              style: TextStyle(
                fontFamily: kNumberFont,
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: gradeColor(g),
              ),
            ),
            Text(
              ' · ${context.tr(gradeLevelKey(g))}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}
