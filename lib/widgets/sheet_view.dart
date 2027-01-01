import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Affiche un résumé de cours écrit dans un format texte très simple :
///   # Titre de partie          ## Sous-titre
///   > Encadré à retenir        - Élément de liste
///   | a | b | c |  (tableau, la 1re ligne est l'en-tête)
///   => étape 1 → étape 2       (schéma en étapes)
///   ! fichier.webp | description  (schéma, dans assets/images/)
///   ligne vide = nouveau paragraphe ; **gras** dans le texte.
class SheetView extends StatelessWidget {
  final String source;
  final Color color;
  const SheetView({super.key, required this.source, required this.color});

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    final lines = source.split('\n');
    var i = 0;
    while (i < lines.length) {
      final l = lines[i].trimRight();
      if (l.trim().isEmpty) {
        i++;
        continue;
      }
      if (l.startsWith('## ')) {
        blocks.add(_heading(l.substring(3), 17, AppColors.ink));
      } else if (l.startsWith('# ')) {
        blocks.add(_heading(l.substring(2), 20, color));
      } else if (l.startsWith('> ')) {
        final buf = <String>[];
        while (i < lines.length && lines[i].startsWith('> ')) {
          buf.add(lines[i].substring(2));
          i++;
        }
        blocks.add(_box(buf.join('\n')));
        continue;
      } else if (l.startsWith('| ')) {
        final rows = <List<String>>[];
        while (i < lines.length && lines[i].startsWith('| ')) {
          final r = lines[i].trim();
          rows.add(
            r
                .substring(1, r.length - 1)
                .split('|')
                .map((c) => c.trim())
                .toList(),
          );
          i++;
        }
        blocks.add(_table(rows));
        continue;
      } else if (l.startsWith('! ')) {
        blocks.add(_image(l.substring(2).trim()));
      } else if (l.startsWith('=> ')) {
        blocks.add(_flow(l.substring(3).split(' → ')));
      } else if (l.startsWith('- ')) {
        final buf = <String>[];
        while (i < lines.length && lines[i].startsWith('- ')) {
          buf.add(lines[i].substring(2));
          i++;
        }
        blocks.add(_list(buf));
        continue;
      } else {
        final buf = <String>[];
        while (i < lines.length &&
            lines[i].trim().isNotEmpty &&
            !RegExp(r'^(#|> |\| |=> |- |! )').hasMatch(lines[i])) {
          buf.add(lines[i].trim());
          i++;
        }
        blocks.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: rich(buf.join('\n'), 16.5),
          ),
        );
        continue;
      }
      i++;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: blocks,
    );
  }

  /// Texte avec **gras**.
  static Widget rich(String text, double size, {Color? color}) {
    final parts = text.split('**');
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: size,
          height: 1.55,
          color: color ?? AppColors.ink,
        ),
        children: [
          for (var k = 0; k < parts.length; k++)
            TextSpan(
              text: parts[k],
              style: k.isOdd
                  ? const TextStyle(fontWeight: FontWeight.w800)
                  : null,
            ),
        ],
      ),
    );
  }

  /// Schéma : fond blanc pour rester lisible sur toutes les pages.
  Widget _image(String spec) {
    final parts = spec.split('|');
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Image.asset(
        'assets/images/${parts.first.trim()}',
        fit: BoxFit.contain,
        semanticLabel: parts.length > 1 ? parts[1].trim() : null,
      ),
    );
  }

  Widget _heading(String t, double size, Color c) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Text(
      t,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: c),
    ),
  );

  Widget _box(String t) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
      border: BorderDirectional(start: BorderSide(color: color, width: 5)),
    ),
    child: rich(t, 16),
  );

  Widget _list(List<String> items) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final it in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: rich(it, 16)),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _flow(List<String> steps) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var k = 0; k < steps.length; k++) ...[
          if (k > 0)
            Builder(
              builder: (context) => Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back_rounded
                    : Icons.arrow_forward_rounded,
                color: color,
                size: 20,
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: rich(steps[k], 15),
          ),
        ],
      ],
    ),
  );

  Widget _table(List<List<String>> rows) {
    final n = rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.line),
          verticalInside: BorderSide(color: AppColors.line),
        ),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (var r = 0; r < rows.length; r++)
            TableRow(
              decoration: BoxDecoration(
                color: r == 0 ? color.withValues(alpha: 0.14) : Colors.white,
              ),
              children: [
                for (var c = 0; c < n; c++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    child: Text(
                      c < rows[r].length ? rows[r][c] : '',
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.35,
                        fontWeight: r == 0 ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
