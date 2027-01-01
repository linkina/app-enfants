import 'dart:io';

import 'package:fanous/data/content_repository.dart';
import 'package:fanous/main.dart';
import 'package:fanous/models/app_state.dart';
import 'package:fanous/models/content.dart';
import 'package:fanous/models/dictation.dart';
import 'package:fanous/screens/dictation_screens.dart';
import 'package:fanous/screens/exercise_screen.dart';
import 'package:fanous/screens/library_screen.dart';
import 'package:fanous/widgets/sheet_view.dart';
import 'package:fanous/screens/parents_screen.dart';
import 'package:fanous/screens/review_screen.dart';
import 'package:fanous/screens/session_end_screen.dart';
import 'package:fanous/screens/subject_screen.dart';
import 'package:fanous/theme.dart';
import 'package:fanous/widgets/common.dart';
import 'package:fanous/widgets/mascot.dart';
import 'package:fanous/widgets/profile_switcher.dart';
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
  await load('Fredoka', [
    'assets/fonts/Fredoka-SemiBold.ttf',
    'assets/fonts/Fredoka-Bold.ttf',
  ]);
  final icons =
      '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(icons).existsSync()) await load('MaterialIcons', [icons]);
}

void main() {
  late ContentRepository repo;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Motion.enabled = false;
    await _loadFonts();
    repo = ContentRepository();
    await repo.load();
    AppState.lessonSubject = repo.lessonSubject;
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
    // Les images se décodent à part : on attend qu'elles soient prêtes.
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pumpAndSettle();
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

  void tablet(WidgetTester tester) {
    // Tablette 11 pouces à l'horizontale.
    tester.view.physicalSize = const Size(2388, 1668);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  testWidgets('tablette : accueil', (tester) async {
    tablet(tester);
    final s = await makeState(lang: 'fr');
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await shot(tester, '20_tablette_accueil');
  });

  testWidgets('tablette : matière', (tester) async {
    tablet(tester);
    final s = await makeState(lang: 'fr');
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-francais');
    await tester.pumpWidget(wrap(s, SubjectScreen(subject: ref)));
    await shot(tester, '21_tablette_matiere');
  });

  for (final sh in [
    ('cm2-social', 'sheets/cm2-social.txt'),
    ('cm2-arabe', 'sheets/cm2-arabe.txt'),
    ('cm2-francais', 'sheets/cm2-francais.txt'),
    ('2ac-sciences', 'sheets/2ac-sciences.txt'),
  ]) {
    testWidgets('résumé de cours ${sh.$1}', (tester) async {
      phone(tester);
      final s = await makeState(lang: 'fr');
      final ref = repo.levels
          .expand((l) => l.subjects)
          .firstWhere((x) => x.id == sh.$1);
      await tester.pumpWidget(
        wrap(
          s,
          SheetScreen(
            subject: ref,
            sheet: LibrarySheet(sh.$1, 'Résumé', sh.$2),
          ),
        ),
      );
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 200)),
      );
      await shot(tester, '22_resume_${sh.$1}');
      expect(find.byType(SheetView), findsOneWidget);
    });
  }

  testWidgets('compréhension : relire le texte', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-francais');
    final content = await repo.subject(ref);
    final lesson = content.lessons.firstWhere(
      (l) => l.domain == 'comprehension',
    );
    await tester.pumpWidget(
      wrap(s, ExerciseScreen(subject: ref, lesson: lesson)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_book_rounded));
    await shot(tester, '23_relire_texte');
    expect(find.textContaining('cigogne', findRichText: true), findsWidgets);
  });

  test('dictée : découpage et correction', () {
    final g = splitGroups(
      'Samedi matin, nous sommes allés au marché avec maman.',
      'fr',
    );
    expect(g.first, 'Samedi matin,');
    expect(g.every((x) => x.split(' ').length <= 4), isTrue);
    final m = compareDictation(
      'Elle est allée au parc.',
      'Elle est allé parc',
      'fr',
    );
    expect(m.where((x) => x.mark == WordMark.wrong).length, 1);
    expect(m.where((x) => x.mark == WordMark.missing).length, 1);
    // En arabe, l'enfant écrit sans les voyelles courtes.
    final a = compareDictation('ذَهَبَ التِّلْمِيذُ.', 'ذهب التلميذ', 'ar');
    expect(a.every((x) => x.mark == WordMark.ok), isTrue);
    expect(splitSentences('Un. Deux ! Trois ?').length, 3);
  });

  testWidgets('dictées : liste et préparation', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-francais');
    await tester.pumpWidget(
      wrap(s, DictationListScreen(subject: ref, lang: 'fr')),
    );
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await shot(tester, '24_dictees');
    expect(find.text('Le marché du samedi'), findsOneWidget);
    final all = await DictationStore.all('fr');
    await tester.pumpWidget(
      wrap(s, DictationIntroScreen(subject: ref, dictation: all.first)),
    );
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await shot(tester, '25_dictee_debut');
  });

  testWidgets('dictée : correction en couleur', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-francais');
    final d = (await DictationStore.all('fr')).first;
    final typed = d.text
        .replaceFirst('sommes allés', 'sommes allé')
        .replaceFirst('a acheté', 'a acheter');
    await tester.pumpWidget(
      wrap(s, DictationResultScreen(subject: ref, dictation: d, typed: typed)),
    );
    await shot(tester, '26_dictee_correction');
    expect(find.text('2 mot(s) à revoir'), findsOneWidget);
  });

  testWidgets('dictée : correction de la photo', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-francais');
    final d = (await DictationStore.all('fr')).first;
    // Ce que la lecture du téléphone pourrait donner d'une écriture d'enfant.
    final read = d.text
        .replaceFirst('marché', 'marche')
        .replaceFirst('tomates', 'tamates');
    await tester.pumpWidget(
      wrap(s, PhotoCheckScreen(subject: ref, dictation: d, read: read)),
    );
    await shot(tester, '28_dictee_photo');
    expect(find.text('2 mot(s) à vérifier'), findsOneWidget);
    await tester.tap(find.text('Juste').first);
    await tester.tap(find.text('Faute').last);
    await tester.pump();
    expect(find.text('1 faute(s) dans la dictée'), findsOneWidget);
  });

  testWidgets('dictées en arabe', (tester) async {
    phone(tester);
    final s = await makeState();
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-arabe');
    await tester.pumpWidget(
      wrap(s, DictationListScreen(subject: ref, lang: 'ar')),
    );
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await shot(tester, '27_dictees_ar');
  });

  testWidgets('page d\'accueil en français', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await shot(tester, '03_accueil_fr');
  });

  for (final id in ['cm2-francais', 'cm2-arabe', 'cm2-maths', 'cm2-sciences']) {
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
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-arabe');
    await tester.pumpWidget(wrap(s, LessonSheetsScreen(subject: ref)));
    await shot(tester, '09_fiches');
  });

  test('profils : chaque enfant garde son niveau et sa progression', () async {
    final s = await makeState();
    await s.save();
    expect(s.profiles.length, 1);
    s.recordSession(
      subjectId: 'cm2-francais',
      lessonId: 'x1',
      correct: 9,
      total: 10,
      seconds: 60,
    );
    final xpFirst = s.xp;

    await s.startNewProfile();
    expect(s.onboarded, isFalse);
    expect(s.canCancelNewProfile, isTrue);
    expect(s.profiles.length, 1); // pas encore inscrit
    s.update(() {
      s.name = 'Lina';
      s.level = 'cp';
      s.onboarded = true;
    });
    await Future<void>.delayed(Duration.zero);
    expect(s.profiles.length, 2);
    expect(s.xp, 0);
    expect(s.level, 'cp');

    await s.switchTo(s.profiles.first.id);
    expect(s.name, 'Adam');
    expect(s.level, 'cm2');
    expect(s.xp, xpFirst);

    // Ajout abandonné : on revient à l'enfant d'avant.
    await s.startNewProfile();
    await s.cancelNewProfile();
    expect(s.name, 'Adam');
    expect(s.profiles.length, 2);

    // Tout est relu correctement au redémarrage.
    final again = AppState();
    await again.load();
    expect(again.profiles.map((p) => p.name), ['Adam', 'Lina']);
    expect(again.name, 'Adam');

    await again.switchTo(again.profiles[1].id);
    await again.deleteActiveProfile();
    expect(again.profiles.length, 1);
    expect(again.name, 'Adam');
  });

  test('profils : reprise des données de l\'ancienne version', () async {
    SharedPreferences.setMockInitialValues({
      'fanous_state_v1': '{"onboarded":true,"name":"Sami","level":"cm2","xp":120,"uiLang":"fr"}',
    });
    final s = AppState();
    await s.load();
    expect(s.name, 'Sami');
    expect(s.xp, 120);
    expect(s.profiles.single.name, 'Sami');
  });

  testWidgets('changer d\'enfant', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    await s.save();
    await s.startNewProfile();
    s.update(() {
      s.name = 'Lina';
      s.level = 'cp';
      s.avatar = 3;
      s.onboarded = true;
      s.tourDone = true;
    });
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await tester.pumpAndSettle();
    showProfileSwitcher(tester.element(find.byType(Scaffold).first));
    await shot(tester, '10_changer_enfant');
    expect(find.text('Adam'), findsOneWidget);
    await tester.tap(find.text('Adam'));
    await tester.pumpAndSettle();
    expect(s.name, 'Adam');
    expect(find.textContaining('Adam'), findsWidgets);
  });

  testWidgets('accueil : histoire et prénom', (tester) async {
    phone(tester);
    final s = await makeState(onboarded: false);
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));
    await shot(tester, '11_histoire');
    await tester.tap(
      find.text('تخطَّ').hitTestable().first,
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sarah');
    await shot(tester, '12_prenom');
  });

  testWidgets('lanterne allumée', (tester) async {
    phone(tester);
    final s = await makeState();
    s.lastActive = AppState.today;
    s.streak = 1;
    s.activitiesByDay[AppState.today] = 1;
    await tester.pumpWidget(wrap(s, StreakScreen(onContinue: () {})));
    await shot(tester, '13_lanterne');
  });

  testWidgets('fin de révision et pause', (tester) async {
    phone(tester);
    final s = await makeState();
    final ref = repo
        .level('cm2')
        .subjects
        .firstWhere((x) => x.id == 'cm2-arabe');
    final content = await repo.subject(ref);
    final lesson = content.lessons.firstWhere((l) => l.cards.isNotEmpty);
    await tester.pumpWidget(
      wrap(s, ReviewScreen(subject: ref, lesson: lesson)),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < lesson.cards.length; i++) {
      await tester.tap(find.text('التالي').last);
      await tester.pumpAndSettle();
    }
    if (find.byType(StreakScreen).evaluate().isNotEmpty) {
      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();
    }
    await shot(tester, '14_fin_revision');
    await tester.pumpWidget(
      wrap(s, ExerciseScreen(subject: ref, lesson: content.lessons[0])),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await shot(tester, '15_pause');
  });

  testWidgets('visite guidée', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    s.tourDone = false;
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivant'));
    await shot(tester, '16_visite');
    expect(find.text('Passer la visite'), findsOneWidget);
  });

  testWidgets('onglets sur le fond de jour', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await tester.pumpAndSettle();
    for (final (label, name) in [
      ('Bibliothèque', '17_onglet_bibliotheque'),
      ('Récompenses', '18_onglet_recompenses'),
      ('Défis', '19_onglet_defis'),
      ('Profil', '20_onglet_profil'),
    ]) {
      await tester.tap(find.text(label).last);
      await shot(tester, name);
    }
  });

  testWidgets('lanterne allumée sur l\'accueil', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    s.lastActive = AppState.today;
    s.streak = 2;
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await shot(tester, '21_accueil_allume');
  });

  test('notes : leçon, matière et niveau global', () async {
    final s = await makeState();
    final fr = repo.lessonSubject.entries
        .where((e) => e.value == 'cm2-francais')
        .map((e) => e.key)
        .toList();
    final ar = repo.lessonSubject.entries
        .where((e) => e.value == 'cm2-arabe')
        .map((e) => e.key)
        .toList();
    expect(s.overallGrade, isNull);
    // 4 séries sur la même leçon : seules les 3 dernières comptent.
    for (final c in [2, 10, 10, 10]) {
      s.recordSession(
        subjectId: 'cm2-francais',
        lessonId: fr[0],
        correct: c,
        total: 10,
        seconds: 30,
      );
    }
    expect(s.lessons[fr[0]]!.grade, closeTo(20, 0.01));
    s.recordSession(
      subjectId: 'cm2-francais',
      lessonId: fr[1],
      correct: 6,
      total: 10,
      seconds: 30,
    );
    expect(s.subjectGrade('cm2-francais'), closeTo(16, 0.01));
    s.recordSession(
      subjectId: 'cm2-arabe',
      lessonId: ar[0],
      correct: 5,
      total: 10,
      seconds: 30,
    );
    expect(s.overallGrade, closeTo(13, 0.01));
    expect(s.badges, contains('grade16'));
  });

  testWidgets('accueil avec des notes', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    for (final (sub, c) in [
      ('cm2-francais', 9),
      ('cm2-arabe', 7),
      ('cm2-anglais', 10),
    ]) {
      final id = repo.lessonSubject.entries
          .firstWhere((e) => e.value == sub)
          .key;
      s.recordSession(
        subjectId: sub,
        lessonId: id,
        correct: c,
        total: 10,
        seconds: 40,
      );
    }
    await tester.pumpWidget(FanousApp(state: s, repo: repo));
    await shot(tester, '22_accueil_notes');
    await tester.tap(find.text('Profil').last);
    await shot(tester, '23_profil_notes');
  });

  testWidgets('espace parents avec des notes', (tester) async {
    phone(tester);
    final s = await makeState(lang: 'fr');
    for (final (sub, c) in [('cm2-francais', 9), ('cm2-arabe', 7)]) {
      final id = repo.lessonSubject.entries
          .firstWhere((e) => e.value == sub)
          .key;
      s.recordSession(
        subjectId: sub,
        lessonId: id,
        correct: c,
        total: 10,
        seconds: 40,
      );
    }
    s.gradeHistory['2026-12-01'] = {'cm2-francais': 15, '_all': 13};
    await tester.pumpWidget(wrap(s, const ParentsScreen(unlocked: true)));
    await shot(tester, '24_parents_notes');
  });
}
