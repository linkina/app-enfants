import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../widgets/scenery.dart';
import 'session_end_screen.dart';

/// Révision par cartes à retourner.
class ReviewScreen extends StatefulWidget {
  final SubjectRef subject;
  final Lesson lesson;
  const ReviewScreen({super.key, required this.subject, required this.lesson});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int index = 0;
  bool flipped = false;
  bool finished = false;
  bool showStreak = false;
  final watch = Stopwatch()..start();

  @override
  void dispose() {
    Speaker.stop();
    super.dispose();
  }

  void next() {
    Speaker.stop();
    if (index + 1 >= widget.lesson.cards.length) {
      final r = context.app.recordReview(
        subjectId: widget.subject.id,
        seconds: watch.elapsed.inSeconds,
      );
      setState(() {
        finished = true;
        showStreak = r.streakUp;
      });
      return;
    }
    setState(() {
      index++;
      flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (finished && showStreak) {
      return StreakScreen(onContinue: () => setState(() => showStreak = false));
    }
    if (finished) return _done(context);
    final cards = widget.lesson.cards;
    final card = cards[index];
    final dir = widget.subject.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final text = flipped ? card.back : card.front;
    return Scaffold(
      body: ImageBackground(
        asset: subjectBackground(widget.subject),
        veil: 0.6,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: context.tr('quit'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 30),
                    ),
                    Expanded(
                      child: ProgressBar(
                        value: (index + 1) / cards.length,
                        height: 14,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${index + 1}/${cards.length}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => flipped = !flipped),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (child, anim) => AnimatedBuilder(
                          animation: anim,
                          child: child,
                          builder: (context, child) => Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..rotateY((1 - anim.value) * pi / 2),
                            child: child,
                          ),
                        ),
                        child: Container(
                          key: ValueKey('$index-$flipped'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: flipped
                                ? AppColors.saffronLight
                                : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: flipped
                                  ? AppColors.saffron
                                  : AppColors.primary,
                              width: 3,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                text,
                                textAlign: TextAlign.center,
                                textDirection: dir,
                                style: TextStyle(
                                  fontSize: flipped ? 20 : 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 14),
                              IconButton(
                                tooltip: 'Écouter',
                                onPressed: () =>
                                    Speaker.say(text, widget.subject.lang),
                                icon: const Icon(
                                  Icons.volume_up_rounded,
                                  color: AppColors.primary,
                                  size: 30,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PrimaryButton(
                        label: context.tr('flip'),
                        onPressed: () => setState(() => flipped = !flipped),
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: context.tr('next'),
                        onPressed: next,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _done(BuildContext context) => Scaffold(
    body: SceneBackground(
      scene: Scene.sand,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Center(
                child: Mascot(size: 250, pose: MascotPose.cheerBooks),
              ),
              const SizedBox(height: 8),
              BravoTitle(context.tr('bravo')),
              Text(
                context.tr('reviewFinished'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                context.tr('reviewDoneText'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StatChip(icon: xpIcon(20), value: '+5'),
                  const SizedBox(width: 10),
                  StatChip(
                    icon: const Icon(Icons.timer_rounded, size: 18),
                    value: formatDuration(watch.elapsed.inSeconds),
                  ),
                ],
              ),
              const Spacer(),
              PrimaryButton(
                label: context.tr('backHome'),
                onPressed: () => Navigator.of(context).pop(),
                arrow: true,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
