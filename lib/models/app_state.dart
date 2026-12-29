import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'badges.dart';

class LessonProgress {
  int plays;
  int stars; // meilleur nombre d'étoiles (0 à 3)
  double best; // meilleur score (0 à 1)
  double total; // somme des scores, pour la moyenne
  List<double> recent; // scores des 3 dernières séries (0 à 1)
  LessonProgress({
    this.plays = 0,
    this.stars = 0,
    this.best = 0,
    this.total = 0,
    List<double>? recent,
  }) : recent = recent ?? [];

  /// Note de la leçon sur 20 : moyenne des 3 dernières séries.
  double? get grade {
    if (plays == 0) return null;
    final r = recent.isNotEmpty ? recent : [total / plays];
    return r.reduce((a, b) => a + b) / r.length * 20;
  }

  Map<String, dynamic> toJson() => {
    'p': plays,
    's': stars,
    'b': best,
    't': total,
    'r': recent,
  };
  factory LessonProgress.fromJson(Map<String, dynamic> j) => LessonProgress(
    plays: j['p'] ?? 0,
    stars: j['s'] ?? 0,
    best: (j['b'] ?? 0).toDouble(),
    total: (j['t'] ?? 0).toDouble(),
    recent: ((j['r'] ?? []) as List).map((e) => (e as num).toDouble()).toList(),
  );
}

class SessionResult {
  final int correct;
  final int total;
  final int xp;
  final int coins;
  final int stars;
  final int seconds;
  final bool streakIncreased;
  final List<BadgeDef> newBadges;
  SessionResult({
    required this.correct,
    required this.total,
    required this.xp,
    required this.coins,
    required this.stars,
    required this.seconds,
    required this.streakIncreased,
    required this.newBadges,
  });
}

/// Résumé d'un profil d'enfant, pour la liste des profils.
class ProfileSummary {
  final String id;
  final String name;
  final int avatar;
  final String level;
  const ProfileSummary({
    required this.id,
    required this.name,
    required this.avatar,
    required this.level,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatar': avatar,
    'level': level,
  };
  factory ProfileSummary.fromJson(Map<String, dynamic> j) => ProfileSummary(
    id: j['id'],
    name: j['name'] ?? '',
    avatar: j['avatar'] ?? 0,
    level: j['level'] ?? 'cm2',
  );
}

/// État de l'enfant actif, sauvegardé sur l'appareil. Chaque enfant a son
/// profil (prénom, niveau, progression) ; on passe de l'un à l'autre.
class AppState extends ChangeNotifier {
  static const _oldKey = 'fanous_state_v1';
  static const _indexKey = 'fanous_profiles_v1';
  static String _childKey(String id) => 'fanous_child_$id';
  SharedPreferences? _prefs;

  /// Profils terminés (l'inscription d'un profil en cours n'y est pas encore).
  List<ProfileSummary> profiles = [];
  String activeId = 'p1';

  /// Profil à retrouver si on abandonne l'ajout d'un enfant.
  String? _returnTo;
  bool get canCancelNewProfile => _returnTo != null;

  /// Rappels : réglage de l'appareil, commun à tous les enfants.
  bool remindersOn = false;
  int reminderHour = 17;
  int reminderMinute = 30;

  bool onboarded = false;
  bool tourDone = false;
  String uiLang = 'ar';
  String name = '';
  String gender = 'boy';
  String level = 'cm2';
  int avatar = 0;

  int xp = 0;
  int coins = 0;
  int streak = 0;
  int bestStreak = 0;
  String? lastActive;
  int reviewsDone = 0;
  int perfectSessions = 0;

  Map<String, LessonProgress> lessons = {};
  Map<String, int> secondsByDay = {};
  Map<String, int> activitiesByDay = {};
  Map<String, int> goodSessionsByDay = {};
  Map<String, int> reviewsByDay = {};
  Map<String, int> secondsBySubject = {};
  Set<String> subjectsTried = {};
  Set<String> badges = {};
  Set<String> challengesClaimed = {}; // « date:id »

  /// Notes enregistrées chaque jour : { jour : { matière ou « _all » : note } }.
  Map<String, Map<String, double>> gradeHistory = {};

  /// Leçon → matière, rempli au démarrage à partir du contenu.
  static Map<String, String> lessonSubject = {};

