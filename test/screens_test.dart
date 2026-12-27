import 'dart:io';

import 'package:fanous/data/content_repository.dart';
import 'package:fanous/main.dart';
import 'package:fanous/models/app_state.dart';
import 'package:fanous/models/content.dart';
import 'package:fanous/screens/exercise_screen.dart';
import 'package:fanous/screens/library_screen.dart';
import 'package:fanous/screens/parents_screen.dart';
import 'package:fanous/screens/review_screen.dart';
import 'package:fanous/screens/subject_screen.dart';
import 'package:fanous/theme.dart';
import 'package:fanous/widgets/common.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Vérifie que tout le contenu se charge et que les écrans principaux
/// s'affichent sans erreur. Avec --update-goldens, enregistre des captures
/// dans test/goldens/ (utile pour relire la mise en page).
Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.view(File(f).readAsBytesSync().buffer)),
      );
    }
    await loader.load();
  }

  await load('Baloo', [
    'assets/fonts/BalooBhaijaan2-Regular.ttf',
    'assets/fonts/BalooBhaijaan2-SemiBold.ttf',
    'assets/fonts/BalooBhaijaan2-Bold.ttf',
    'assets/fonts/BalooBhaijaan2-ExtraBold.ttf',
  ]);
  final icons =
      '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(icons).existsSync()) await load('MaterialIcons', [icons]);
}

void main() {
  late ContentRepository repo;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
    repo = ContentRepository();
    await repo.load();
  });

  test('tout le contenu se charge', () async {
    var lessons = 0;
    for (final level in repo.levels) {
      for (final s in level.subjects) {
        final c = await repo.subject(s);
        for (final l in c.lessons) {
          expect(c.domains.any((d) => d.id == l.domain), isTrue, reason: l.id);
          expect(l.exercises, isNotEmpty, reason: l.id);
          for (final e in l.exercises) {
            if (e.type == ExerciseType.qcm) {
              expect(e.answer, lessThan(e.options.length));
            }
            if (e.type == ExerciseType.fill) {
              expect(
                '___'.allMatches(e.text!).length,
                e.answers.length,
                reason: e.text,
              );
            }
          }
          lessons++;
        }
      }
    }
    expect(lessons, greaterThan(30));
  });

  Future<AppState> makeState({
    bool onboarded = true,
    String lang = 'ar',
  }) async {
    SharedPreferences.setMockInitialValues({});
    final s = AppState();
    await s.load();
    s.onboarded = onboarded;
    s.tourDone = true;
    s.uiLang = lang;
    s.name = 'Adam';
    s.level = 'cm2';
    s.xp = 240;
    s.coins = 35;
    return s;
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // Captures seulement à la demande : CAPTURES=1 flutter test --update-goldens
    if (Platform.environment['CAPTURES'] == '1') {
      await expectLater(
        find.byType(MaterialApp).first,
        matchesGoldenFile('goldens/$name.png'),
      );
    }
  }

  Widget wrap(AppState s, Widget child) => AppScope(
    state: s,
    repo: repo,
    child: MaterialApp(
      theme: buildTheme(),
      debugShowCheckedModeBanner: false,
      builder: (c, w) => Directionality(
        textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: w!,
      ),
      home: child,
    ),
  );

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('accueil (premier lancement)', (tester) async {
    phone(tester);
    final s = await makeState(onboarded: false);
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await shot(tester, '01_langue');
  });

  testWidgets('page d\'accueil', (tester) async {
    phone(tester);
    final s = await makeState();
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await shot(tester, '02_accueil');
  });

  testWidgets('page d\'accueil en français', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await shot(tester, '03_accueil_fr');
  });

  for (final id in ['cm2-francais', 'cm2-arabe']) {
    testWidgets('matière $id', (tester) async {
      phone(tester);
      final s = await makeState();
      final ref = repo.level('cm2').subjects.firstWhere((x) => x.id == id);
      await tester.pumpWidget(wrap(s, SubjectScreen(subject: ref)));
      await shot(tester, '04_matiere_$id');
    });
  }

  // Un exemple de chaque type d'exercice.
  final samples = {
    'qcm': ('cm2-francais', 'fr-sujet', 0),
    'tf': ('cm2-islam', 'is-ghish', 2),
    'fill': ('cm2-arabe', 'ar-inna', 4),
    'order': ('cm2-sciences', 'sc-eau', 0),
    'match': ('cm2-arabe', 'ar-anwa', 0),
  };
  samples.forEach((type, spec) {
    testWidgets('exercice $type', (tester) async {
      phone(tester);
      final s = await makeState();
      final ref = repo.level('cm2').subjects.firstWhere((x) => x.id == spec.$1);
      final content = await repo.subject(ref);
      final lesson = content.lessons.firstWhere((l) => l.id == spec.$2);
      final single = Lesson(
        id: lesson.id,
        domain: lesson.domain,
        title: lesson.title,
        summary: lesson.summary,
        sample: false,
        exercises: [lesson.exercises[spec.$3]],
        cards: lesson.cards,
      );
      await tester.pumpWidget(
        wrap(s, ExerciseScreen(subject: ref, lesson: single)),
      );
      await shot(tester, '05_exercice_$type');
    });
  });

  testWidgets('révision', (tester) async {
    phone(tester);
    final s = await makeState();
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-francais');
    final content = await repo.subject(ref);
    await tester.pumpWidget(
      wrap(s, ReviewScreen(subject: ref, lesson: content.lessons[2])),
    );
    await shot(tester, '06_revision');
  });

  testWidgets('espace parents', (tester) async {
    phone(tester);
    final s = await makeState();
    await tester.pumpWidget(wrap(s, const ParentsScreen()));
    await shot(tester, '07_parents_porte');
  });

  testWidgets('bibliothèque', (tester) async {
    phone(tester);
    final s = await makeState();
    await tester.pumpWidget(wrap(s, const Scaffold(body: LibraryScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الفرنسية'));
    await shot(tester, '08_bibliotheque');
    final ref = repo.level('cm2').subjects.firstWhere((x) => x.id == 'cm2-arabe');
    await tester.pumpWidget(wrap(s, LessonSheetsScreen(subject: ref)));
    await shot(tester, '09_fiches');
  });
}
