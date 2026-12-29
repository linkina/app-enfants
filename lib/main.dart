import 'package:material_ui/material_ui.dart';

import 'data/content_repository.dart';
import 'models/app_state.dart';
import 'screens/home_shell.dart';
import 'widgets/splash.dart';
import 'screens/onboarding.dart';
import 'services/notifications.dart';
import 'services/reminders.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  final repo = ContentRepository();
  await Future.wait([
    state.load(),
    repo.load(),
    Notifications.init(),
    Reminders.init(),
  ]);
  AppState.lessonSubject = repo.lessonSubject;
  runApp(FanousApp(state: state, repo: repo));
}

class FanousApp extends StatelessWidget {
  final AppState state;
  final ContentRepository repo;
  const FanousApp({super.key, required this.state, required this.repo});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      repo: repo,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Fanoosi',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          builder: (context, child) => Directionality(
            textDirection: state.isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: SplashGate(child: child!),
          ),
          home: state.onboarded
              ? HomeShell(key: ValueKey('home-${state.activeId}'))
              : OnboardingFlow(key: ValueKey('new-${state.activeId}')),
        ),
      ),
    );
  }
}
