import 'package:material_ui/material_ui.dart';

import '../i18n.dart';
import '../models/app_state.dart';
import '../models/badges.dart';
import '../models/content.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grade.dart';
import '../widgets/mascot.dart';
import '../widgets/scenery.dart';
import 'exercise_screen.dart';

class SessionEndScreen extends StatefulWidget {
  final SessionResult result;
  final SubjectRef subject;
  final Lesson lesson;
  const SessionEndScreen({
    super.key,
    required this.result,
    required this.subject,
    required this.lesson,
  });
  @override
  State<SessionEndScreen> createState() => _SessionEndScreenState();
}

class _SessionEndScreenState extends State<SessionEndScreen> {
  bool showStreak = false;

  @override
  void initState() {
    super.initState();
    showStreak = widget.result.streakIncreased;
  }

  @override
  Widget build(BuildContext context) {
    if (showStreak) {
      return StreakScreen(onContinue: () => setState(() => showStreak = false));
    }
    final r = widget.result;
    final lang = context.app.uiLang;
    return Scaffold(
      body: SceneBackground(
        scene: Scene.sand,
        child: PageArea(
          maxWidth: 600,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                PopIn(
                  child: Mascot(
                    size: 210,
                    pose: r.stars >= 2
                        ? MascotPose.cheerBooks
                        : MascotPose.book,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('seriesDone'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var s = 1; s <= 3; s++)
                      Icon(
                        Icons.star_rounded,
                        size: 44,
                        color: r.stars >= s
                            ? AppColors.saffron
                            : const Color(0xFFE2DCD0),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _Stat(
                      label: context.tr('score'),
                      value: '${r.correct}/${r.total}',
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    _Stat(
                      label: context.tr('gradeWord'),
                      value: r.total == 0
                          ? '–'
                          : '${formatGrade(r.correct / r.total * 20)}/20',
                      color: const Color(0xFF4C6FD8),
                    ),
                    const SizedBox(width: 10),
                    _Stat(
                      label: context.tr('time'),
                      value: formatDuration(r.seconds),
                      color: AppColors.saffronDark,
                    ),
                  ],
                ),
                if (r.newBadges.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: cardDecoration(
                      color: AppColors.saffronLight,
                      border: const Color(0xFFF3D9A6),
                    ),
                    child: Column(
                      children: [
                        Text(
                          context.tr('newBadge'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final b in r.newBadges)
                              BadgeBubble(
                                badge: b,
                                earned: true,
                                size: 58,
                                label: b.name[lang],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                PrimaryButton(
                  label: context.tr('again'),
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => ExerciseScreen(
                        subject: widget.subject,
                        lesson: widget.lesson,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: context.tr('backHome'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: cardDecoration(),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: kNumberFont,
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Célébration de la lanterne quand l'enfant apprend un nouveau jour.
class StreakScreen extends StatelessWidget {
  final VoidCallback onContinue;
  const StreakScreen({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final lang = app.uiLang;
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A6B),
      body: SceneBackground(
        scene: Scene.night,
        child: PageArea(
          maxWidth: 600,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Center(
                  child: LanternArt(height: 190, glow: true, animate: true),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('streakTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFFD54A),
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  app.currentStreak == 1
                      ? context.tr('streakDay1')
                      : context.tr('streakDays', {'n': app.currentStreak}),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Builder(
                        builder: (_) {
                          final day = monday.add(Duration(days: i));
                          final key = AppState.dayKey(day);
                          final active = (app.activitiesByDay[key] ?? 0) > 0;
                          final isToday = key == AppState.today;
                          return Column(
                            children: [
                              Text(
                                Tr.weekdays[lang]![i],
                                style: TextStyle(
                                  color: isToday
                                      ? const Color(0xFFFFD54A)
                                      : const Color(0xFFD6DBF5),
                                  fontSize: lang == 'ar' ? 11 : 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active
                                      ? const Color(0xFFFFD54A)
                                      : const Color(0x2EFFFFFF),
                                  shape: BoxShape.circle,
                                  border: isToday
                                      ? Border.all(
                                          color: const Color(0xFFFFE9A6),
                                          width: 2.5,
                                        )
                                      : null,
                                ),
                                child: Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    fontFamily: kNumberFont,
                                    color: active
                                        ? AppColors.ink
                                        : Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  context.tr('streakText'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 17),
                ),
                const Spacer(),
                PrimaryButton.gold(
                  label: context.tr('continue'),
                  onPressed: onContinue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BadgeBubble extends StatelessWidget {
  final BadgeDef badge;
  final bool earned;
  final double size;
  final String? label;
  const BadgeBubble({
    super.key,
    required this.badge,
    required this.earned,
    this.size = 64,
    this.label,
  });

  static const _catColors = {
    BadgeCat.discovery: Color(0xFF2FA36B),
    BadgeCat.progress: Color(0xFF4C6FD8),
    BadgeCat.performance: Color(0xFFE8664A),
    BadgeCat.steady: Color(0xFFF2A93B),
  };

  @override
  Widget build(BuildContext context) {
    final c = _catColors[badge.cat]!;
    return SizedBox(
      width: size + 18,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: earned ? c : const Color(0xFFEDE7DC),
              border: Border.all(
                color: earned ? Colors.white : const Color(0xFFE0D8CB),
                width: 3,
              ),
              boxShadow: earned
                  ? [BoxShadow(color: c.withValues(alpha: 0.4), blurRadius: 10)]
                  : null,
            ),
            child: Icon(
              badge.icon,
              color: earned ? Colors.white : const Color(0xFFB9B1A3),
              size: size * 0.5,
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 4),
            Text(
              label!,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: earned ? AppColors.ink : AppColors.muted,
                height: 1.1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
