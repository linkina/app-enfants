import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final icons = {
      'ch1': Icons.play_circle_rounded,
      'ch2': Icons.emoji_events_rounded,
      'ch3': Icons.style_rounded,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.tr('challengesToday'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Mascot(size: 80),
          ],
        ),
        const SizedBox(height: 12),
        for (final c in app.dailyChallenges)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: cardDecoration(
                color: c.value >= c.goal ? AppColors.goodLight : Colors.white,
                border: c.value >= c.goal ? AppColors.good : AppColors.line,
              ),
              child: Row(
                children: [
                  Icon(
                    icons[c.id],
                    size: 40,
                    color: c.value >= c.goal
                        ? AppColors.good
                        : AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(c.id),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ProgressBar(
                          value: c.value / c.goal,
                          color: c.value >= c.goal
                              ? AppColors.good
                              : AppColors.saffron,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.value >= c.goal
                              ? '${context.tr('done')} · +${c.xp} XP'
                              : '${c.value.clamp(0, c.goal)}/${c.goal} · ${context.tr('reward')} +${c.xp} XP',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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
