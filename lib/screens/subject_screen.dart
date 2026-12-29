import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grade.dart';
import '../widgets/scenery.dart';
import '../widgets/mascot.dart';
import 'dictation_screens.dart';
import 'exercise_screen.dart';
import 'review_screen.dart';

class SubjectScreen extends StatefulWidget {
  final SubjectRef subject;
  const SubjectScreen({super.key, required this.subject});
  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  bool reviewMode = false;
  String domain = 'all';
  late Future<SubjectContent> future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future = context.repo.subject(widget.subject);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final lang = app.uiLang;
    final color = AppColors.fromHex(widget.subject.color);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: Text(
          widget.subject.title[lang] ?? widget.subject.title['fr']!,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: app.subjectGrade(widget.subject.id) == null
                ? const SizedBox()
                : StatChip(
                    icon: Icon(
                      Icons.insights_rounded,
                      size: 18,
                      color: gradeColor(app.subjectGrade(widget.subject.id)!),
                    ),
                    value:
                        '${formatGrade(app.subjectGrade(widget.subject.id)!)}/20',
                  ),
          ),
        ],
      ),
      body: ImageBackground(
        asset: subjectBackground(widget.subject),
        child: PageArea(
          maxWidth: 860,
          child: FutureBuilder<SubjectContent>(
            future: future,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final content = snap.data!;
              if (content.lessons.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Mascot(size: 140),
                        const SizedBox(height: 12),
                        Text(
                          context.tr('levelSoon'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final lessons = content.lessons
                  .where((l) => domain == 'all' || l.domain == domain)
                  .toList();
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModeButton(
                            label: context.tr('play'),
                            selected: !reviewMode,
                            onTap: () => setState(() => reviewMode = false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ModeButton(
                            label: context.tr('review'),
                            selected: reviewMode,
                            onTap: () => setState(() => reviewMode = true),
                          ),
                        ),
                        if (dictationLangOf(widget.subject) != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ModeButton(
                              label: context.tr('dictation'),
                              selected: false,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => DictationListScreen(
                                    subject: widget.subject,
                                    lang: dictationLangOf(widget.subject)!,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 46,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        _chip(context.tr('all'), 'all', color),
                        for (final d in content.domains)
                          _chip(d.title, d.id, color),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: lessons.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final lesson = lessons[i];
                        final idx = content.lessons.indexOf(lesson);
                        final unlocked =
                            idx < 2 ||
                            (app.lessons[content.lessons[idx - 1].id]?.plays ??
                                    0) >
                                0 ||
                            (app.lessons[lesson.id]?.plays ?? 0) > 0;
                        final domainTitle =
                            content.domains
                                .where((d) => d.id == lesson.domain)
                                .map((d) => d.title)
                                .firstOrNull ??
                            '';
                        return _LessonCard(
                          lesson: lesson,
                          domainTitle: domainTitle,
                          subject: widget.subject,
                          color: color,
                          unlocked: unlocked,
                          reviewMode: reviewMode,
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, String id, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ChoiceChip(
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      selected: domain == id,
      selectedColor: color.withValues(alpha: 0.25),
      backgroundColor: Colors.white,
      onSelected: (_) => setState(() => domain = id),
    ),
  );
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    ),
  );
}

class _LessonCard extends StatelessWidget {
  final Lesson lesson;
  final String domainTitle;
  final SubjectRef subject;
  final Color color;
  final bool unlocked;
  final bool reviewMode;
  const _LessonCard({
    required this.lesson,
    required this.domainTitle,
    required this.subject,
    required this.color,
    required this.unlocked,
    required this.reviewMode,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.app.lessons[lesson.id];
    final dir = subject.isRtl ? TextDirection.rtl : TextDirection.ltr;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () {
          if (!unlocked) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(context.tr('locked'))));
            return;
          }
          if (reviewMode) {
            if (lesson.cards.isEmpty) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(context.tr('noCards'))));
              return;
            }
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReviewScreen(subject: subject, lesson: lesson),
              ),
            );
          } else {
            _showLessonSheet(context);
          }
        },
        child: Opacity(
          opacity: unlocked ? 1 : 0.55,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    reviewMode ? Icons.style_rounded : Icons.menu_book_rounded,
                    color: color,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Directionality(
                    textDirection: dir,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                domainTitle,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            if (lesson.sample) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.saffronLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  context.tr('sample'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.saffronDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          lesson.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            for (var s = 1; s <= 3; s++)
                              Icon(
                                Icons.star_rounded,
                                size: 20,
                                color: (p?.stars ?? 0) >= s
                                    ? AppColors.saffron
                                    : const Color(0xFFE2DCD0),
                              ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.edit_note_rounded,
                              size: 20,
                              color: AppColors.muted,
                            ),
                            Text(
                              '${lesson.exercises.length}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Icon(
                  unlocked ? Icons.chevron_right_rounded : Icons.lock_rounded,
                  color: AppColors.muted,
                  textDirection: context.app.isRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLessonSheet(BuildContext context) {
    final dir = subject.isRtl ? TextDirection.rtl : TextDirection.ltr;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('lesson'),
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
              Text(
                lesson.title,
                textDirection: dir,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  controller: scroll,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDecoration(),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              lesson.summary,
                              textDirection: dir,
                              style: const TextStyle(fontSize: 17, height: 1.5),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Écouter',
                            onPressed: () =>
                                Speaker.say(lesson.summary, subject.lang),
                            icon: const Icon(
                              Icons.volume_up_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: context.tr('startSeries'),
                onPressed: () {
                  Speaker.stop();
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ExerciseScreen(subject: subject, lesson: lesson),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
