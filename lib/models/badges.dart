import 'package:material_ui/material_ui.dart';

import 'app_state.dart';

enum BadgeCat { discovery, progress, performance, steady }

class BadgeDef {
  final String id;
  final BadgeCat cat;
  final IconData icon;
  final Map<String, String> name;
  final bool Function(AppState s) earned;
  const BadgeDef(this.id, this.cat, this.icon, this.name, this.earned);
}

final List<BadgeDef> allBadges = [
  BadgeDef('first', BadgeCat.discovery, Icons.flag_rounded, {
    'ar': 'الخطوة الأولى',
    'fr': 'Premier pas',
    'en': 'First step',
  }, (s) => s.lessonsDone >= 1),
  BadgeDef('explorer', BadgeCat.discovery, Icons.explore_rounded, {
    'ar': 'مستكشف',
    'fr': 'Explorateur',
    'en': 'Explorer',
  }, (s) => s.subjectsTried.length >= 3),
  BadgeDef('globetrotter', BadgeCat.discovery, Icons.public_rounded, {
    'ar': 'رحّالة',
    'fr': 'Grand voyageur',
    'en': 'Globetrotter',
  }, (s) => s.subjectsTried.length >= 6),
  BadgeDef('reviewer', BadgeCat.discovery, Icons.style_rounded, {
    'ar': 'مُراجِع',
    'fr': 'Réviseur',
    'en': 'Reviewer',
  }, (s) => s.reviewsDone >= 1),
  BadgeDef('lessons5', BadgeCat.progress, Icons.menu_book_rounded, {
    'ar': '5 دروس',
    'fr': '5 leçons',
    'en': '5 lessons',
  }, (s) => s.lessonsDone >= 5),
  BadgeDef('lessons15', BadgeCat.progress, Icons.auto_stories_rounded, {
    'ar': '15 درسًا',
    'fr': '15 leçons',
    'en': '15 lessons',
  }, (s) => s.lessonsDone >= 15),
  BadgeDef('grade16', BadgeCat.progress, Icons.trending_up_rounded, {
    'ar': '16 في مادة',
    'fr': '16 dans une matière',
    'en': '16 in a subject',
  }, (s) => s.anyGrade16),
  BadgeDef('grade18', BadgeCat.progress, Icons.rocket_launch_rounded, {
    'ar': '18 في مادة',
    'fr': '18 dans une matière',
    'en': '18 in a subject',
  }, (s) => s.anyGrade18),
  BadgeDef('perfect', BadgeCat.performance, Icons.workspace_premium_rounded, {
    'ar': 'سلسلة كاملة',
    'fr': 'Sans faute',
    'en': 'Perfect',
  }, (s) => s.perfectSessions >= 1),
  BadgeDef('perfect5', BadgeCat.performance, Icons.military_tech_rounded, {
    'ar': '5 سلاسل كاملة',
    'fr': '5 sans-faute',
    'en': '5 perfects',
  }, (s) => s.perfectSessions >= 5),
  BadgeDef('stars15', BadgeCat.performance, Icons.star_rounded, {
    'ar': '15 نجمة',
    'fr': '15 étoiles',
    'en': '15 stars',
  }, (s) => s.totalStars >= 15),
  BadgeDef('stars45', BadgeCat.performance, Icons.auto_awesome_rounded, {
    'ar': '45 نجمة',
    'fr': '45 étoiles',
    'en': '45 stars',
  }, (s) => s.totalStars >= 45),
  BadgeDef('streak3', BadgeCat.steady, Icons.light_mode_rounded, {
    'ar': '3 أيام',
    'fr': '3 jours',
    'en': '3 days',
  }, (s) => s.bestStreak >= 3),
  BadgeDef('streak7', BadgeCat.steady, Icons.wb_twilight_rounded, {
    'ar': 'أسبوع كامل',
    'fr': 'Une semaine',
    'en': 'One week',
  }, (s) => s.bestStreak >= 7),
  BadgeDef('streak30', BadgeCat.steady, Icons.nights_stay_rounded, {
    'ar': 'شهر كامل',
    'fr': 'Un mois',
    'en': 'One month',
  }, (s) => s.bestStreak >= 30),
  BadgeDef('review10', BadgeCat.steady, Icons.repeat_rounded, {
    'ar': '10 مراجعات',
    'fr': '10 révisions',
    'en': '10 reviews',
  }, (s) => s.reviewsDone >= 10),
];
