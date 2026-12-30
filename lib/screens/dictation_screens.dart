import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/content.dart';
import '../models/dictation.dart';
import '../services/dictation_audio.dart';
import '../services/page_reader.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../widgets/scenery.dart';

/// Textes de l'écran des dictées, dans la langue de l'app.
const _txt = <String, Map<String, String>>{
  'dictations': {'fr': 'Dictées', 'ar': 'الإملاء', 'en': 'Dictations'},
  'hint': {
    'fr': 'Prends ton cahier et un crayon. Layth lit le texte, tu l\'écris.',
    'ar': 'خذ دفترك وقلمك. ليث يقرأ النص، وأنت تكتبه.',
    'en': 'Take your notebook and a pencil. Layth reads, you write.',
  },
  'add': {
    'fr': 'Ajouter un texte (parent)',
    'ar': 'إضافة نص (للوالدين)',
    'en': 'Add a text (parent)',
  },
  'mine': {'fr': 'Ajoutée par vous', 'ar': 'أضفتموه', 'en': 'Added by you'},
  'words': {'fr': '{n} mots', 'ar': '{n} كلمة', 'en': '{n} words'},
  'parentVoice': {
    'fr': 'Voix du parent',
    'ar': 'صوت الوالد(ة)',
    'en': 'Parent\'s voice',
  },
  'appVoice': {'fr': 'Voix de l\'app', 'ar': 'صوت التطبيق', 'en': 'App voice'},
  'speed': {'fr': 'Rythme', 'ar': 'الإيقاع', 'en': 'Pace'},
  'slow': {'fr': 'Lent', 'ar': 'بطيء', 'en': 'Slow'},
  'normal': {'fr': 'Normal', 'ar': 'عادي', 'en': 'Normal'},
  'fast': {'fr': 'Rapide', 'ar': 'سريع', 'en': 'Fast'},
  'typeInApp': {
    'fr': 'Écrire dans l\'app (correction automatique)',
    'ar': 'الكتابة في التطبيق (تصحيح تلقائي)',
    'en': 'Type in the app (automatic correction)',
  },
  'start': {
    'fr': 'Commencer la dictée',
    'ar': 'ابدأ الإملاء',
    'en': 'Start the dictation',
  },
  'record': {
    'fr': 'Enregistrer ma voix (parent)',
    'ar': 'تسجيل صوتي (للوالدين)',
    'en': 'Record my voice (parent)',
  },
  'edit': {'fr': 'Modifier', 'ar': 'تعديل', 'en': 'Edit'},
  'delete': {'fr': 'Supprimer', 'ar': 'حذف', 'en': 'Delete'},
  'showText': {
    'fr': 'Voir le texte (parent)',
    'ar': 'عرض النص (للوالدين)',
    'en': 'Show the text (parent)',
  },
  'focus': {'fr': 'En relisant, vérifie :', 'ar': 'للمراجعة:', 'en': 'Check:'},
  'listenAll': {
    'fr': 'Écoute d\'abord tout le texte.',
    'ar': 'استمع أولًا إلى النص كاملًا.',
    'en': 'First, listen to the whole text.',
  },
  'listen': {'fr': 'Écoute bien…', 'ar': 'استمع جيدًا…', 'en': 'Listen…'},
  'write': {'fr': 'Écris !', 'ar': 'اكتب!', 'en': 'Write!'},
  'reread': {
    'fr': 'Relis ta dictée pendant que j\'écoute avec toi.',
    'ar': 'راجع ما كتبته بينما أعيد القراءة.',
    'en': 'Check your writing while I read it again.',
  },
  'sentence': {
    'fr': 'Phrase {i} sur {n}',
    'ar': 'الجملة {i} من {n}',
    'en': 'Sentence {i} of {n}',
  },
  'pause': {'fr': 'Pause', 'ar': 'توقّف', 'en': 'Pause'},
  'resume': {'fr': 'Reprendre', 'ar': 'تابع', 'en': 'Resume'},
  'repeat': {'fr': 'Répéter', 'ar': 'أعد', 'en': 'Repeat'},
  'finished': {
    'fr': 'La dictée est finie !',
    'ar': 'انتهى الإملاء!',
    'en': 'The dictation is over!',
  },
  'correct': {
    'fr': 'Voir le texte et me corriger',
    'ar': 'عرض النص والتصحيح',
    'en': 'See the text and correct myself',
  },
  'typeHere': {
    'fr': 'Écris ta dictée ici…',
    'ar': 'اكتب الإملاء هنا…',
    'en': 'Type your dictation here…',
  },
  'result': {'fr': 'Ma correction', 'ar': 'تصحيحي', 'en': 'My correction'},
  'errors0': {
    'fr': 'Bravo, aucune faute !',
    'ar': 'أحسنت، لا يوجد أي خطأ!',
    'en': 'Well done, no mistakes!',
  },
  'errors': {
    'fr': '{n} mot(s) à revoir',
    'ar': 'كلمات للمراجعة: {n}',
    'en': '{n} word(s) to check',
  },
  'legend': {
    'fr': 'Vert : juste. Rouge : à corriger (le bon mot est dessous). Barré : en trop. Orange : oublié.',
    'ar': 'الأخضر: صحيح. الأحمر: للتصحيح (الكلمة الصحيحة تحته). المشطوب: زائد. البرتقالي: منسي.',
    'en': 'Green: right. Red: to fix (right word below). Struck: extra. Orange: forgotten.',
  },
  'paperCheck': {
    'fr': 'Compare avec ton cahier et souligne tes fautes. Recopie 3 fois chaque mot mal écrit.',
    'ar': 'قارن مع دفترك وضع خطًا تحت أخطائك. انقل كل كلمة أخطأت فيها 3 مرات.',
    'en': 'Compare with your notebook and underline your mistakes.',
  },
  'photo': {
    'fr': 'Photographier ma page',
    'ar': 'تصوير صفحتي',
    'en': 'Take a photo of my page',
  },
  'photoGallery': {
    'fr': 'Choisir une photo',
    'ar': 'اختيار صورة',
    'en': 'Choose a photo',
  },
  'photoHint': {
    'fr': 'Pose le cahier à plat, bien éclairé, et prends seulement le texte de la dictée. La photo reste sur le téléphone.',
    'ar': 'ضع الدفتر مسطّحًا في مكان مضيء، وصوّر نص الإملاء فقط. تبقى الصورة على الهاتف.',
    'en': 'Lay the notebook flat in good light. The photo stays on the phone.',
  },
  'photoReading': {
    'fr': 'Je lis ta page…',
    'ar': 'أقرأ صفحتك…',
    'en': 'Reading your page…',
  },
  'photoFailed': {
    'fr': 'Je n\'ai pas réussi à lire la page. Essaie avec plus de lumière, ou corrige avec le texte.',
    'ar': 'لم أتمكن من قراءة الصفحة. حاول في مكان أكثر إضاءة، أو صحّح بالنص.',
    'en': 'I could not read the page. Try with more light.',
  },
  'checkTitle': {
    'fr': 'Vérification (parent)',
    'ar': 'التحقق (للوالدين)',
    'en': 'Check (parent)',
  },
  'checkHint': {
    'fr': 'L\'app n\'est pas sûre de ces mots : l\'écriture est peut-être juste, mais difficile à lire. Regardez le cahier et touchez « Juste » ou « Faute » pour chaque mot.',
    'ar': 'التطبيق غير متأكد من هذه الكلمات: قد تكون الكتابة صحيحة لكنها صعبة القراءة. انظروا إلى الدفتر واختاروا «صحيح» أو «خطأ» لكل كلمة.',
    'en': 'The app is not sure about these words. Look at the notebook and tap Right or Mistake.',
  },
  'appRead': {
    'fr': 'L\'app a lu :',
    'ar': 'قرأ التطبيق:',
    'en': 'The app read:',
  },
  'nothingRead': {'fr': '(rien)', 'ar': '(لا شيء)', 'en': '(nothing)'},
  'right': {'fr': 'Juste', 'ar': 'صحيح', 'en': 'Right'},
  'mistake': {'fr': 'Faute', 'ar': 'خطأ', 'en': 'Mistake'},
  'checkLeft': {
    'fr': '{n} mot(s) à vérifier',
    'ar': 'كلمات للتحقق: {n}',
    'en': '{n} word(s) to check',
  },
  'checkDone': {
    'fr': '{n} faute(s) dans la dictée',
    'ar': 'عدد الأخطاء: {n}',
    'en': '{n} mistake(s)',
  },
  'allGood': {
    'fr': 'L\'app a reconnu tous les mots : bravo !',
    'ar': 'تعرّف التطبيق على كل الكلمات: أحسنت!',
    'en': 'All words recognized: well done!',
  },
  'again': {
    'fr': 'Refaire la dictée',
    'ar': 'أعد الإملاء',
    'en': 'Do it again',
  },
  'recHint': {
    'fr': 'Lisez chaque phrase lentement et clairement, une seule fois, comme en classe. L\'app la répétera et laissera le temps d\'écrire. Les enregistrements restent sur ce téléphone.',
    'ar': 'اقرئي كل جملة ببطء ووضوح مرة واحدة، كما في القسم. سيعيدها التطبيق ويترك وقتًا للكتابة. تبقى التسجيلات على هذا الهاتف فقط.',
    'en': 'Read each sentence slowly and clearly, once. The recordings stay on this phone.',
  },
  'recStart': {'fr': 'Enregistrer', 'ar': 'تسجيل', 'en': 'Record'},
  'recStop': {'fr': 'Arrêter', 'ar': 'إيقاف', 'en': 'Stop'},
  'recDeleteAll': {
    'fr': 'Effacer mes enregistrements',
    'ar': 'حذف تسجيلاتي',
    'en': 'Delete my recordings',
  },
  'micDenied': {
    'fr': 'Le micro n\'est pas autorisé. Vous pouvez l\'autoriser dans les réglages du téléphone.',
    'ar': 'الميكروفون غير مسموح به. يمكنكم السماح به من إعدادات الهاتف.',
    'en': 'Microphone access was denied.',
  },
  'title': {'fr': 'Titre', 'ar': 'العنوان', 'en': 'Title'},
  'text': {
    'fr': 'Texte de la dictée',
    'ar': 'نص الإملاء',
    'en': 'Dictation text',
  },
  'focusField': {
    'fr': 'À vérifier en relisant (facultatif)',
    'ar': 'ما يجب مراجعته (اختياري)',
    'en': 'To check (optional)',
  },
  'save': {'fr': 'Enregistrer', 'ar': 'حفظ', 'en': 'Save'},
  'recordAfter': {
    'fr': 'Vous pourrez ensuite enregistrer votre voix, ou laisser l\'app lire le texte.',
    'ar': 'يمكنكم بعد ذلك تسجيل صوتكم، أو ترك التطبيق يقرأ النص.',
    'en': 'You can then record your voice, or let the app read it.',
  },
  'confirmDelete': {
    'fr': 'Supprimer cette dictée et ses enregistrements ?',
    'ar': 'حذف هذا الإملاء وتسجيلاته؟',
    'en': 'Delete this dictation and its recordings?',
  },
  'cancel': {'fr': 'Annuler', 'ar': 'إلغاء', 'en': 'Cancel'},
  'webNoRec': {
    'fr': 'L\'enregistrement de la voix se fait dans l\'app sur téléphone ou tablette.',
    'ar': 'تسجيل الصوت متاح في التطبيق على الهاتف أو اللوحة.',
    'en': 'Voice recording works in the phone or tablet app.',
  },
};

