import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grade.dart';
import '../widgets/mascot.dart';
import '../widgets/profile_switcher.dart';
import '../widgets/scenery.dart';
import 'parents_screen.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onReplayTour;
  const ProfileScreen({super.key, required this.onReplayTour});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final lang = app.uiLang;
    final level = context.repo.level(app.level);
    final stats = [
      (
        LanternIcon(size: 20, light: app.litToday ? 1 : 0) as Widget,
        '${app.currentStreak}',
        'statStreak',
      ),
      (
        const Icon(Icons.menu_book_rounded, color: AppColors.primary),
        '${app.lessonsDone}',
        'statLessons',
      ),
      (
        Icon(
          Icons.insights_rounded,
          color: app.overallGrade == null
              ? AppColors.muted
              : gradeColor(app.overallGrade!),
        ),
        app.overallGrade == null ? '–' : '${formatGrade(app.overallGrade!)}/20',
        'statGrade',
      ),
      (
        const Icon(Icons.verified_rounded, color: AppColors.good),
        '${app.perfectSessions}',
        'statPerfect',
      ),
      (
        const Icon(Icons.star_rounded, color: AppColors.saffron, size: 28),
        '${app.totalStars}',
        'statStars',
      ),
      (
        const Icon(
          Icons.workspace_premium_rounded,
          color: Color(0xFFE8664A),
          size: 28,
        ),
        '${app.badges.length}',
        'statBadges',
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Center(child: InitialAvatar(name: app.name, size: 120)),
        const SizedBox(height: 8),
        Text(
          app.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        Text(
          level.name[lang] ?? level.name['fr']!,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width >= 700 ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.1,
          children: [
            for (final s in stats)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: cardDecoration(),
                child: Row(
                  children: [
                    SizedBox(width: 32, child: Center(child: s.$1)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$2,
                            style: const TextStyle(
                              fontFamily: kNumberFont,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            context.tr(s.$3),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        TileCard(
          children: [
            ListTile(
              leading: const Icon(
                Icons.switch_account_rounded,
                color: AppColors.primary,
              ),
              title: Text(
                context.tr('switchChild'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: app.profiles.length > 1
                  ? Text(
                      app.profiles.map((p) => p.name).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : Text(context.tr('addChild')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showProfileSwitcher(context),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(
                Icons.family_restroom_rounded,
                color: AppColors.primary,
              ),
              title: Text(
                context.tr('parentsSpace'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ParentsScreen())),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(
                Icons.translate_rounded,
                color: AppColors.primary,
              ),
              title: Text(
                context.tr('appLanguage'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: DropdownButton<String>(
                value: app.uiLang,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'ar', child: Text('العربية')),
                  DropdownMenuItem(value: 'fr', child: Text('Français')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (v) =>
                    app.update(() => app.uiLang = v ?? app.uiLang),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.tour_rounded, color: AppColors.primary),
              title: Text(
                context.tr('replayTour'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: onReplayTour,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset('assets/images/logo.webp', width: 72),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Fanoosi 0.1',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ],
    );
  }
}
