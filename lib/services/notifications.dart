import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Notifications avec Firebase Cloud Messaging.
///
/// Les messages s'envoient depuis la console Firebase (Messaging), vers des
/// « sujets » auxquels l'app abonne l'appareil quand un parent active les
/// rappels :
///   - `rappels` : tous les appareils ;
///   - `niveau_cm2`, `niveau_cp`… : selon le niveau choisi ;
///   - `langue_ar`, `langue_fr`, `langue_en` : selon la langue de l'app.
///
/// Tant que les fichiers de configuration Firebase (google-services.json pour
/// Android, GoogleService-Info.plist pour iOS) ne sont pas dans le projet,
/// tout ceci est désactivé sans gêner le reste de l'app.
class Notifications {
  static bool _ready = false;
  static bool get available => _ready;

  static Future<void> init() async {
    if (kIsWeb) return; // la version web d'essai n'a pas de notifications
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(_onBackground);
      _ready = true;
    } catch (e) {
      debugPrint('Firebase non configuré : notifications désactivées ($e)');
    }
  }

  /// Demande l'autorisation puis abonne l'appareil aux sujets.
  /// Renvoie false si Firebase n'est pas prêt ou si l'autorisation est refusée.
  static Future<bool> enable({
    required String level,
    required String lang,
  }) async {
    if (!_ready) return false;
    final m = FirebaseMessaging.instance;
    final s = await m.requestPermission(alert: true, badge: true, sound: true);
    if (s.authorizationStatus == AuthorizationStatus.denied) return false;
    await m.subscribeToTopic('rappels');
    await _setTopics(level: level, lang: lang);
    return true;
  }

  static Future<void> disable() async {
    if (!_ready) return;
    final m = FirebaseMessaging.instance;
    for (final t in ['rappels', ..._levelTopics, ..._langTopics]) {
      await m.unsubscribeFromTopic(t);
    }
  }

  /// À appeler quand le niveau ou la langue changent, si les rappels sont actifs.
  static Future<void> _setTopics({
    required String level,
    required String lang,
  }) async {
    final m = FirebaseMessaging.instance;
    for (final t in _levelTopics) {
      t == 'niveau_$level'
          ? await m.subscribeToTopic(t)
          : await m.unsubscribeFromTopic(t);
    }
    for (final t in _langTopics) {
      t == 'langue_$lang'
          ? await m.subscribeToTopic(t)
          : await m.unsubscribeFromTopic(t);
    }
  }

  static Future<void> refresh({
    required String level,
    required String lang,
  }) async {
    if (_ready) await _setTopics(level: level, lang: lang);
  }

  static const _levelTopics = [
    'niveau_cp',
    'niveau_ce1',
    'niveau_ce2',
    'niveau_cm1',
    'niveau_cm2',
    'niveau_2ac',
  ];
  static const _langTopics = ['langue_ar', 'langue_fr', 'langue_en'];
}

@pragma('vm:entry-point')
Future<void> _onBackground(RemoteMessage message) async {
  // Le système affiche lui-même la notification ; rien d'autre à faire.
}
