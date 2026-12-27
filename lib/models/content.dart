/// Modèle du contenu pédagogique, lu depuis assets/content/*.json.
/// Voir docs/CONTENU.md pour le format détaillé.
class LevelInfo {
  final String id;
  final Map<String, String> name;
  final bool available;
  final List<SubjectRef> subjects;

  LevelInfo({
    required this.id,
    required this.name,
    required this.available,
    required this.subjects,
  });

  factory LevelInfo.fromJson(Map<String, dynamic> j) => LevelInfo(
    id: j['id'],
    name: Map<String, String>.from(j['name']),
    available: j['available'] ?? true,
    subjects: (j['subjects'] as List)
        .map((s) => SubjectRef.fromJson(s))
        .toList(),
  );
}

class SubjectRef {
  final String id;
  final Map<String, String> title;
  final String lang; // langue du contenu : ar, fr ou en
  final String color;
  final String icon; // texte court affiché sur la tuile (ex. « أ ب »)
  final String? file;

  SubjectRef({
    required this.id,
    required this.title,
    required this.lang,
    required this.color,
    required this.icon,
    this.file,
  });

  factory SubjectRef.fromJson(Map<String, dynamic> j) => SubjectRef(
    id: j['id'],
    title: Map<String, String>.from(j['title']),
    lang: j['lang'],
    color: j['color'],
    icon: j['icon'],
    file: j['file'],
  );

  bool get isRtl => lang == 'ar';
}

class SubjectContent {
  final List<Domain> domains;
  final List<Lesson> lessons;
  SubjectContent({required this.domains, required this.lessons});

  factory SubjectContent.fromJson(Map<String, dynamic> j) => SubjectContent(
    domains: ((j['domains'] ?? []) as List)
        .map((d) => Domain.fromJson(d))
        .toList(),
    lessons: ((j['lessons'] ?? []) as List)
        .map((l) => Lesson.fromJson(l))
        .toList(),
  );

  static SubjectContent empty() => SubjectContent(domains: [], lessons: []);
}

class Domain {
  final String id;
  final String title;
  Domain({required this.id, required this.title});
  factory Domain.fromJson(Map<String, dynamic> j) =>
      Domain(id: j['id'], title: j['title']);
}

class Lesson {
  final String id;
  final String domain;
  final String title;
  final String summary;
  final bool sample;
  final List<Exercise> exercises;
  final List<Flashcard> cards;

  Lesson({
    required this.id,
    required this.domain,
    required this.title,
    required this.summary,
    required this.sample,
    required this.exercises,
    required this.cards,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
    id: j['id'],
    domain: j['domain'],
    title: j['title'],
    summary: j['summary'] ?? '',
    sample: j['sample'] ?? false,
    exercises: ((j['exercises'] ?? []) as List)
        .map((e) => Exercise.fromJson(e))
        .toList(),
    cards: ((j['cards'] ?? []) as List)
        .map((c) => Flashcard.fromJson(c))
        .toList(),
  );
}

class Flashcard {
  final String front;
  final String back;
  Flashcard({required this.front, required this.back});
  factory Flashcard.fromJson(Map<String, dynamic> j) =>
      Flashcard(front: j['front'], back: j['back']);
}

enum ExerciseType { qcm, tf, fill, order, match }

class Exercise {
  final ExerciseType type;
  final String prompt;
  final String? text; // texte support (QCM) ou phrase à trous (« ___ »)
  final List<String> options; // qcm
  final int answer; // qcm : index de la bonne réponse
  final bool truth; // tf
  final List<String> answers; // fill : une réponse par trou
  final List<String> choices; // fill : étiquettes proposées
  final List<String> items; // order : dans le bon ordre
  final List<List<String>> pairs; // match
  final String explain;

  Exercise({
    required this.type,
    required this.prompt,
    this.text,
    this.options = const [],
    this.answer = 0,
    this.truth = true,
    this.answers = const [],
    this.choices = const [],
    this.items = const [],
    this.pairs = const [],
    this.explain = '',
  });

  factory Exercise.fromJson(Map<String, dynamic> j) {
    final type = ExerciseType.values.firstWhere((t) => t.name == j['type']);
    return Exercise(
      type: type,
      prompt: j['prompt'] ?? '',
      text: j['text'],
      options: List<String>.from(j['options'] ?? const []),
      answer: j['answer'] is int ? j['answer'] : 0,
      truth: j['answer'] is bool ? j['answer'] : true,
      answers: List<String>.from(j['answers'] ?? const []),
      choices: List<String>.from(j['choices'] ?? const []),
      items: List<String>.from(j['items'] ?? const []),
      pairs: ((j['pairs'] ?? const []) as List)
          .map((p) => List<String>.from(p))
          .toList(),
      explain: j['explain'] ?? '',
    );
  }

  /// La bonne réponse en texte, pour l'afficher après une erreur.
  String correctText(String lang) {
    switch (type) {
      case ExerciseType.qcm:
        return options[answer];
      case ExerciseType.tf:
        return truth ? trueWord(lang) : falseWord(lang);
      case ExerciseType.fill:
        return answers.join(' · ');
      case ExerciseType.order:
        return items.join('  →  ');
      case ExerciseType.match:
        return pairs.map((p) => '${p[0]} = ${p[1]}').join('\n');
    }
  }

  static String trueWord(String lang) =>
      {'ar': 'صحيح', 'fr': 'Vrai', 'en': 'True'}[lang]!;
  static String falseWord(String lang) =>
      {'ar': 'خطأ', 'fr': 'Faux', 'en': 'False'}[lang]!;
}
