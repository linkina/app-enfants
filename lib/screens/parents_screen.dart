import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../i18n.dart';
import '../models/app_state.dart';
import '../models/content.dart';
import '../services/notifications.dart';
import '../services/reminders.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grade.dart';
import '../widgets/scenery.dart';

/// Espace parents, protégé par une petite question de calcul.
class ParentsScreen extends StatefulWidget {
  /// Pour les tests : ouvre directement le tableau de bord.
  final bool unlocked;
  const ParentsScreen({super.key, this.unlocked = false});
  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  bool unlocked = false;
  late int a, b;
  late List<int> options;
  Future<Map<SubjectRef, SubjectContent>>? subjects;

  @override
  void initState() {
    super.initState();
    _newQuestion();
    if (widget.unlocked) {
      unlocked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final f = context.repo.allSubjects(context.app.level);
          setState(() {
            subjects = f;
          });
        }
      });
    }
  }

  void _newQuestion() {
    final rng = Random();
    a = 6 + rng.nextInt(4);
    b = 6 + rng.nextInt(4);
    final right = a * b;
    final set = <int>{right};
    while (set.length < 3) {
      set.add(right + (rng.nextInt(9) - 4) * (rng.nextBool() ? 1 : 2));
    }
    set.remove(0);
    options = set.toList()..shuffle(rng);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        title: Text(
          context.tr('parentsSpace'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: PageArea(
        maxWidth: 720,
        child: unlocked ? _dashboard(context) : _gate(context),
      ),
    );
  }

  Widget _gate(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 30),
        const Icon(Icons.lock_rounded, size: 56, color: AppColors.primary),
        const SizedBox(height: 10),
        Text(
          context.tr('gateTitle'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          context.tr('gateQuestion', {'a': a, 'b': b}),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20),
        ),
        const SizedBox(height: 24),
        for (final o in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SecondaryButton(
              label: '$o',
              onPressed: () {
                if (o == a * b) {
                  setState(() {
                    unlocked = true;
                    subjects = context.repo.allSubjects(context.app.level);
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('gateWrong'))),
                  );
                  setState(_newQuestion);
                }
              },
            ),
          ),
      ],
    ),
  );

  Widget _dashboard(BuildContext context) {
    final app = context.app;
    final lang = app.uiLang;
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final days = [
      for (var i = 0; i < 7; i++)
        AppState.dayKey(monday.add(Duration(days: i))),
    ];
    final secs = [for (final d in days) app.secondsByDay[d] ?? 0];
    final maxSecs = secs.fold<int>(60, max);
    final activeDays = days
        .where((d) => (app.activitiesByDay[d] ?? 0) > 0)
        .length;
    final activities = days.fold<int>(
      0,
      (s, d) => s + (app.activitiesByDay[d] ?? 0),
    );
    final minutes = (secs.fold<int>(0, (s, v) => s + v) / 60).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Text(
          context.tr('followChild'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        Text(
          '${app.name} · ${context.repo.level(app.level).name[lang]}',
          style: const TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Row(
            children: [
              Icon(
                Icons.insights_rounded,
                size: 36,
                color: app.overallGrade == null
                    ? AppColors.muted
                    : gradeColor(app.overallGrade!),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('statGrade'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      app.overallGrade == null
                          ? context.tr('toDiscover')
                          : '${context.tr(gradeLevelKey(app.overallGrade!))}${(app.weekChange('_all')?.abs() ?? 0) < 0.25 ? '' : '\n${context.tr('weekChange', {'d': '${app.weekChange('_all')! > 0 ? '+' : ''}${formatGrade(app.weekChange('_all')!, precise: true, lang: lang)}'})}'}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (app.overallGrade != null)
                Text(
                  '${formatGrade(app.overallGrade!, precise: true, lang: lang)}/20',
                  style: TextStyle(
                    fontFamily: kNumberFont,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: gradeColor(app.overallGrade!),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('thisWeek'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${(secs[i] / 60).round()}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            Container(
                              height: max(4, 80 * secs[i] / maxSecs),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: days[i] == AppState.today
                                    ? AppColors.saffron
                                    : AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Tr.weekdays[lang]![i],
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                fontSize: lang == 'ar' ? 10 : 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 24),
              Row(
                children: [
                  _mini(context, '$activeDays', 'activeDays'),
                  _mini(context, '$activities', 'activities'),
                  _mini(context, '$minutes', 'minutes'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          context.tr('bySubject'),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        FutureBuilder<Map<SubjectRef, SubjectContent>>(
          future: subjects,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return Column(
              children: [
                for (final e in snap.data!.entries)
                  _subjectRow(context, e.key, e.value),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Text(
          context.tr('settings'),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        TileCard(
          children: [
            ListTile(
              leading: const Icon(
                Icons.school_rounded,
                color: AppColors.primary,
              ),
              title: Text(
                context.tr('changeLevel'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: DropdownButton<String>(
                value: app.level,
                underline: const SizedBox(),
                items: [
                  for (final l in context.repo.levels)
                    DropdownMenuItem(
                      value: l.id,
                      enabled: l.available,
                      child: Text(l.name[lang] ?? l.id),
                    ),
                ],
                onChanged: (v) => setState(() {
                  app.update(() => app.level = v ?? app.level);
                  if (app.remindersOn) {
                    Notifications.refresh(level: app.level, lang: app.uiLang);
                  }
                  subjects = context.repo.allSubjects(app.level);
                }),
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(
                Icons.notifications_active_rounded,
                color: AppColors.primary,
              ),
              title: Text(
                context.tr('reminders'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(context.tr('remindersHint')),
              value: app.remindersOn,
              onChanged: (on) async {
                final messenger = ScaffoldMessenger.of(context);
                if (!Reminders.available && !Notifications.available) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(context.tr('remindersOff'))),
                  );
                  return;
                }
                if (on) {
                  final ok = await _scheduleReminder(context);
                  if (!ok && context.mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(context.tr('remindersDenied'))),
                    );
                    return;
                  }
                  // Messages envoyés depuis la console Firebase, si elle est prête.
                  await Notifications.enable(
                    level: app.level,
                    lang: app.uiLang,
                  );
                } else {
                  await Reminders.cancel();
                  await Notifications.disable();
                }
                app.update(() => app.remindersOn = on);
              },
            ),
            if (app.remindersOn) ...[
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.schedule_rounded,
                  color: AppColors.primary,
                ),
                title: Text(
                  context.tr('reminderTime'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: Text(
                  '${app.reminderHour.toString().padLeft(2, '0')}:${app.reminderMinute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontFamily: kNumberFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                onTap: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: app.reminderHour,
                      minute: app.reminderMinute,
                    ),
                  );
                  if (t == null || !context.mounted) return;
                  app.update(() {
                    app.reminderHour = t.hour;
                    app.reminderMinute = t.minute;
                  });
                  await _scheduleReminder(context);
                },
              ),
            ],
            const Divider(height: 1),
            ListTile(
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.bad,
              ),
              title: Text(
                context.tr('resetProgress'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.bad,
                ),
              ),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    content: Text(context.tr('resetConfirm')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(context.tr('cancel')),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(context.tr('confirm')),
                      ),
                    ],
                  ),
                );
                if (ok == true) await app.reset();
              },
            ),
            if (app.profiles.length > 1) ...[
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.person_remove_rounded,
                  color: AppColors.bad,
                ),
                title: Text(
                  context.tr('deleteChild'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.bad,
                  ),
                ),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      content: Text(
                        context.tr('deleteChildConfirm', {'name': app.name}),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(context.tr('cancel')),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(context.tr('confirm')),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    navigator.popUntil((r) => r.isFirst);
                    await app.deleteActiveProfile();
                  }
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<bool> _scheduleReminder(BuildContext context) {
    final app = context.app;
    return Reminders.schedule(
      hour: app.reminderHour,
      minute: app.reminderMinute,
      title: context.tr('reminderTitle'),
      body: context.tr('reminderBody'),
    );
  }

  Widget _mini(BuildContext context, String value, String key) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        Text(
          context.tr(key),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _subjectRow(BuildContext context, SubjectRef s, SubjectContent c) {
    final app = context.app;
    final lang = app.uiLang;
    final played = c.lessons
        .where((l) => (app.lessons[l.id]?.plays ?? 0) > 0)
        .toList();
    final color = AppColors.fromHex(s.color);
    final grade = app.subjectGrade(s.id);
    final change = app.weekChange(s.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration(),
      child: Row(
        children: [
          SubjectPicto(subject: s, size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.title[lang] ?? s.title['fr']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                ProgressBar(
                  value: c.lessons.isEmpty
                      ? 0
                      : played.length / c.lessons.length,
                  color: color,
                  height: 8,
                ),
                const SizedBox(height: 2),
                Text(
                  played.isEmpty
                      ? context.tr('notStarted')
                      : context.tr('lessonsOf', {
                          'a': played.length,
                          'b': c.lessons.length,
                        }),
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (grade != null)
                  Text(
                    '${context.tr(gradeLevelKey(grade))}${change == null || change.abs() < 0.25 ? '' : '\n${context.tr('weekChange', {'d': '${change > 0 ? '+' : ''}${formatGrade(change, precise: true, lang: lang)}'})}'}',
                    style: TextStyle(
                      color: gradeColor(grade),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (grade != null)
            Text(
              '${formatGrade(grade, precise: true, lang: lang)}/20',
              style: TextStyle(
                fontFamily: kNumberFont,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: gradeColor(grade),
              ),
            ),
        ],
      ),
    );
  }
}
