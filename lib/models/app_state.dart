import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'badges.dart';

class LessonProgress {
  int plays;
  int stars; // meilleur nombre d'étoiles (0 à 3)
  double best; // meilleur score (0 à 1)
  double total; // somme des scores, pour la moyenne
  LessonProgress({
    this.plays = 0,
    this.stars = 0,
    this.best = 0,
    this.total = 0,
  });

  Map<String, dynamic> toJson() => {
    'p': plays,
    's': stars,
    'b': best,
    't': total,
  };
  factory LessonProgress.fromJson(Map<String, dynamic> j) => LessonProgress(
    plays: j['p'] ?? 0,
    stars: j['s'] ?? 0,
    best: (j['b'] ?? 0).toDouble(),
    total: (j['t'] ?? 0).toDouble(),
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

/// État de l'enfant, sauvegardé sur l'appareil.
class AppState extends ChangeNotifier {
  static const _key = 'fanous_state_v1';
  SharedPreferences? _prefs;

  bool onboarded = false;
  bool tourDone = false;
  String uiLang = 'ar';
  String name = '';
  String gender = 'boy';
  String level = 'cm2';
  int avatar = 0;
  bool remindersOn = false;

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

  bool get isRtl => uiLang == 'ar';

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String get today => dayKey(DateTime.now());

  int get totalStars => lessons.values.fold(0, (a, b) => a + b.stars);
  int get lessonsDone => lessons.values.where((l) => l.plays > 0).length;

  /// La série de jours n'est plus valable si l'enfant n'a rien fait hier ni aujourd'hui.
  int get currentStreak {
    if (lastActive == null) return 0;
    final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    return (lastActive == today || lastActive == yesterday) ? streak : 0;
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      onboarded = j['onboarded'] ?? false;
      tourDone = j['tourDone'] ?? false;
      uiLang = j['uiLang'] ?? 'ar';
      name = j['name'] ?? '';
      gender = j['gender'] ?? 'boy';
      level = j['level'] ?? 'cm2';
      avatar = j['avatar'] ?? 0;
      remindersOn = j['remindersOn'] ?? false;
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
    } catch (_) {
      // Données illisibles : on repart de zéro plutôt que de bloquer l'app.
    }
  }

  Future<void> save() async {
    final j = {
      'onboarded': onboarded,
      'tourDone': tourDone,
      'uiLang': uiLang,
      'name': name,
      'gender': gender,
      'level': level,
      'avatar': avatar,
      'remindersOn': remindersOn,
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
    };
    await _prefs?.setString(_key, jsonEncode(j));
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
    notifyListeners();
    await save();
  }
}
