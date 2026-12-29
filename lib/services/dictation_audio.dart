import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// La voix de la dictée : celle d'un parent enregistrée phrase par phrase,
/// ou celle de l'appareil. Les enregistrements restent sur le téléphone :
/// ils ne sont jamais envoyés ailleurs.
class DictationAudio {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();
  Completer<void>? _speaking;

  /// Les enregistrements ne sont proposés que sur téléphone et tablette.
  static bool get canRecord => !kIsWeb;

  DictationAudio() {
    _tts.setCompletionHandler(_done);
    _tts.setCancelHandler(_done);
    _tts.setErrorHandler((_) => _done());
  }

  void _done() {
    final c = _speaking;
    if (c != null && !c.isCompleted) c.complete();
  }

  static Future<Directory> _dir(String dictationId) async {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory('${base.path}/dictees/$dictationId');
    if (!d.existsSync()) d.createSync(recursive: true);
    return d;
  }

  static Future<String> recordingPath(String dictationId, int sentence) async =>
      '${(await _dir(dictationId)).path}/$sentence.m4a';

  /// Nombre de phrases déjà enregistrées par le parent.
  static Future<Set<int>> recorded(String dictationId) async {
    if (!canRecord) return {};
    try {
      final d = await _dir(dictationId);
      return {
        for (final f in d.listSync())
          if (f.path.endsWith('.m4a'))
            int.tryParse(f.uri.pathSegments.last.split('.').first) ?? -1,
      }..remove(-1);
    } catch (_) {
      return {};
    }
  }

  static Future<void> deleteRecordings(String dictationId) async {
    if (!canRecord) return;
    try {
      final d = await _dir(dictationId);
      if (d.existsSync()) d.deleteSync(recursive: true);
    } catch (_) {}
  }

  Future<bool> startRecording(String dictationId, int sentence) async {
    if (!await _recorder.hasPermission()) return false;
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: await recordingPath(dictationId, sentence),
    );
    return true;
  }

  Future<void> stopRecording() => _recorder.stop();

  /// Lit un enregistrement et attend la fin.
  Future<void> playFile(String path) async {
    final done = Completer<void>();
    final sub = _player.onPlayerComplete.listen((_) {
      if (!done.isCompleted) done.complete();
    });
    await _player.play(DeviceFileSource(path));
    await done.future;
    await sub.cancel();
  }

  /// Lit un texte avec la voix de l'appareil, lentement, et attend la fin.
  Future<void> speak(String text, String lang, {double rate = 0.38}) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(lang == 'ar' ? 'ar-SA' : 'fr-FR');
      await _tts.setSpeechRate(rate);
      _speaking = Completer<void>();
      await _tts.speak(text);
      // Sécurité : on n'attend jamais plus longtemps que le texte ne dure.
      await _speaking!.future.timeout(
        Duration(seconds: 3 + text.length ~/ 6),
        onTimeout: () {},
      );
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
      await _player.stop();
    } catch (_) {}
    _done();
  }

  Future<void> dispose() async {
    await stop();
    await _player.dispose();
    await _recorder.dispose();
  }
}
