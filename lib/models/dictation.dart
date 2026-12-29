import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

/// Une dictée : un texte lu à l'enfant, qui l'écrit.
class Dictation {
  final String id;
  final String level;
  final String lang; // fr ou ar
  final String title;
  final String focus; // ce que l'enfant vérifie en relisant
  final String text;
  final bool custom; // ajoutée par le parent

  Dictation({
    required this.id,
    required this.level,
    required this.lang,
    required this.title,
    required this.focus,
    required this.text,
    this.custom = false,
  });

  bool get isRtl => lang == 'ar';

  factory Dictation.fromJson(Map<String, dynamic> j, {bool custom = false}) =>
      Dictation(
        id: j['id'],
        level: j['level'] ?? '',
        lang: j['lang'],
        title: j['title'],
        focus: j['focus'] ?? '',
        text: j['text'],
        custom: custom,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'level': level,
    'lang': lang,
    'title': title,
    'focus': focus,
    'text': text,
  };

  /// Les phrases du texte.
  List<String> get sentences => splitSentences(text);

  /// Pour chaque phrase, ses groupes de mots (« groupes de souffle »).
  List<List<String>> get groups => [
    for (final s in sentences) splitGroups(s, lang),
  ];

  int get wordCount => words(text).length;
}

final _sentenceEnd = RegExp(r'(?<=[.!?؟…»])\s+(?=\S)');

List<String> splitSentences(String text) => text
    .replaceAll('\n', ' ')
    .split(_sentenceEnd)
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

List<String> words(String s) =>
    s.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).toList();

/// Découpe une phrase en petits groupes de mots, en respectant la ponctuation,
/// comme le fait un maître qui dicte : 3 à 4 mots en français, 2 à 3 en arabe.
List<String> splitGroups(String sentence, String lang) {
  final maxWords = lang == 'ar' ? 3 : 4;
  final out = <String>[];
  for (final part in sentence.split(RegExp(r'(?<=[,،;:])\s+'))) {
    final w = words(part);
    if (w.isEmpty) continue;
    final n = (w.length / maxWords).ceil();
    final size = (w.length / n).ceil();
    for (var i = 0; i < w.length; i += size) {
      out.add(
        w.sublist(i, i + size > w.length ? w.length : i + size).join(' '),
      );
    }
  }
  return out;
}

/// Retire les voyelles courtes arabes (l'enfant écrit sans les voyelles) et
/// la ponctuation, pour comparer mot à mot.
String normalizeWord(String w, String lang) {
  var s = w.toLowerCase();
  if (lang == 'ar') {
    s = s.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '');
  }
  s = s.replaceAll('’', "'");
  return s.replaceAll(RegExp(r'''[.,;:!?؟،«»"()\[\]…–—\-]'''), '');
}

enum WordMark { ok, wrong, missing, extra }

class MarkedWord {
  final String expected; // mot du texte ('' pour un mot en trop)
  final String written; // mot écrit par l'enfant ('' s'il manque)
  final WordMark mark;
  MarkedWord(this.expected, this.written, this.mark);
}

/// Compare le texte écrit par l'enfant au texte de la dictée, mot à mot.
List<MarkedWord> compareDictation(
  String expected,
  String written,
  String lang,
) {
  final a = words(expected);
  final b = words(written);
  final na = a.map((w) => normalizeWord(w, lang)).toList();
  final nb = b.map((w) => normalizeWord(w, lang)).toList();
  final n = a.length, m = b.length;
  // Distance d'édition au niveau des mots (substitution, oubli, ajout).
  final d = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  for (var i = 0; i <= n; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j <= m; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= n; i++) {
    for (var j = 1; j <= m; j++) {
      final same = na[i - 1] == nb[j - 1];
      d[i][j] = [
        d[i - 1][j - 1] + (same ? 0 : 1),
        d[i - 1][j] + 1,
        d[i][j - 1] + 1,
      ].reduce((x, y) => x < y ? x : y);
    }
  }
  final out = <MarkedWord>[];
  var i = n, j = m;
  while (i > 0 || j > 0) {
    if (i > 0 && j > 0) {
      final same = na[i - 1] == nb[j - 1];
      if (d[i][j] == d[i - 1][j - 1] + (same ? 0 : 1)) {
        out.add(
          MarkedWord(a[i - 1], b[j - 1], same ? WordMark.ok : WordMark.wrong),
        );
        i--;
        j--;
        continue;
      }
    }
    if (i > 0 && d[i][j] == d[i - 1][j] + 1) {
      out.add(MarkedWord(a[i - 1], '', WordMark.missing));
      i--;
    } else {
      out.add(MarkedWord('', b[j - 1], WordMark.extra));
      j--;
    }
  }
  return out.reversed.toList();
}

/// Les dictées : celles de l'app et celles que le parent a ajoutées
/// (gardées sur l'appareil seulement).
class DictationStore {
  static const _key = 'fanous_dictees_v1';
  static List<Dictation>? _builtIn;

  static Future<List<Dictation>> builtIn() async {
    if (_builtIn != null) return _builtIn!;
    try {
      final raw = jsonDecode(
        await rootBundle.loadString('assets/content/dictees.json'),
      );
      _builtIn = [
        for (final j in (raw['dictations'] as List)) Dictation.fromJson(j),
      ];
    } catch (_) {
      _builtIn = [];
    }
    return _builtIn!;
  }

  static Future<List<Dictation>> custom() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final j in (jsonDecode(raw) as List))
          Dictation.fromJson(j, custom: true),
      ];
    } catch (_) {
      return [];
    }
  }

  static Future<List<Dictation>> all(String lang) async => [
    ...(await custom()).where((d) => d.lang == lang),
    ...(await builtIn()).where((d) => d.lang == lang),
  ];

  static Future<void> _save(List<Dictation> list) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode([for (final d in list) d.toJson()]));
  }

  static Future<void> saveCustom(Dictation d) async {
    final list = await custom();
    list.removeWhere((x) => x.id == d.id);
    list.insert(0, d);
    await _save(list);
  }

  static Future<void> deleteCustom(String id) async {
    final list = await custom();
    list.removeWhere((x) => x.id == id);
    await _save(list);
  }
}