  /// Note d'une matière sur 20 (moyenne des leçons faites), ou null.
  double? subjectGrade(String subjectId) {
    final g = [
      for (final e in lessons.entries)
        if (lessonSubject[e.key] == subjectId && e.value.grade != null)
          e.value.grade!,
    ];
    if (g.isEmpty) return null;
    return g.reduce((a, b) => a + b) / g.length;
  }

  /// Niveau global sur 20 : moyenne des matières commencées du niveau choisi.
  double? get overallGrade {
    final subjects = lessonSubject.values
        .where((s) => s.startsWith('$level-'))
        .toSet();
    final g = [
      for (final s in subjects)
        if (subjectGrade(s) != null) subjectGrade(s)!,
    ];
    if (g.isEmpty) return null;
    return g.reduce((a, b) => a + b) / g.length;
  }

  /// Évolution d'une note (matière, ou « _all » pour le niveau global)
  /// depuis une semaine, ou depuis le premier jour noté s'il est plus récent.
  double? weekChange(String key) {
    final now = key == '_all' ? overallGrade : subjectGrade(key);
    if (now == null) return null;
    final limit = dayKey(DateTime.now().subtract(const Duration(days: 7)));
    final days = gradeHistory.keys.where((d) => d != today).toList()..sort();
    String? ref;
    for (final d in days) {
      if (gradeHistory[d]!.containsKey(key)) {
        if (d.compareTo(limit) <= 0 || ref == null) ref = d;
      }
    }
    if (ref == null) return null;
    return now - gradeHistory[ref]![key]!;
  }

  bool get anyGrade18 =>
      lessonSubject.values.toSet().any((s) => (subjectGrade(s) ?? 0) >= 18);
  bool get anyGrade16 =>
      lessonSubject.values.toSet().any((s) => (subjectGrade(s) ?? 0) >= 16);

  bool get isRtl => uiLang == 'ar';

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String get today => dayKey(DateTime.now());

  int get totalStars => lessons.values.fold(0, (a, b) => a + b.stars);
  int get lessonsDone => lessons.values.where((l) => l.plays > 0).length;

  /// L'enfant a déjà appris aujourd'hui : la lanterne est allumée.
  bool get litToday => lastActive == today;

  /// La série de jours n'est plus valable si l'enfant n'a rien fait hier ni aujourd'hui.
  int get currentStreak {
    if (lastActive == null) return 0;
    final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    return (lastActive == today || lastActive == yesterday) ? streak : 0;
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final index = _prefs!.getString(_indexKey);
    if (index != null) {
      try {
        final j = jsonDecode(index) as Map<String, dynamic>;
        profiles = ((j['list'] ?? []) as List)
            .map((e) => ProfileSummary.fromJson(e as Map<String, dynamic>))
            .toList();
        activeId = j['active'] ?? (profiles.isEmpty ? 'p1' : profiles[0].id);
        remindersOn = j['remindersOn'] ?? false;
        reminderHour = j['reminderHour'] ?? 17;
        reminderMinute = j['reminderMinute'] ?? 30;
      } catch (_) {}
      _applyJson(_readChild(activeId));
      return;
    }
    // Ancienne version : un seul enfant, enregistré sous une autre clé.
    final old = _readRaw(_oldKey);
    _applyJson(old);
    remindersOn = old['remindersOn'] ?? false;
    if (onboarded) {
      await save();
      await _prefs!.remove(_oldKey);
    }
  }

  Map<String, dynamic> _readRaw(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      // Données illisibles : on repart de zéro plutôt que de bloquer l'app.
      return {};
    }
  }

  Map<String, dynamic> _readChild(String id) => _readRaw(_childKey(id));

