import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/content.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Un document à imprimer (PDF), téléchargé à la demande depuis son adresse.
class LibraryDoc {
  final String subject; // id de la matière (ex. cm2-francais)
  final String kind; // lessons, exercises, exam, corrections
  final String title;
  final String url;
  final String size;
  LibraryDoc(this.subject, this.kind, this.title, this.url, this.size);

  factory LibraryDoc.fromJson(Map<String, dynamic> j) => LibraryDoc(
    j['subject'],
    j['kind'],
    j['title'],
    j['url'],
    j['size'] ?? '',
  );
}

Future<List<LibraryDoc>> loadLibraryDocs() async {
  try {
    final raw = await rootBundle.loadString('assets/content/library.json');
    return ((jsonDecode(raw)['docs'] ?? []) as List)
        .map((d) => LibraryDoc.fromJson(d))
        .toList();
  } catch (_) {
    return [];
  }
}

/// Bibliothèque : fiches de leçons (dans l'app) et documents à imprimer
/// (examens, exercices, corrigés), par matière.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late Future<List<LibraryDoc>> docs = loadLibraryDocs();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final lang = app.uiLang;
    final level = context.repo.level(app.level);
    return FutureBuilder<List<LibraryDoc>>(
      future: docs,
      builder: (context, snap) {
        final all = snap.data ?? [];
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Text(
              context.tr('library'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            Text(
              context.tr('libraryHint'),
              style: const TextStyle(color: AppColors.muted, fontSize: 15),
            ),
            const SizedBox(height: 14),
            for (final s in level.subjects) ...[
              _SubjectBlock(
                subject: s,
                docs: all.where((d) => d.subject == s.id).toList(),
                lang: lang,
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _SubjectBlock extends StatelessWidget {
  final SubjectRef subject;
  final List<LibraryDoc> docs;
  final String lang;
  const _SubjectBlock({
    required this.subject,
    required this.docs,
    required this.lang,
  });

  static const _kindIcons = {
    'lessons': Icons.menu_book_rounded,
    'exercises': Icons.edit_note_rounded,
    'exam': Icons.assignment_rounded,
    'corrections': Icons.fact_check_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(subject.color);
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadius),
        side: const BorderSide(color: AppColors.line, width: 1.5),
      ),
      child: ExpansionTile(
        shape: const Border(),
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            subject.icon,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        title: Text(
          subject.title[lang] ?? subject.title['fr']!,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        children: [
          ListTile(
            leading: Icon(Icons.auto_stories_rounded, color: color),
            title: Text(
              context.tr('lessonSheets'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LessonSheetsScreen(subject: subject),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                context.tr('printables'),
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (docs.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  context.tr('printablesSoon'),
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
            ),
          for (final d in docs)
            ListTile(
              leading: Icon(
                _kindIcons[d.kind] ?? Icons.picture_as_pdf_rounded,
                color: color,
              ),
              title: Text(
                d.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                [
                  context.tr('kind_${d.kind}'),
                  if (d.size.isNotEmpty) d.size,
                ].join(' · '),
              ),
              trailing: const Icon(Icons.download_rounded),
              onTap: () async {
                final ok = await launchUrl(
                  Uri.parse(d.url),
                  mode: LaunchMode.externalApplication,
                );
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('openFailed'))),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}

/// Toutes les fiches de leçons d'une matière, à lire ou écouter.
class LessonSheetsScreen extends StatelessWidget {
  final SubjectRef subject;
  const LessonSheetsScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final lang = context.app.uiLang;
    final dir = subject.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final color = AppColors.fromHex(subject.color);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          subject.title[lang] ?? subject.title['fr']!,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: FutureBuilder<SubjectContent>(
        future: context.repo.subject(subject),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final c = snap.data!;
          if (c.lessons.isEmpty) {
            return Center(
              child: Text(
                context.tr('levelSoon'),
                style: const TextStyle(fontSize: 17),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: c.lessons.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final l = c.lessons[i];
              final domain =
                  c.domains
                      .where((d) => d.id == l.domain)
                      .map((d) => d.title)
                      .firstOrNull ??
                  '';
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: cardDecoration(),
                child: Directionality(
                  textDirection: dir,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  domain,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  l.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Écouter',
                            onPressed: () => Speaker.say(
                              '${l.title}. ${l.summary}',
                              subject.lang,
                            ),
                            icon: const Icon(
                              Icons.volume_up_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l.summary,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
