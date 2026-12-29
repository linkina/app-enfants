import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../widgets/scenery.dart';
import 'session_end_screen.dart';

/// Une série d'exercices (10 au plus) tirée d'une leçon.
class ExerciseScreen extends StatefulWidget {
  final SubjectRef subject;
  final Lesson lesson;
  const ExerciseScreen({
    super.key,
    required this.subject,
    required this.lesson,
  });
  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  static const maxPerSeries = 10;
  final rng = Random();
  final watch = Stopwatch()..start();
  late final List<Exercise> series;
  int index = 0;
  int correctCount = 0;
  bool checked = false;
  bool lastCorrect = false;
  late _Answer ans;

  @override
  void initState() {
    super.initState();
    final all = List<Exercise>.from(widget.lesson.exercises);
    if (all.length > maxPerSeries) {
      final keep = (List<int>.generate(
        all.length,
        (i) => i,
      )..shuffle(rng)).take(maxPerSeries).toList()..sort();
      series = [for (final i in keep) all[i]];
    } else {
      series = all;
    }
    ans = _Answer.forExercise(series[0], rng);
  }

  @override
  void dispose() {
    Speaker.stop();
    super.dispose();
  }

  Exercise get ex => series[index];
  String get lang => widget.subject.lang;
  TextDirection get dir =>
      widget.subject.isRtl ? TextDirection.rtl : TextDirection.ltr;

  void check() {
    final ok = ans.isCorrect(ex);
    setState(() {
      checked = true;
      lastCorrect = ok;
      if (ok) correctCount++;
    });
  }

