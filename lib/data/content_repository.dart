import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/content.dart';

/// Charge l'index des niveaux et, à la demande, le contenu de chaque matière.
class ContentRepository {
  List<LevelInfo> levels = [];
  final Map<String, SubjectContent> _cache = {};

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/content/index.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    levels = (j['levels'] as List).map((l) => LevelInfo.fromJson(l)).toList();
    // Le contenu est léger : on le charge en entier pour calculer les notes.
    for (final lv in levels) {
      for (final s in lv.subjects) {
        final c = await subject(s);
        for (final l in c.lessons) {
          lessonSubject[l.id] = s.id;
        }
      }
    }
  }

  /// Leçon → matière (identifiants).
  final Map<String, String> lessonSubject = {};

  LevelInfo level(String id) =>
      levels.firstWhere((l) => l.id == id, orElse: () => levels.first);

  Future<SubjectContent> subject(SubjectRef ref) async {
    if (_cache.containsKey(ref.id)) return _cache[ref.id]!;
    if (ref.file == null) return _cache[ref.id] = SubjectContent.empty();
    final raw = await rootBundle.loadString('assets/content/${ref.file}');
    return _cache[ref.id] = SubjectContent.fromJson(jsonDecode(raw));
  }

  /// Toutes les matières d'un niveau, chargées (pour l'espace parents).
  Future<Map<SubjectRef, SubjectContent>> allSubjects(String levelId) async {
    final out = <SubjectRef, SubjectContent>{};
    for (final s in level(levelId).subjects) {
      out[s] = await subject(s);
    }
    return out;
  }
}
