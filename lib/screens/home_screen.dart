import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../widgets/profile_switcher.dart';
import '../widgets/scenery.dart';
import 'subject_screen.dart';

class HomeScreen extends StatelessWidget {
  final GlobalKey streakKey;
  final GlobalKey challengeKey;
  final GlobalKey subjectsKey;
  const HomeScreen({
    super.key,
    required this.streakKey,
    required this.challengeKey,
    required this.subjectsKey,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final lang = app.uiLang;
    final level = context.repo.level(app.level);
    final good = app.dailyChallenges[1];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Row(
          children: [
            Semantics(
              button: true,
              label: context.tr('switchChild'),
              child: GestureDetector(
                onTap: () => showProfileSwitcher(context),
                child: InitialAvatar(name: app.name, size: 56),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('hello', {'name': app.name}),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    level.name[lang] ?? level.name['fr']!,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              key: streakKey,
              child: StatChip(
                icon: LanternIcon(size: 15, light: app.litToday ? 1 : 0),
                value: '${app.currentStreak}',
                valueSize: 24,
                background: app.litToday
                    ? AppColors.saffronLight
                    : Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            StatChip(icon: coinIcon(18), value: '${app.coins}'),
            const SizedBox(width: 8),
            StatChip(icon: xpIcon(20), value: '${app.xp}'),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          key: challengeKey,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF14807F), Color(0xFF0B5A5E)],
            ),
            borderRadius: BorderRadius.circular(kRadius + 4),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x330B5357),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: CustomPaint(
            painter: const SoftTexturePainter(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Floating(amplitude: 5, child: Mascot(size: 84)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.saffron,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            context.tr('dailyChallenge'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('dailyChallengeText'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ProgressBar(
                          value: good.value / good.goal,
                          color: AppColors.saffron,
                          height: 8,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${good.value.clamp(0, good.goal)}/${good.goal} · ${context.tr('reward')} +${good.xp} XP',
                          style: const TextStyle(
                            color: Color(0xFFD6EFEE),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          context.tr('pickSubject'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        GridView.count(
          key: subjectsKey,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.15,
          children: [for (final s in level.subjects) _SubjectTile(subject: s)],
        ),
        if (!level.available) ...[
          const SizedBox(height: 14),
          Text(
            context.tr('levelSoon'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}

class _SubjectTile extends StatelessWidget {
  final SubjectRef subject;
  const _SubjectTile({required this.subject});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(subject.color);
    final lang = context.app.uiLang;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => SubjectScreen(subject: subject)),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              color.withValues(alpha: 0.12),
              const Color(0xFFFFFCF7),
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x220B5357),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: SubjectPicto(subject: subject, size: 88)),
              const SizedBox(height: 8),
              Text(
                subject.title[lang] ?? subject.title['fr']!,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
