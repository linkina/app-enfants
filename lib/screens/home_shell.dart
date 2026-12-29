import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../widgets/scenery.dart';
import 'challenges_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';

/// Barre du bas (Accueil, Récompenses, Défis, Profil) et visite guidée.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  int? tourStep;
  final streakKey = GlobalKey();
  final challengeKey = GlobalKey();
  final subjectsKey = GlobalKey();
  final navKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.app.tourDone) setState(() => tourStep = 0);
    });
  }

  void startTour() => setState(() {
    tab = 0;
    tourStep = 0;
  });

  void endTour() {
    setState(() => tourStep = null);
    context.app.update(() => context.app.tourDone = true);
  }

  @override
  Widget build(BuildContext context) {
    final challengesLeft = context.app.dailyChallenges
        .where((c) => c.value < c.goal)
        .length;
    final pages = [
      HomeScreen(
        streakKey: streakKey,
        challengeKey: challengeKey,
        subjectsKey: subjectsKey,
        onOpenChallenges: () => setState(() => tab = 3),
      ),
      const LibraryScreen(),
      const RewardsScreen(),
      const ChallengesScreen(),
      ProfileScreen(onReplayTour: startTour),
    ];
    return Stack(
      children: [
        Scaffold(
          extendBody: true,
          backgroundColor: Colors.transparent,
          body: SceneBackground(
            child: PageArea(
              maxWidth: 880,
              child: IndexedStack(index: tab, children: pages),
            ),
          ),
          // Barre du bas flottante : carte blanche arrondie avec contour.
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Container(
                  key: navKey,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFCF6),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x2A0B5357),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(27),
                    child: NavigationBar(
                      selectedIndex: tab,
                      height: 70,
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                      surfaceTintColor: Colors.transparent,
                      indicatorColor: const Color(0xFFCDEBE8),
                      labelTextStyle: const WidgetStatePropertyAll(
                        TextStyle(
                          fontSize: 10.5,
                          letterSpacing: -0.3,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onDestinationSelected: (i) => setState(() => tab = i),
                      destinations: [
                        NavigationDestination(
                          icon: const Icon(Icons.home_rounded),
                          label: context.tr('navHome'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.local_library_rounded),
                          label: context.tr('navLibrary'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.emoji_events_rounded),
                          label: context.tr('navRewards'),
                        ),
                        NavigationDestination(
                          icon: Badge(
                            isLabelVisible: challengesLeft > 0,
                            backgroundColor: const Color(0xFFE53935),
                            label: Text('$challengesLeft'),
                            child: const Icon(Icons.flag_rounded),
                          ),
                          label: context.tr('navChallenges'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.person_rounded),
                          label: context.tr('navProfile'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (tourStep != null)
          _TourOverlay(
            step: tourStep!,
            targets: [null, streakKey, challengeKey, subjectsKey, navKey],
            onNext: () => tourStep! >= 4
                ? endTour()
                : setState(() => tourStep = tourStep! + 1),
            onSkip: endTour,
          ),
      ],
    );
  }
}

class _TourOverlay extends StatelessWidget {
  final int step;
  final List<GlobalKey?> targets;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  const _TourOverlay({
    required this.step,
    required this.targets,
    required this.onNext,
    required this.onSkip,
  });

  Rect? _rectOf(GlobalKey? key) {
    final box = key?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final hole = _rectOf(targets[step])?.inflate(6);
    final size = MediaQuery.of(context).size;
    final bubbleOnTop = hole != null && hole.center.dy > size.height / 2;
    final text = context.tr('tour${step + 1}', {'name': context.app.name});
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _HolePainter(hole))),
          Positioned(
            left: 16,
            right: 16,
            top: hole == null
                ? size.height * 0.3
                : (bubbleOnTop ? null : hole.bottom + 14),
            bottom: bubbleOnTop ? size.height - hole.top + 14 : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Mascot(size: 64, lantern: false),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          text,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 5; i++)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == step ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == step ? Colors.white : Colors.white54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton.gold(
                  label: step == 4 ? context.tr('letsGo') : context.tr('next'),
                  onPressed: onNext,
                ),
                if (step < 4) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onSkip,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 2),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded),
                    label: Text(
                      context.tr('skipTour'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  final Rect? hole;
  _HolePainter(this.hole);
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Path()..addRect(Offset.zero & size);
    if (hole != null) {
      bg.addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(22)));
      bg.fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(bg, Paint()..color = const Color(0xCC0B3B3E));
    if (hole != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(hole!, const Radius.circular(22)),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HolePainter old) => old.hole != hole;
}