  void next() {
    Speaker.stop();
    if (index + 1 >= series.length) {
      watch.stop();
      final result = context.app.recordSession(
        subjectId: widget.subject.id,
        lessonId: widget.lesson.id,
        correct: correctCount,
        total: series.length,
        seconds: watch.elapsed.inSeconds,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SessionEndScreen(
            result: result,
            subject: widget.subject,
            lesson: widget.lesson,
          ),
        ),
      );
      return;
    }
    setState(() {
      index++;
      checked = false;
      ans = _Answer.forExercise(series[index], rng);
    });
  }

  Future<void> confirmQuit() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFFFFFAF1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  tooltip: context.tr('stay'),
                  onPressed: () => Navigator.pop(ctx, false),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
              const LanternArt(height: 110, leaves: true),
              const SizedBox(height: 10),
              Text(
                context.tr('quitTitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                context.tr('quitText'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: context.tr('quit'),
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SecondaryButton(
                      label: context.tr('stay'),
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (quit == true && mounted) Navigator.of(context).pop();
  }

  void showExplanation() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb_rounded, color: AppColors.saffron),
                const SizedBox(width: 6),
                Text(
                  context.tr('explanation'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Écouter',
                  onPressed: () => Speaker.say(ex.explain, lang),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ex.explain,
              textDirection: dir,
              style: const TextStyle(fontSize: 17, height: 1.5),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: context.tr('gotIt'),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  /// Compréhension de l'écrit : le texte reste consultable pendant les questions.
  void showText() {
    final lesson = widget.lesson;
    final textDir = widget.subject.isRtl
        ? TextDirection.rtl
        : TextDirection.ltr;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFCF6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    lesson.title,
                    textDirection: textDir,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      Speaker.say(lesson.summary, widget.subject.lang),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              lesson.summary,
              textDirection: textDir,
              style: const TextStyle(fontSize: 17, height: 1.55),
            ),
          ],
        ),
      ),
    ).whenComplete(Speaker.stop);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) confirmQuit();
      },
      child: Scaffold(
        body: ImageBackground(
          asset: subjectBackground(widget.subject),
          veil: 0.6,
          child: PageArea(
            maxWidth: 680,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 18, 4),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: context.tr('quit'),
                        onPressed: confirmQuit,
                        icon: const Icon(Icons.close_rounded, size: 30),
                      ),
                      Expanded(
                        child: ProgressBar(
                          value: (index + (checked ? 1 : 0)) / series.length,
                          height: 14,
                        ),
                      ),
                      if (widget.lesson.domain == 'comprehension')
                        IconButton(
                          tooltip: context.tr('rereadText'),
                          onPressed: showText,
                          icon: const Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                      const SizedBox(width: 10),
                      Text(
                        '${index + 1}/${series.length}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                    children: [
                      MascotBubble(
                        text: ex.prompt,
                        speakLang: lang,
                        textDirection: dir,
                        mascotSize: 70,
                      ),
                      const SizedBox(height: 18),
                      Directionality(textDirection: dir, child: _body()),
                    ],
                  ),
                ),
                _bottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar() {
    if (!checked) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
        child: PrimaryButton(
          label: context.tr('check'),
          onPressed: ans.isComplete(ex) ? check : null,
        ),
      );
    }
    final bg = lastCorrect ? AppColors.goodLight : AppColors.badLight;
    final fg = lastCorrect ? AppColors.good : AppColors.bad;
    return Container(
      color: bg,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                lastCorrect ? Icons.check_circle_rounded : Icons.info_rounded,
                color: fg,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr(lastCorrect ? 'goodJob' : 'notQuite'),
                  style: TextStyle(
                    color: fg,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (!lastCorrect) ...[
            const SizedBox(height: 6),
            Text(
              '${context.tr('rightAnswer')} :',
              style: TextStyle(color: fg, fontWeight: FontWeight.w700),
            ),
            Text(
              ex.correctText(lang),
              textDirection: dir,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (ex.explain.isNotEmpty && !lastCorrect) ...[
            SecondaryButton(
              label: context.tr('explanation'),
              color: fg,
              onPressed: showExplanation,
            ),
            const SizedBox(height: 10),
          ],
          PrimaryButton(
            label: context.tr('continue'),
            color: lastCorrect ? AppColors.good : AppColors.bad,
            shadow: lastCorrect
                ? const Color(0xFF146B43)
                : const Color(0xFFA9401D),
            onPressed: next,
          ),
        ],
      ),
    );
  }

  Widget _body() {
    switch (ex.type) {
      case ExerciseType.qcm:
      case ExerciseType.tf:
        return _choices();
      case ExerciseType.fill:
        return _fill();
      case ExerciseType.order:
        return _order();
      case ExerciseType.match:
        return _match();
    }
  }

  // QCM et Vrai/Faux
  Widget _choices() {
    final labels = ans.optionLabels(ex, lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ex.text != null && ex.text!.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(
              color: AppColors.saffronLight,
              border: const Color(0xFFF3D9A6),
            ),
            child: Text(
              ex.text!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        for (var i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              label: labels[i],
              state: !checked
                  ? (ans.selected == i ? _TileState.selected : _TileState.idle)
                  : (ans.isOptionCorrect(ex, i)
                        ? _TileState.good
                        : (ans.selected == i
                              ? _TileState.bad
                              : _TileState.idle)),
              onTap: checked ? null : () => setState(() => ans.selected = i),
            ),
          ),
      ],
    );
  }

  // Texte à trous
  Widget _fill() {
    final parts = (ex.text ?? '').split('___');
    final spans = <Widget>[];
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        spans.add(
          Text(
            parts[i],
            style: const TextStyle(
              fontSize: 19,
              height: 1.6,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }
      if (i < parts.length - 1) {
        final value = ans.filled[i];
        Color border = AppColors.primary;
        Color bg = Colors.white;
        if (checked) {
          final ok = ans.blankCorrect(ex, i);
          border = ok ? AppColors.good : AppColors.bad;
          bg = ok ? AppColors.goodLight : AppColors.badLight;
        }
        spans.add(
          GestureDetector(
            onTap: checked || value == null
                ? null
                : () => setState(() => ans.filled[i] = null),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              constraints: const BoxConstraints(minWidth: 70),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border, width: 2),
              ),
              child: Text(
                value ?? ' ',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(
            color: AppColors.primaryLight,
            border: const Color(0xFFC6E3E1),
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: spans,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.tr('tapToFill'),
          textDirection: context.app.isRtl
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final c in ans.choiceOrder)
              _Tag(
                label: c,
                onTap: checked
                    ? null
                    : () => setState(() {
                        final empty = ans.filled.indexWhere((f) => f == null);
                        if (empty >= 0) ans.filled[empty] = c;
                      }),
              ),
          ],
        ),
      ],
    );
  }

  // Ranger dans l'ordre
  Widget _order() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < ex.items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _OptionTile(
                    label: i < ans.picked.length ? ans.picked[i] : '',
                    compact: true,
                    state: i >= ans.picked.length
                        ? _TileState.empty
                        : !checked
                        ? _TileState.selected
                        : (ans.picked[i] == ex.items[i]
                              ? _TileState.good
                              : _TileState.bad),
                    onTap: checked || i >= ans.picked.length
                        ? null
                        : () => setState(() => ans.picked.removeAt(i)),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          context.tr('tapInOrder'),
          textDirection: context.app.isRtl
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final it in ans.choiceOrder)
              if (!ans.picked.contains(it))
                _Tag(
                  label: it,
                  onTap: checked
                      ? null
                      : () => setState(() => ans.picked.add(it)),
                ),
          ],
        ),
      ],
    );
  }

  // Associer
  static const _pairColors = [
    Color(0xFF4C6FD8),
    Color(0xFFE8664A),
    Color(0xFF2FA36B),
    Color(0xFF8E5BD9),
    Color(0xFFC98316),
    Color(0xFF0F6E74),
  ];

  Widget _match() {
    final lefts = ex.pairs.map((p) => p[0]).toList();
    Widget cell(String label, {required bool left, required int i}) {
      int? pairIndex;
      if (left) {
        if (ans.matches.containsKey(i)) pairIndex = i;
      } else {
        for (final e in ans.matches.entries) {
          if (e.value == i) pairIndex = e.key;
        }
      }
      Color border = AppColors.line;
      Color bg = Colors.white;
      if (left && ans.selectedLeft == i) {
        border = AppColors.primary;
        bg = AppColors.primaryLight;
      }
      if (pairIndex != null) {
        final c = _pairColors[pairIndex % _pairColors.length];
        border = c;
        bg = c.withValues(alpha: 0.12);
        if (checked) {
          final ok = ans.matchCorrect(ex, pairIndex);
          border = ok ? AppColors.good : AppColors.bad;
          bg = ok ? AppColors.goodLight : AppColors.badLight;
        }
      }
      return Semantics(
        button: true,
        child: GestureDetector(
          onTap: checked
              ? null
              : () => setState(() {
                  if (left) {
                    if (ans.matches.containsKey(i)) {
                      ans.matches.remove(i);
                    }
                    ans.selectedLeft = i;
                  } else if (ans.selectedLeft != null) {
                    ans.matches.removeWhere((k, v) => v == i);
                    ans.matches[ans.selectedLeft!] = i;
                    ans.selectedLeft = null;
                  }
                }),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: 2),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('tapPairs'),
          textDirection: context.app.isRtl
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (var i = 0; i < lefts.length; i++)
                    cell(lefts[i], left: true, i: i),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  for (var j = 0; j < ans.rightOrder.length; j++)
                    cell(
                      ex.pairs[ans.rightOrder[j]][1],
                      left: false,
                      i: ans.rightOrder[j],
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Réponse en cours de l'enfant pour un exercice.
class _Answer {
  int? selected;
  List<int> optionOrder = [];
  List<String?> filled = [];
  List<String> choiceOrder = [];
  List<String> picked = [];
  Map<int, int> matches =
      {}; // index gauche -> index de la paire choisie à droite
  int? selectedLeft;
  List<int> rightOrder = [];

  _Answer.forExercise(Exercise ex, Random rng) {
    switch (ex.type) {
      case ExerciseType.qcm:
        optionOrder = List<int>.generate(ex.options.length, (i) => i)
          ..shuffle(rng);
        break;
      case ExerciseType.tf:
        optionOrder = [0, 1];
        break;
      case ExerciseType.fill:
        filled = List<String?>.filled(ex.answers.length, null);
        final pool = {...ex.choices, ...ex.answers}.toList()..shuffle(rng);
        choiceOrder = pool;
        break;
      case ExerciseType.order:
        choiceOrder = List<String>.from(ex.items);
        while (ex.items.length > 1 && _sameList(choiceOrder, ex.items)) {
          choiceOrder.shuffle(rng);
        }
        break;
      case ExerciseType.match:
        rightOrder = List<int>.generate(ex.pairs.length, (i) => i);
        while (ex.pairs.length > 1 &&
            _sameList(
              rightOrder,
              List<int>.generate(ex.pairs.length, (i) => i),
            )) {
          rightOrder.shuffle(rng);
        }
        break;
    }
  }

  static bool _sameList<T>(List<T> a, List<T> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  List<String> optionLabels(Exercise ex, String lang) =>
      ex.type == ExerciseType.tf
      ? [Exercise.trueWord(lang), Exercise.falseWord(lang)]
      : [for (final i in optionOrder) ex.options[i]];

  bool isOptionCorrect(Exercise ex, int shown) => ex.type == ExerciseType.tf
      ? (shown == 0) == ex.truth
      : optionOrder[shown] == ex.answer;

  bool blankCorrect(Exercise ex, int i) =>
      _norm(filled[i] ?? '') == _norm(ex.answers[i]);
  bool matchCorrect(Exercise ex, int left) => matches[left] == left;

  static String _norm(String s) => s.trim().toLowerCase();

  bool isComplete(Exercise ex) {
    switch (ex.type) {
      case ExerciseType.qcm:
      case ExerciseType.tf:
        return selected != null;
      case ExerciseType.fill:
        return filled.every((f) => f != null);
      case ExerciseType.order:
        return picked.length == ex.items.length;
      case ExerciseType.match:
        return matches.length == ex.pairs.length;
    }
  }

  bool isCorrect(Exercise ex) {
    switch (ex.type) {
      case ExerciseType.qcm:
      case ExerciseType.tf:
        return selected != null && isOptionCorrect(ex, selected!);
      case ExerciseType.fill:
        return List.generate(
          filled.length,
          (i) => blankCorrect(ex, i),
        ).every((b) => b);
      case ExerciseType.order:
        return _sameList(picked, ex.items);
      case ExerciseType.match:
        return List.generate(
          ex.pairs.length,
          (i) => matchCorrect(ex, i),
        ).every((b) => b);
    }
  }
}

enum _TileState { idle, selected, good, bad, empty }

class _OptionTile extends StatelessWidget {
  final String label;
  final _TileState state;
  final VoidCallback? onTap;
  final bool compact;
  const _OptionTile({
    required this.label,
    required this.state,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color border = AppColors.line;
    Color bg = Colors.white;
    Widget? trailing;
    switch (state) {
      case _TileState.selected:
        border = AppColors.primary;
        bg = AppColors.primaryLight;
        break;
      case _TileState.good:
        border = AppColors.good;
        bg = AppColors.goodLight;
        trailing = const Icon(
          Icons.check_circle_rounded,
          color: AppColors.good,
        );
        break;
      case _TileState.bad:
        border = AppColors.bad;
        bg = AppColors.badLight;
        trailing = const Icon(Icons.cancel_rounded, color: AppColors.bad);
        break;
      case _TileState.empty:
        border = const Color(0xFFD9D2C5);
        bg = const Color(0xFFF7F2E9);
        break;
      case _TileState.idle:
        break;
    }
    return Semantics(
      button: onTap != null,
      selected: state == _TileState.selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: BoxConstraints(minHeight: compact ? 48 : 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _Tag({required this.label, this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line, width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0xFFE2DBCF), offset: Offset(0, 3)),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
    ),
  );
}
