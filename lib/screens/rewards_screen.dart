import 'package:material_ui/material_ui.dart';

import '../models/badges.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'session_end_screen.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final lang = app.uiLang;
    final cats = {
      BadgeCat.discovery: 'catDiscovery',
      BadgeCat.progress: 'catProgress',
      BadgeCat.performance: 'catPerformance',
      BadgeCat.steady: 'catSteady',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Text(
          context.tr('badges'),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            StatChip(
              icon: const Icon(
                Icons.star_rounded,
                color: AppColors.saffron,
                size: 20,
              ),
              value: '${app.totalStars}',
            ),
            const SizedBox(width: 8),
            StatChip(
              icon: const Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFFE8664A),
                size: 20,
              ),
              value: '${app.badges.length}',
            ),
          ],
        ),
        for (final entry in cats.entries) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                context.tr(entry.value),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '${allBadges.where((b) => b.cat == entry.key && app.badges.contains(b.id)).length}/${allBadges.where((b) => b.cat == entry.key).length}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            decoration: cardDecoration(),
            child: Wrap(
              alignment: WrapAlignment.spaceAround,
              runSpacing: 12,
              children: [
                for (final b in allBadges.where((b) => b.cat == entry.key))
                  BadgeBubble(
                    badge: b,
                    earned: app.badges.contains(b.id),
                    label: b.name[lang],
                    size: 58,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