String _t(BuildContext context, String key, [Map<String, Object>? args]) {
  final lang = context.app.uiLang;
  var s = _txt[key]?[lang] ?? _txt[key]?['fr'] ?? key;
  args?.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

/// Langue des dictées d'une matière (français ou arabe), ou null.
String? dictationLangOf(SubjectRef s) {
  if (s.id.endsWith('-francais')) return 'fr';
  if (s.id.endsWith('-arabe')) return 'ar';
  return null;
}

/// Liste des dictées d'une matière.
class DictationListScreen extends StatefulWidget {
  final SubjectRef subject;
  final String lang;
  const DictationListScreen({
    super.key,
    required this.subject,
    required this.lang,
  });
  @override
  State<DictationListScreen> createState() => _DictationListScreenState();
}

class _DictationListScreenState extends State<DictationListScreen> {
  late Future<List<Dictation>> items = _load();

  Future<List<Dictation>> _load() async {
    final level = context.app.level;
    return (await DictationStore.all(widget.lang))
        .where((d) => d.custom || d.level == level)
        .toList();
  }

  void _reload() => setState(() => items = _load());

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(widget.subject.color);
    final dir = widget.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr;
    return Scaffold(
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        title: Text(
          _t(context, 'dictations'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ImageBackground(
        asset: subjectBackground(widget.subject),
        veil: 0.6,
        child: PageArea(
          maxWidth: 760,
          child: FutureBuilder<List<Dictation>>(
            future: items,
            builder: (context, snap) {
              final list = snap.data ?? [];
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  MascotBubble(
                    text: _t(context, 'hint'),
                    speakLang: context.app.uiLang,
                    pose: MascotPose.book,
                    mascotSize: 70,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final saved = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => DictationEditScreen(
                            lang: widget.lang,
                            level: context.app.level,
                          ),
                        ),
                      );
                      if (saved == true) _reload();
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: Text(
                      _t(context, 'add'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: const StadiumBorder(),
                      side: BorderSide(color: color, width: 2),
                      foregroundColor: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final d in list) ...[
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(kRadius),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DictationIntroScreen(
                                subject: widget.subject,
                                dictation: d,
                              ),
                            ),
                          );
                          _reload();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(kRadius),
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.hearing_rounded,
                                  color: color,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      d.title,
                                      textDirection: dir,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16.5,
                                      ),
                                    ),
                                    Text(
                                      [
                                        if (d.custom) _t(context, 'mine'),
                                        if (d.focus.isNotEmpty && !d.custom)
                                          d.focus,
                                        _t(context, 'words', {
                                          'n': d.wordCount,
                                        }),
                                      ].join(' · '),
                                      textDirection: dir,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Rythme de la dictée : temps laissé par mot pour écrire.
const _paceSeconds = {'slow': 2.8, 'normal': 2.0, 'fast': 1.4};

/// Avant de commencer : voix, rythme, mode d'écriture.
class DictationIntroScreen extends StatefulWidget {
  final SubjectRef subject;
  final Dictation dictation;
  const DictationIntroScreen({
    super.key,
    required this.subject,
    required this.dictation,
  });
  @override
  State<DictationIntroScreen> createState() => _DictationIntroScreenState();
}

class _DictationIntroScreenState extends State<DictationIntroScreen> {
  String pace = 'normal';
  bool typeInApp = false;
  bool parentVoice = false;
  bool showText = false;
  Set<int> recorded = {};

  Dictation get d => widget.dictation;
  bool get allRecorded =>
      recorded.length >= d.sentences.length && d.sentences.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _refresh();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => pace = p.getString('fanous_pace') ?? pace);
    });
  }

  Future<void> _refresh() async {
    final r = await DictationAudio.recorded(d.id);
    if (!mounted) return;
    setState(() {
      recorded = r;
      parentVoice = allRecorded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(widget.subject.color);
    final dir = d.isRtl ? TextDirection.rtl : TextDirection.ltr;
    return Scaffold(
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        title: Text(
          d.title,
          textDirection: dir,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (d.custom)
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'edit') {
                  final saved = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => DictationEditScreen(
                        lang: d.lang,
                        level: d.level,
                        existing: d,
                      ),
                    ),
                  );
                  if (saved == true && context.mounted) {
                    Navigator.of(context).pop();
                  }
                } else if (v == 'delete') {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      content: Text(_t(context, 'confirmDelete')),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: Text(_t(context, 'cancel')),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: Text(
                            _t(context, 'delete'),
                            style: const TextStyle(color: AppColors.bad),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await DictationStore.deleteCustom(d.id);
                    await DictationAudio.deleteRecordings(d.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(_t(context, 'edit'))),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(_t(context, 'delete')),
                ),
              ],
            ),
        ],
      ),
      body: ImageBackground(
        asset: subjectBackground(widget.subject),
        veil: 0.6,
        child: PageArea(
          maxWidth: 680,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              if (d.focus.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: cardDecoration(),
                  child: Text(
                    '${_t(context, 'focus')} ${d.focus}',
                    textDirection: dir,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (DictationAudio.canRecord) ...[
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: false,
                            icon: const Icon(Icons.record_voice_over_rounded),
                            label: Text(_t(context, 'appVoice')),
                          ),
                          ButtonSegment(
                            value: true,
                            enabled: allRecorded,
                            icon: const Icon(Icons.mic_rounded),
                            label: Text(_t(context, 'parentVoice')),
                          ),
                        ],
                        selected: {parentVoice},
                        onSelectionChanged: (v) =>
                            setState(() => parentVoice = v.first),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      _t(context, 'speed'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    SegmentedButton<String>(
                      segments: [
                        for (final p in ['slow', 'normal', 'fast'])
                          ButtonSegment(value: p, label: Text(_t(context, p))),
                      ],
                      selected: {pace},
                      onSelectionChanged: (v) {
                        setState(() => pace = v.first);
                        SharedPreferences.getInstance().then(
                          (p) => p.setString('fanous_pace', pace),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Material(
                      type: MaterialType.transparency,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          _t(context, 'typeInApp'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        value: typeInApp,
                        onChanged: (v) => setState(() => typeInApp = v),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: _t(context, 'start'),
                icon: Icons.play_arrow_rounded,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DictationPlayScreen(
                      subject: widget.subject,
                      dictation: d,
                      pace: pace,
                      typeInApp: typeInApp,
                      parentVoice: parentVoice && allRecorded,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextButton.icon(
                onPressed: () async {
                  if (!DictationAudio.canRecord) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(_t(context, 'webNoRec'))),
                    );
                    return;
                  }
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DictationRecordScreen(dictation: d),
                    ),
                  );
                  _refresh();
                },
                icon: Icon(Icons.mic_rounded, color: color),
                label: Text(
                  DictationAudio.canRecord && recorded.isNotEmpty
                      ? '${_t(context, 'record')} · ${recorded.length}/${d.sentences.length}'
                      : _t(context, 'record'),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => showText = !showText),
                icon: Icon(
                  showText
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: color,
                ),
                label: Text(_t(context, 'showText')),
              ),
              if (showText)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: cardDecoration(),
                  child: Text(
                    d.text,
                    textDirection: dir,
                    style: const TextStyle(fontSize: 17, height: 1.6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une étape de la dictée.
class _Step {
  final String? say; // texte lu par la voix de l'app
  final String? file; // enregistrement du parent
  final double wait; // secondes laissées pour écrire
  final int sentence; // -1 : tout le texte
  final String status; // clé du message affiché
  _Step({
    this.say,
    this.file,
    this.wait = 0,
    required this.sentence,
    required this.status,
  });
}

/// La dictée elle-même : lecture, répétitions et temps pour écrire.
class DictationPlayScreen extends StatefulWidget {
  final SubjectRef subject;
  final Dictation dictation;
  final String pace;
  final bool typeInApp;
  final bool parentVoice;
  const DictationPlayScreen({
    super.key,
    required this.subject,
    required this.dictation,
    required this.pace,
    required this.typeInApp,
    required this.parentVoice,
  });
  @override
  State<DictationPlayScreen> createState() => _DictationPlayScreenState();
}

class _DictationPlayScreenState extends State<DictationPlayScreen> {
  final audio = DictationAudio();
  final typed = TextEditingController();
  List<_Step> steps = [];
  int at = 0;
  int run = 0; // change à chaque pause, pour arrêter la boucle en cours
  bool paused = false;
  bool finished = false;
  double waitLeft = 0, waitTotal = 0;

  Dictation get d => widget.dictation;

  @override
  void initState() {
    super.initState();
    _build().then((_) => _play());
  }

  Future<void> _build() async {
    final per = _paceSeconds[widget.pace]! * (d.lang == 'ar' ? 1.2 : 1.0);
    final s = d.sentences;
    final out = <_Step>[];
    final files = <int, String>{};
    if (widget.parentVoice) {
      for (var i = 0; i < s.length; i++) {
        files[i] = await DictationAudio.recordingPath(d.id, i);
      }
    }
    // 1. Tout le texte une première fois.
    if (widget.parentVoice) {
      for (var i = 0; i < s.length; i++) {
        out.add(_Step(file: files[i], sentence: -1, status: 'listenAll'));
      }
    } else {
      out.add(_Step(say: d.text, sentence: -1, status: 'listenAll'));
    }
    // 2. Phrase par phrase.
    for (var i = 0; i < s.length; i++) {
      final n = words(s[i]).length;
      if (widget.parentVoice) {
        // La phrase du parent, deux fois, avec le temps d'écrire.
        out.add(_Step(file: files[i], sentence: i, status: 'listen'));
        out.add(_Step(file: files[i], sentence: i, status: 'listen'));
        out.add(_Step(wait: 1.5 + n * per, sentence: i, status: 'write'));
      } else {
        out.add(_Step(say: s[i], sentence: i, status: 'listen'));
        for (final g in splitGroups(s[i], d.lang)) {
          final gw = words(g).length;
          out.add(_Step(say: g, sentence: i, status: 'listen'));
          out.add(_Step(wait: 1.2 + gw * per, sentence: i, status: 'write'));
          out.add(_Step(say: g, sentence: i, status: 'listen'));
          out.add(
            _Step(wait: 0.8 + gw * per * 0.5, sentence: i, status: 'write'),
          );
        }
      }
    }
    // 3. Relecture finale, lente.
    if (widget.parentVoice) {
      for (var i = 0; i < s.length; i++) {
        out.add(_Step(file: files[i], sentence: -1, status: 'reread'));
        out.add(_Step(wait: 2, sentence: -1, status: 'reread'));
      }
    } else {
      for (final x in s) {
        out.add(_Step(say: x, sentence: -1, status: 'reread'));
        out.add(_Step(wait: 2, sentence: -1, status: 'reread'));
      }
    }
    steps = out;
  }

  Future<void> _play() async {
    final my = ++run;
    while (at < steps.length) {
      if (my != run || !mounted) return;
      final st = steps[at];
      setState(() {});
      if (st.say != null) {
        await audio.speak(st.say!, d.lang, rate: d.lang == 'ar' ? 0.36 : 0.4);
      } else if (st.file != null) {
        try {
          await audio.playFile(st.file!);
        } catch (_) {}
      } else if (st.wait > 0) {
        waitTotal = st.wait;
        waitLeft = st.wait;
        while (waitLeft > 0) {
          await Future.delayed(const Duration(milliseconds: 100));
          if (my != run || !mounted) return;
          setState(() => waitLeft -= 0.1);
        }
      }
      if (my != run || !mounted) return;
      at++;
    }
    if (mounted) setState(() => finished = true);
  }

  void _pause() {
    run++;
    audio.stop();
    setState(() => paused = true);
  }

  void _resume() {
    setState(() => paused = false);
    _play();
  }

  /// Revient au début du groupe de mots (ou de la phrase) en cours.
  void _repeat() {
    run++;
    audio.stop();
    var k = at;
    while (k > 0 && (steps[k].say == null && steps[k].file == null)) {
      k--;
    }
    setState(() {
      at = k;
      paused = false;
    });
    _play();
  }

  @override
  void dispose() {
    run++;
    audio.dispose();
    typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dir = d.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final st = at < steps.length ? steps[at] : null;
    final status = finished ? 'finished' : (st?.status ?? 'listen');
    final writing = st != null && st.wait > 0 && st.status == 'write';
    return Scaffold(
      body: ImageBackground(
        asset: subjectBackground(widget.subject),
        veil: 0.6,
        child: PageArea(
          maxWidth: 680,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 18, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 30),
                    ),
                    Expanded(
                      child: ProgressBar(
                        value: steps.isEmpty ? 0 : at / steps.length,
                        height: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                  children: [
                    Center(
                      child: Floating(
                        child: Mascot(
                          size: 120,
                          pose: writing ? MascotPose.book : MascotPose.lantern,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _t(context, status),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (st != null && st.sentence >= 0 && !finished)
                      Text(
                        _t(context, 'sentence', {
                          'i': st.sentence + 1,
                          'n': d.sentences.length,
                        }),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    const SizedBox(height: 12),
                    if (writing)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: waitTotal == 0 ? 0 : waitLeft / waitTotal,
                          minHeight: 10,
                          color: AppColors.primary,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    const SizedBox(height: 16),
                    if (!finished)
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              label: _t(context, 'repeat'),
                              onPressed: _repeat,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: PrimaryButton(
                              label: _t(context, paused ? 'resume' : 'pause'),
                              icon: paused
                                  ? Icons.play_arrow_rounded
                                  : Icons.pause_rounded,
                              onPressed: paused ? _resume : _pause,
                            ),
                          ),
                        ],
                      ),
                    if (widget.typeInApp) ...[
                      const SizedBox(height: 16),
                      Container(
                        decoration: cardDecoration(),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: typed,
                          textDirection: dir,
                          minLines: 6,
                          maxLines: 14,
                          autocorrect: false,
                          enableSuggestions: false,
                          style: const TextStyle(fontSize: 18, height: 1.5),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: _t(context, 'typeHere'),
                          ),
                        ),
                      ),
                    ],
                    if (finished) ...[
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: _t(context, 'correct'),
                        arrow: true,
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => DictationResultScreen(
                              subject: widget.subject,
                              dictation: d,
                              typed: widget.typeInApp ? typed.text : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Correction : le texte, et la comparaison si l'enfant a écrit dans l'app.
class DictationResultScreen extends StatelessWidget {
  final SubjectRef subject;
  final Dictation dictation;
  final String? typed;
  const DictationResultScreen({
    super.key,
    required this.subject,
    required this.dictation,
    this.typed,
  });

  @override
  Widget build(BuildContext context) {
    final d = dictation;
    final dir = d.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final marks = typed == null
        ? null
        : compareDictation(d.text, typed!, d.lang);
    final errors = marks?.where((m) => m.mark != WordMark.ok).length ?? 0;
    return Scaffold(
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        title: Text(
          _t(context, 'result'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ImageBackground(
        asset: subjectBackground(subject),
        veil: 0.6,
        child: PageArea(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              if (marks != null) ...[
                MascotBubble(
                  text: errors == 0
                      ? _t(context, 'errors0')
                      : _t(context, 'errors', {'n': errors}),
                  speakLang: context.app.uiLang,
                  pose: errors == 0 ? MascotPose.cheer : MascotPose.book,
                  mascotSize: 70,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: cardDecoration(),
                  child: Directionality(
                    textDirection: dir,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 8,
                      children: [for (final m in marks) _word(m)],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _t(context, 'legend'),
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 14),
              ] else ...[
                MascotBubble(
                  text: _t(context, 'paperCheck'),
                  speakLang: context.app.uiLang,
                  pose: MascotPose.book,
                  mascotSize: 70,
                ),
                const SizedBox(height: 12),
                if (PageReader.available && d.lang == 'fr') ...[
                  _PhotoButtons(subject: subject, dictation: d),
                  const SizedBox(height: 12),
                ],
              ],
              Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      d.title,
                      textDirection: dir,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      d.text,
                      textDirection: dir,
                      style: const TextStyle(fontSize: 18, height: 1.65),
                    ),
                    if (d.focus.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        '${_t(context, 'focus')} ${d.focus}',
                        textDirection: dir,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SecondaryButton(
                label: _t(context, 'again'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _word(MarkedWord m) {
    switch (m.mark) {
      case WordMark.ok:
        return Text(
          m.written,
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFF1E8E4E),
            fontWeight: FontWeight.w700,
          ),
        );
      case WordMark.wrong:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              m.written,
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.bad,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
            Text(
              m.expected,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ],
        );
      case WordMark.missing:
        return Text(
          m.expected,
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFFE08A00),
            fontWeight: FontWeight.w700,
          ),
        );
      case WordMark.extra:
        return Text(
          m.written,
          style: const TextStyle(
            fontSize: 18,
            color: AppColors.muted,
            decoration: TextDecoration.lineThrough,
          ),
        );
    }
  }
}

/// Le parent enregistre sa voix, phrase par phrase.
class DictationRecordScreen extends StatefulWidget {
  final Dictation dictation;
  const DictationRecordScreen({super.key, required this.dictation});
  @override
  State<DictationRecordScreen> createState() => _DictationRecordScreenState();
}

class _DictationRecordScreenState extends State<DictationRecordScreen> {
  final audio = DictationAudio();
  Set<int> done = {};
  int? recording;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final r = await DictationAudio.recorded(widget.dictation.id);
    if (mounted) setState(() => done = r);
  }

  @override
  void dispose() {
    if (recording != null) audio.stopRecording();
    audio.dispose();
    super.dispose();
  }

  Future<void> _toggle(int i) async {
    if (recording == i) {
      await audio.stopRecording();
      setState(() => recording = null);
      await _refresh();
      return;
    }
    if (recording != null) await audio.stopRecording();
    final ok = await audio.startRecording(widget.dictation.id, i);
    if (!ok) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_t(context, 'micDenied'))));
      }
      return;
    }
    setState(() => recording = i);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dictation;
    final dir = d.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final s = d.sentences;
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF6),
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        title: Text(
          _t(context, 'record'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: PageArea(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              _t(context, 'recHint'),
              style: const TextStyle(color: AppColors.muted, fontSize: 15),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < s.length; i++) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s[i],
                      textDirection: dir,
                      style: const TextStyle(fontSize: 17.5, height: 1.6),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: recording == i
                                ? AppColors.bad
                                : AppColors.primary,
                          ),
                          onPressed: () => _toggle(i),
                          icon: Icon(
                            recording == i
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                          ),
                          label: Text(
                            _t(
                              context,
                              recording == i ? 'recStop' : 'recStart',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (done.contains(i) && recording != i) ...[
                          IconButton(
                            onPressed: () async => audio.playFile(
                              await DictationAudio.recordingPath(d.id, i),
                            ),
                            icon: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: AppColors.primary,
                              size: 34,
                            ),
                          ),
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF1E8E4E),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (done.isNotEmpty)
              TextButton.icon(
                onPressed: () async {
                  await DictationAudio.deleteRecordings(d.id);
                  _refresh();
                },
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(_t(context, 'recDeleteAll')),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ajouter ou modifier un texte de dictée.
class DictationEditScreen extends StatefulWidget {
  final String lang;
  final String level;
  final Dictation? existing;
  const DictationEditScreen({
    super.key,
    required this.lang,
    required this.level,
    this.existing,
  });
  @override
  State<DictationEditScreen> createState() => _DictationEditScreenState();
}

class _DictationEditScreenState extends State<DictationEditScreen> {
  late final title = TextEditingController(text: widget.existing?.title ?? '');
  late final text = TextEditingController(text: widget.existing?.text ?? '');
  late final focus = TextEditingController(text: widget.existing?.focus ?? '');

  @override
  void dispose() {
    title.dispose();
    text.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dir = widget.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr;
    final ok = title.text.trim().isNotEmpty && text.text.trim().isNotEmpty;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF6),
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        title: Text(
          _t(context, 'add'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: PageArea(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: title,
              textDirection: dir,
              decoration: deco(_t(context, 'title')),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: text,
              textDirection: dir,
              minLines: 6,
              maxLines: 16,
              decoration: deco(_t(context, 'text')),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: focus,
              textDirection: dir,
              decoration: deco(_t(context, 'focusField')),
            ),
            const SizedBox(height: 8),
            Text(
              _t(context, 'recordAfter'),
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: _t(context, 'save'),
              onPressed: !ok
                  ? null
                  : () async {
                      final old = widget.existing;
                      final d = Dictation(
                        id:
                            old?.id ??
                            'perso-${DateTime.now().millisecondsSinceEpoch}',
                        level: widget.level,
                        lang: widget.lang,
                        title: title.text.trim(),
                        focus: focus.text.trim(),
                        text: text.text.trim(),
                        custom: true,
                      );
                      // Un texte modifié ne correspond plus aux enregistrements.
                      if (old != null && old.text != d.text) {
                        await DictationAudio.deleteRecordings(d.id);
                      }
                      await DictationStore.saveCustom(d);
                      if (context.mounted) Navigator.of(context).pop(true);
                    },
            ),
          ],
        ),
      ),
    );
  }
}

/// Boutons pour photographier la page et la faire lire par le téléphone.
class _PhotoButtons extends StatefulWidget {
  final SubjectRef subject;
  final Dictation dictation;
  const _PhotoButtons({required this.subject, required this.dictation});
  @override
  State<_PhotoButtons> createState() => _PhotoButtonsState();
}

class _PhotoButtonsState extends State<_PhotoButtons> {
  bool reading = false;

  Future<void> _go(bool camera) async {
    setState(() => reading = true);
    String? text;
    try {
      text = await PageReader.read(camera: camera);
    } catch (_) {
      text = '';
    }
    if (!mounted) return;
    setState(() => reading = false);
    if (text == null) return; // annulé
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t(context, 'photoFailed'))));
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PhotoCheckScreen(
          subject: widget.subject,
          dictation: widget.dictation,
          read: text!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (reading) {
      return Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 8),
          Text(_t(context, 'photoReading')),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _t(context, 'photoHint'),
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: _t(context, 'photo'),
            icon: Icons.photo_camera_rounded,
            onPressed: () => _go(true),
          ),
          TextButton.icon(
            onPressed: () => _go(false),
            icon: const Icon(Icons.photo_library_rounded),
            label: Text(_t(context, 'photoGallery')),
          ),
        ],
      ),
    );
  }
}

/// Correction de la photo : l'app compare les mots lus au texte, puis le parent
/// confirme chaque mot dont elle n'est pas sûre.
class PhotoCheckScreen extends StatefulWidget {
  final SubjectRef subject;
  final Dictation dictation;
  final String read;
  const PhotoCheckScreen({
    super.key,
    required this.subject,
    required this.dictation,
    required this.read,
  });
  @override
  State<PhotoCheckScreen> createState() => _PhotoCheckScreenState();
}

class _PhotoCheckScreenState extends State<PhotoCheckScreen> {
  late final List<MarkedWord> doubtful = compareDictation(
    widget.dictation.text,
    widget.read,
    widget.dictation.lang,
  ).where((m) => m.mark != WordMark.ok).toList();
  // null : pas encore vérifié ; true : faute ; false : juste.
  late final List<bool?> verdict = List.filled(doubtful.length, null);

  @override
  Widget build(BuildContext context) {
    final left = verdict.where((v) => v == null).length;
    final faults = verdict.where((v) => v == true).length;
    return Scaffold(
      appBar: AppBar(
        leading: const RoundBackButton(),
        leadingWidth: 64,
        title: Text(
          _t(context, 'checkTitle'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ImageBackground(
        asset: subjectBackground(widget.subject),
        veil: 0.6,
        child: PageArea(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              MascotBubble(
                text: doubtful.isEmpty
                    ? _t(context, 'allGood')
                    : left > 0
                    ? _t(context, 'checkLeft', {'n': left})
                    : _t(context, 'checkDone', {'n': faults}),
                speakLang: context.app.uiLang,
                pose: doubtful.isEmpty || (left == 0 && faults == 0)
                    ? MascotPose.cheer
                    : MascotPose.book,
                mascotSize: 70,
              ),
              const SizedBox(height: 10),
              if (doubtful.isNotEmpty)
                Text(
                  _t(context, 'checkHint'),
                  style: const TextStyle(color: AppColors.muted),
                ),
              const SizedBox(height: 10),
              for (var i = 0; i < doubtful.length; i++) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: cardDecoration().copyWith(
                    border: Border.all(
                      color: verdict[i] == null
                          ? const Color(0xFFE08A00)
                          : verdict[i]!
                          ? AppColors.bad
                          : const Color(0xFF1E8E4E),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        doubtful[i].expected.isEmpty
                            ? doubtful[i].written
                            : doubtful[i].expected,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${_t(context, 'appRead')} ${doubtful[i].written.isEmpty ? _t(context, 'nothingRead') : doubtful[i].written}',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: Text(_t(context, 'right')),
                              selected: verdict[i] == false,
                              selectedColor: const Color(0xFFCDEFD9),
                              onSelected: (_) =>
                                  setState(() => verdict[i] = false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: Text(_t(context, 'mistake')),
                              selected: verdict[i] == true,
                              selectedColor: const Color(0xFFF8D3D0),
                              onSelected: (_) =>
                                  setState(() => verdict[i] = true),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
