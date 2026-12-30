import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Lit une photo de la page de l'enfant, sur le téléphone même :
/// la photo n'est envoyée nulle part. Écriture latine seulement (français).
class PageReader {
  static bool get available => !kIsWeb;

  /// Prend une photo (ou en choisit une) et renvoie le texte lu,
  /// ou null si l'enfant a annulé.
  static Future<String?> read({required bool camera}) async {
    final shot = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2400,
      imageQuality: 92,
    );
    if (shot == null) return null;
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(shot.path),
      );
      // Les mots coupés en fin de ligne (« mar- ché ») sont recollés.
      return result.text
          .replaceAll(RegExp(r'-\s*\n\s*'), '')
          .replaceAll('\n', ' ');
    } finally {
      await recognizer.close();
    }
  }
}
