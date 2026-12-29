import 'package:material_ui/material_ui.dart';

import '../i18n.dart';
import '../theme.dart';
import '../widgets/scenery.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';

/// Premier lancement : langue, histoire de Layth, prénom, niveau, puis
/// compte adulte.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});
  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int step = 0; // 0 langue, 1-3 histoire, 4 prénom, 5 niveau, 6 compte
  final nameCtrl = TextEditingController();
  String level = 'cm2';

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  void next() => setState(() => step++);
  void back() => setState(() => step = step > 0 ? step - 1 : 0);

  void finish() {
    final app = context.app;
    app.update(() {
      app.name = nameCtrl.text.trim().isEmpty ? '…' : nameCtrl.text.trim();
      app.level = level;
      app.onboarded = true;
      app.tourDone = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.app.uiLang;
    final story = step >= 1 && step <= 3;
    return Scaffold(
      body: SceneBackground(
        scene: story
            ? Scene.dayMosque
            : step == 6
            ? Scene.sand
            : Scene.day,
        child: PageArea(
          maxWidth: 560,
          child: Column(
            children: [
              if (context.app.canCancelNewProfile && step < 4)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    tooltip: context.tr('cancel'),
                    onPressed: () => context.app.cancelNewProfile(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              if (step >= 4)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: StepHeader(progress: (step - 3) / 3, onBack: back),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey(step),
                    child: _buildStep(context, lang),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, String lang) {
    switch (step) {
      case 0:
        return _language(context, lang);
      case 1:
      case 2:
      case 3:
        return _story(context, step);
      case 4:
        return _name(context, lang);
      case 5:
        return _level(context, lang);
      default:
        return _account(context);
    }
  }

  Widget _pad(List<Widget> children) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _language(BuildContext context, String lang) {
    final labels = {'ar': 'العربية', 'fr': 'Français', 'en': 'English'};
    return _pad([
      const SizedBox(height: 24),
      MascotBubble(
        text: context.tr('pickLanguage'),
        speakLang: lang,
        mascotSize: 130,
        pose: MascotPose.book,
      ),
      const SizedBox(height: 28),
      for (final l in Tr.langs)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _ChoiceTile(
            selected: lang == l,
            onTap: () => context.app.update(() => context.app.uiLang = l),
            child: Row(
              children: [
                LangBadge(lang: l),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    labels[l]!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: lang == l
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 30,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      const Spacer(),
      PrimaryButton(
        label: context.tr('continue'),
        onPressed: next,
        arrow: true,
      ),
    ]);
  }

  Widget _story(BuildContext context, int i) {
    final title = context.tr('story${i}Title');
    final body = context.tr('story$i');
    return _pad([
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: OutlinedButton(
            onPressed: () => setState(() => step = 4),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              foregroundColor: AppColors.primaryDark,
              side: const BorderSide(color: AppColors.primary, width: 2),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            ),
            child: Text(
              context.tr('skip'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
      Expanded(
        child: Center(
          child: i == 2
              ? const LanternArt(height: 230, leaves: true, animate: true)
              : Floating(
                  child: Mascot(
                    size: 260,
                    pose: i == 3 ? MascotPose.cheer : MascotPose.lantern,
                  ),
                ),
        ),
      ),
      Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryDark,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        body,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 19,
          color: AppColors.muted,
          height: 1.4,
        ),
      ),
      const SizedBox(height: 18),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var d = 1; d <= 3; d++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: d == i ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: d == i ? AppColors.primary : AppColors.line,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      ),
      const SizedBox(height: 18),
      PrimaryButton(
        label: i == 3 ? context.tr('startAdventure') : context.tr('next'),
        onPressed: next,
        arrow: true,
      ),
    ]);
  }

  Widget _name(BuildContext context, String lang) => _pad([
    const SizedBox(height: 16),
    MascotBubble(text: context.tr('askName'), speakLang: lang),
    const SizedBox(height: 28),
    Padding(
      padding: const EdgeInsetsDirectional.only(start: 18, bottom: 6),
      child: Text(
        context.tr('nameHint'),
        style: const TextStyle(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    TextField(
      controller: nameCtrl,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.95),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(40),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(40),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.5),
        ),
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => nameCtrl.text.trim().isNotEmpty ? next() : null,
    ),
    const Spacer(),
    Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Image.asset('assets/images/livres.webp', height: 120),
    ),
    const SizedBox(height: 16),
    PrimaryButton(
      label: context.tr('continue'),
      onPressed: nameCtrl.text.trim().isEmpty ? null : next,
      arrow: true,
    ),
  ]);

  Widget _level(BuildContext context, String lang) {
    final levels = context.repo.levels;
    return _pad([
      const SizedBox(height: 16),
      MascotBubble(
        text: context.tr('askLevel', {'name': nameCtrl.text.trim()}),
        speakLang: lang,
      ),
      const SizedBox(height: 24),
      Expanded(
        child: ListView(
          children: [
            for (final l in levels)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ChoiceTile(
                  selected: level == l.id,
                  onTap: l.available
                      ? () => setState(() => level = l.id)
                      : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.name[lang] ?? l.name['fr']!,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: l.available
                                ? AppColors.ink
                                : AppColors.muted,
                          ),
                        ),
                      ),
                      if (!l.available)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.saffronLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            context.tr('soon'),
                            style: const TextStyle(
                              color: AppColors.saffronDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      PrimaryButton(
        label: context.tr('continue'),
        onPressed: next,
        arrow: true,
      ),
    ]);
  }

  Widget _account(BuildContext context) {
    void soon() =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.tr('accountSoon'))));
    return _pad([
      const SizedBox(height: 12),
      const Center(child: Mascot(size: 170, pose: MascotPose.cheerBooks)),
      const SizedBox(height: 12),
      Text(
        context.tr('parentTitle'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryDark,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        context.tr('parentWhy'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16, color: AppColors.muted),
      ),
      const Spacer(),
      SecondaryButton(label: context.tr('withGoogle'), onPressed: soon),
      const SizedBox(height: 12),
      PrimaryButton(label: context.tr('withEmail'), onPressed: soon),
      const SizedBox(height: 8),
      TextButton(
        onPressed: finish,
        child: Text(context.tr('later'), style: const TextStyle(fontSize: 16)),
      ),
    ]);
  }
}

class _ChoiceTile extends StatelessWidget {
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  const _ChoiceTile({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        decoration: selected
            ? softCard(
                radius: 30,
                border: AppColors.primary,
              ).copyWith(color: const Color(0xFFEFF8F6))
            : softCard(radius: 30),
        child: Center(child: child),
      ),
    ),
  );
}
