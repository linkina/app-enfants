# Notifications avec Firebase

Le code est prêt (`lib/services/notifications.dart`). Il reste à créer le projet Firebase de Fanoosi et à ajouter deux fichiers. Tant qu'ils manquent, l'app marche normalement, sans notifications.

Fanoosi a son propre projet Firebase : on ne touche pas aux projets des autres apps.

## 1. Créer le projet
Console Firebase → « Ajouter un projet » → nom : Fanoosi. Google Analytics : facultatif.

## 2. Ajouter l'app Android
Icône Android → nom du package : `com.preprodlab.fanous` → télécharger `google-services.json` → le mettre dans `android/app/`.

## 3. Ajouter l'app iOS
Icône Apple → Bundle ID : `com.preprodlab.fanous` → télécharger `GoogleService-Info.plist` → le mettre dans `ios/Runner/` (et l'ajouter au projet dans Xcode).
Pour iOS, il faut aussi un compte Apple Developer : créer une clé APNs (Certificates, Identifiers & Profiles → Keys) puis l'envoyer dans Firebase (Paramètres du projet → Cloud Messaging → Apple). Dans Xcode, activer « Push Notifications » et « Background Modes → Remote notifications ».

## 4. Envoyer des notifications
Console Firebase → Messaging → « Nouvelle campagne » → Notifications → cible : « Sujet ». Sujets disponibles :
- `rappels` : tous les appareils dont un parent a activé les rappels ;
- `niveau_cp`, `niveau_cm2`… : selon le niveau ;
- `langue_ar`, `langue_fr`, `langue_en` : selon la langue de l'app.

Une campagne peut se répéter chaque jour (par exemple à 17 h) : c'est le rappel quotidien.

Les rappels s'activent dans l'app : Profil → Espace parents → Rappels quotidiens.