  void _applyJson(Map<String, dynamic> j) {
    try {
      onboarded = j['onboarded'] ?? false;
      tourDone = j['tourDone'] ?? false;
      uiLang = j['uiLang'] ?? uiLang;
      name = j['name'] ?? '';
      gender = j['gender'] ?? 'boy';
      level = j['level'] ?? 'cm2';
      avatar = j['avatar'] ?? 0;
      xp = j['xp'] ?? 0;
      coins = j['coins'] ?? 0;
      streak = j['streak'] ?? 0;
      bestStreak = j['bestStreak'] ?? 0;
      lastActive = j['lastActive'];
      reviewsDone = j['reviewsDone'] ?? 0;
      perfectSessions = j['perfectSessions'] ?? 0;
      lessons = ((j['lessons'] ?? {}) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, LessonProgress.fromJson(v)),
      );
      secondsByDay = Map<String, int>.from(j['secondsByDay'] ?? {});
      activitiesByDay = Map<String, int>.from(j['activitiesByDay'] ?? {});
      goodSessionsByDay = Map<String, int>.from(j['goodSessionsByDay'] ?? {});
      reviewsByDay = Map<String, int>.from(j['reviewsByDay'] ?? {});
      secondsBySubject = Map<String, int>.from(j['secondsBySubject'] ?? {});
      subjectsTried = Set<String>.from(j['subjectsTried'] ?? []);
      badges = Set<String>.from(j['badges'] ?? []);
      challengesClaimed = Set<String>.from(j['challengesClaimed'] ?? []);
      gradeHistory = ((j['gradeHistory'] ?? {}) as Map<String, dynamic>).map(
        (d, v) => MapEntry(
          d,
          (v as Map<String, dynamic>).map(
            (k, g) => MapEntry(k, (g as num).toDouble()),
          ),
        ),
      );
    } catch (_) {}
  }

  Map<String, dynamic> _childJson() => {
    'onboarded': onboarded,
    'tourDone': tourDone,
    'uiLang': uiLang,
    'name': name,
    'gender': gender,
    'level': level,
    'avatar': avatar,
    'xp': xp,
    'coins': coins,
    'streak': streak,
    'bestStreak': bestStreak,
    'lastActive': lastActive,
    'reviewsDone': reviewsDone,
    'perfectSessions': perfectSessions,
    'lessons': lessons.map((k, v) => MapEntry(k, v.toJson())),
    'secondsByDay': secondsByDay,
    'activitiesByDay': activitiesByDay,
    'goodSessionsByDay': goodSessionsByDay,
    'reviewsByDay': reviewsByDay,
    'secondsBySubject': secondsBySubject,
    'subjectsTried': subjectsTried.toList(),
    'badges': badges.toList(),
    'challengesClaimed': challengesClaimed.toList(),
    'gradeHistory': gradeHistory,
  };

  Future<void> save() async {
    if (onboarded) {
      final summary = ProfileSummary(
        id: activeId,
        name: name,
        avatar: avatar,
        level: level,
      );
      final i = profiles.indexWhere((p) => p.id == activeId);
      i < 0 ? profiles.add(summary) : profiles[i] = summary;
      _returnTo = null;
    }
    await _prefs?.setString(_childKey(activeId), jsonEncode(_childJson()));
    await _writeIndex();
  }

  Future<void> _writeIndex() async {
    final active = profiles.any((p) => p.id == activeId) || _returnTo == null
        ? activeId
        : _returnTo!;
    await _prefs?.setString(
      _indexKey,
      jsonEncode({
        'active': active,
        'remindersOn': remindersOn,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'list': profiles.map((p) => p.toJson()).toList(),
      }),
    );
  }

  /// Passe à un autre enfant.
  Future<void> switchTo(String id) async {
    if (id == activeId) return;
    await save();
    activeId = id;
    _applyJson(_readChild(id));
    await _writeIndex();
    notifyListeners();
  }

  /// Commence l'inscription d'un nouvel enfant (écrans de bienvenue).
  Future<void> startNewProfile() async {
    await save();
    _returnTo = activeId;
    var n = profiles.length + 1;
    while (profiles.any((p) => p.id == 'p$n')) {
      n++;
    }
    activeId = 'p$n';
    _applyJson({'uiLang': uiLang});
    notifyListeners();
  }

  /// Abandonne l'ajout d'un enfant et revient au profil précédent.
  Future<void> cancelNewProfile() async {
    final back = _returnTo;
    if (back == null) return;
    await _prefs?.remove(_childKey(activeId));
    _returnTo = null;
    activeId = back;
    _applyJson(_readChild(back));
    await _writeIndex();
    notifyListeners();
  }

  /// Supprime le profil actif et passe à un autre enfant.
  Future<void> deleteActiveProfile() async {
    if (profiles.length < 2) return;
    final gone = activeId;
    profiles.removeWhere((p) => p.id == gone);
    await _prefs?.remove(_childKey(gone));
    activeId = profiles.first.id;
    _applyJson(_readChild(activeId));
    await _writeIndex();
    notifyListeners();
  }

  void update(VoidCallback change) {
    change();
    notifyListeners();
    save();
  }

  /// Compte une activité du jour et fait avancer la série. Renvoie true si
  /// c'est la première activité d'aujourd'hui.
  bool _markActive(int seconds) {
    final t = today;
    secondsByDay[t] = (secondsByDay[t] ?? 0) + seconds;
    activitiesByDay[t] = (activitiesByDay[t] ?? 0) + 1;
    if (lastActive == t) return false;
    final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    streak = lastActive == yesterday ? streak + 1 : 1;
    if (streak > bestStreak) bestStreak = streak;
    lastActive = t;
    return true;
  }

  SessionResult recordSession({
    required String subjectId,
    required String lessonId,
    required int correct,
    required int total,
    required int seconds,
  }) {
    final ratio = total == 0 ? 0.0 : correct / total;
    final stars = ratio >= 0.9
        ? 3
        : ratio >= 0.7
        ? 2
        : ratio >= 0.4
        ? 1
        : 0;
    final gainedXp = correct * 10 + 10;
    final gainedCoins = stars * 5;
    final lp = lessons.putIfAbsent(lessonId, () => LessonProgress());
    lp.plays++;
    lp.total += ratio;
    lp.recent = [...lp.recent, ratio];
    if (lp.recent.length > 3) {
      lp.recent = lp.recent.sublist(lp.recent.length - 3);
    }
    if (ratio > lp.best) lp.best = ratio;
    if (stars > lp.stars) lp.stars = stars;
    xp += gainedXp;
    coins += gainedCoins;
    if (correct == total && total > 0) perfectSessions++;
    final t = today;
    if (ratio >= 0.8) goodSessionsByDay[t] = (goodSessionsByDay[t] ?? 0) + 1;
    secondsBySubject[subjectId] = (secondsBySubject[subjectId] ?? 0) + seconds;
    subjectsTried.add(subjectId);
    final streakUp = _markActive(seconds);
    final day = gradeHistory.putIfAbsent(t, () => {});
    final sg = subjectGrade(subjectId);
    if (sg != null) day[subjectId] = sg;
    final og = overallGrade;
    if (og != null) day['_all'] = og;
    _claimChallenges();
    final fresh = _checkBadges();
    notifyListeners();
    save();
    return SessionResult(
      correct: correct,
      total: total,
      xp: gainedXp,
      coins: gainedCoins,
      stars: stars,
      seconds: seconds,
      streakIncreased: streakUp,
      newBadges: fresh,
    );
  }

  ({bool streakUp, List<BadgeDef> badges}) recordReview({
    required String subjectId,
    required int seconds,
  }) {
    reviewsDone++;
    xp += 5;
    final t = today;
    reviewsByDay[t] = (reviewsByDay[t] ?? 0) + 1;
    secondsBySubject[subjectId] = (secondsBySubject[subjectId] ?? 0) + seconds;
    final up = _markActive(seconds);
    _claimChallenges();
    final fresh = _checkBadges();
    notifyListeners();
    save();
    return (streakUp: up, badges: fresh);
  }

  // Défis du jour : (id, objectif, progression, récompense en XP)
  List<({String id, int goal, int value, int xp})> get dailyChallenges {
    final t = today;
    return [
      (id: 'ch1', goal: 1, value: activitiesByDay[t] ?? 0, xp: 20),
      (id: 'ch2', goal: 3, value: goodSessionsByDay[t] ?? 0, xp: 180),
      (id: 'ch3', goal: 1, value: reviewsByDay[t] ?? 0, xp: 20),
    ];
  }

  void _claimChallenges() {
    final t = today;
    for (final c in dailyChallenges) {
      final key = '$t:${c.id}';
      if (c.value >= c.goal && !challengesClaimed.contains(key)) {
        challengesClaimed.add(key);
        xp += c.xp;
      }
    }
  }

  List<BadgeDef> _checkBadges() {
    final fresh = <BadgeDef>[];
    for (final b in allBadges) {
      if (!badges.contains(b.id) && b.earned(this)) {
        badges.add(b.id);
        fresh.add(b);
      }
    }
    return fresh;
  }

  Future<void> reset() async {
    xp = 0;
    coins = 0;
    streak = 0;
    bestStreak = 0;
    lastActive = null;
    reviewsDone = 0;
    perfectSessions = 0;
    lessons = {};
    secondsByDay = {};
    activitiesByDay = {};
    goodSessionsByDay = {};
    reviewsByDay = {};
    secondsBySubject = {};
    subjectsTried = {};
    badges = {};
    challengesClaimed = {};
    gradeHistory = {};
    notifyListeners();
    await save();
  }
}
