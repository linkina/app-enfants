import 'package:material_ui/material_ui.dart';

import '../i18n.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';

/// Premier lancement : langue, histoire de Layth, prénom, garçon/fille,
/// niveau, avatar, puis compte adulte.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});
  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int step = 0; // 0 langue, 1-3 histoire, 4 prénom, 5 genre, 6 niveau, 7 avatar, 8 compte
  final nameCtrl = TextEditingController();
  String? gender;
  String level = 'cm2';
  int avatar = 0;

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
      app.gender = gender ?? 'boy';
      app.level = level;
      app.avatar = avatar;
      app.onboarded = true;
      app.tourDone = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.app.uiLang;
    return Scaffold(
      body: SafeArea(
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
                padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: back,
                      icon: Icon(
                        lang == 'ar'
                            ? Icons.arrow_forward_rounded
                            : Icons.arrow_back_rounded,
                      ),
                    ),
                    Expanded(child: ProgressBar(value: (step - 3) / 5)),
                  ],
                ),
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
        return _gender(context, lang);
      case 6:
        return _level(context, lang);
      case 7:
        return _avatar(context);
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
      MascotBubble(text: context.tr('pickLanguage'), speakLang: lang),
      const SizedBox(height: 32),
      for (final l in Tr.langs)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _ChoiceTile(
            selected: lang == l,
            onTap: () => context.app.update(() => context.app.uiLang = l),
            child: Text(
              labels[l]!,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      const Spacer(),
      PrimaryButton(label: context.tr('continue'), onPressed: next),
    ]);
  }

  Widget _story(BuildContext context, int i) {
    final title = context.tr('story${i}Title');
    final body = context.tr('story$i');
    return _pad([
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          onPressed: () => setState(() => step = 4),
          child: Text(context.tr('skip')),
        ),
      ),
      Expanded(
        child: Center(
          child: i == 2
              ? const SizedBox(width: 150, child: LanternIcon(size: 120))
              : Mascot(size: 220, happy: i == 3),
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
      ),
    ]);
  }

  Widget _name(BuildContext context, String lang) => _pad([
    const SizedBox(height: 16),
    MascotBubble(text: context.tr('askName'), speakLang: lang),
    const SizedBox(height: 28),
    TextField(
      controller: nameCtrl,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: context.tr('nameHint'),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => nameCtrl.text.trim().isNotEmpty ? next() : null,
    ),
    const Spacer(),
    PrimaryButton(
      label: context.tr('continue'),
      onPressed: nameCtrl.text.trim().isEmpty ? null : next,
    ),
  ]);

  Widget _gender(BuildContext context, String lang) {
    final name = nameCtrl.text.trim();
    return _pad([
      const SizedBox(height: 16),
      MascotBubble(
        text: context.tr('askGender', {'name': name}),
        speakLang: lang,
      ),
      const SizedBox(height: 32),
      Row(
        children: [
          for (final g in const ['boy', 'girl']) ...[
            Expanded(
              child: _ChoiceTile(
                selected: gender == g,
                onTap: () => setState(() {
                  gender = g;
                  avatar = g == 'boy' ? 0 : 2;
                }),
                child: Column(
                  children: [
                    Avatar(index: g == 'boy' ? 0 : 2, size: 90),
                    const SizedBox(height: 8),
                    Text(
                      context.tr(g),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (g == 'boy') const SizedBox(width: 14),
          ],
        ],
      ),
      const Spacer(),
      PrimaryButton(
        label: context.tr('continue'),
        onPressed: gender == null ? null : next,
      ),
    ]);
  }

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
      PrimaryButton(label: context.tr('continue'), onPressed: next),
    ]);
  }

  Widget _avatar(BuildContext context) => _pad([
    const SizedBox(height: 12),
    Text(
      context.tr('askAvatar'),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
    ),
    const SizedBox(height: 16),
    Center(child: Avatar(index: avatar, size: 150)),
    const SizedBox(height: 20),
    Expanded(
      child: GridView.count(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          for (var i = 0; i < avatars.length; i++)
            Semantics(
              button: true,
              selected: i == avatar,
              child: GestureDetector(
                onTap: () => setState(() => avatar = i),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == avatar
                          ? AppColors.primary
                          : Colors.transparent,
                      width: 4,
                    ),
                  ),
                  child: Avatar(index: i, size: 70),
                ),
              ),
            ),
        ],
      ),
    ),
    PrimaryButton(label: context.tr('letsGo'), onPressed: next),
  ]);

  Widget _account(BuildContext context) {
    void soon() =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.tr('accountSoon'))));
    return _pad([
      const SizedBox(height: 12),
      const Center(child: Mascot(size: 150, happy: true)),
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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: cardDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          border: selected ? AppColors.primary : AppColors.line,
        ),
        child: Center(child: child),
      ),
    ),
  );
}
