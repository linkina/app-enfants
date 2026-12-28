import 'package:material_ui/material_ui.dart';

import '../services/notifications.dart';
import '../theme.dart';
import 'common.dart';
import 'scenery.dart';

/// Feuille « Qui apprend maintenant ? » : la liste des enfants de l'appareil,
/// pour passer de l'un à l'autre ou en ajouter un.
Future<void> showProfileSwitcher(BuildContext context) {
  final app = context.app;
  final repo = context.repo;
  final lang = app.uiLang;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cream,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ctx.tr('whoPlays'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            for (final p in app.profiles)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(kRadius),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(kRadius),
                    onTap: () async {
                      Navigator.pop(ctx);
                      if (p.id == app.activeId) return;
                      await app.switchTo(p.id);
                      if (app.remindersOn) {
                        Notifications.refresh(
                          level: app.level,
                          lang: app.uiLang,
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(kRadius),
                        border: Border.all(
                          color: p.id == app.activeId
                              ? AppColors.primary
                              : AppColors.line,
                          width: p.id == app.activeId ? 3 : 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          InitialAvatar(name: p.name, size: 54),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  repo.level(p.level).name[lang] ?? p.level,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (p.id == app.activeId)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                app.startNewProfile();
              },
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(ctx.tr('addChild')),
            ),
          ],
        ),
      ),
    ),
  );
}
