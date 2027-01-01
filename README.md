# Fanoosi (فانوسي)

Application Android et iOS (Flutter) d'apprentissage pour les enfants du CP au CM2. Première version : CP (structure prête, leçons à venir) et CM2 (leçons du contrôle continu n°2). La 2e année du collège est ouverte avec les SVT.

Layth, un petit lion à la lanterne, accompagne l'enfant : sa lanterne brille plus fort chaque jour où il apprend.

## Ce que fait l'app

- Premier lancement : langue de l'app (arabe, français, anglais), histoire de Layth, prénom, garçon ou fille, niveau, personnage, puis compte adulte (à brancher plus tard).
- Visite guidée de l'accueil.
- Accueil : prénom et niveau, série de jours (lanterne), pièces et XP, défi du jour, grille des matières.
- Matière : onglets Jouer / Réviser, filtres par domaine, leçons avec étoiles et cadenas, rappel de cours avant la série.
- Séries de 10 exercices au plus : QCM, vrai/faux, texte à trous, ranger dans l'ordre, associer. Lecture à voix haute, correction et explication.
- Révision par cartes à retourner.
- Fin de série (score, XP, temps, étoiles), célébration de la lanterne, badges par catégories, défis du jour.
- Profil (avatar, statistiques, langue) et espace parents protégé (suivi de la semaine, par matière, changement de niveau).
- Bibliothèque : fiches de leçons par matière et documents à imprimer (PDF téléchargés à la demande).
- Rappels par notifications Firebase, activés par un parent (voir [docs/FIREBASE.md](docs/FIREBASE.md)).
- La progression est enregistrée sur l'appareil.

## Contenu

Voir [docs/CONTENU.md](docs/CONTENU.md) pour ajouter des leçons.

## Lancer

```bash
flutter pub get
flutter run            # sur un téléphone ou un émulateur
flutter test           # vérifie le contenu et les écrans
flutter build web --no-web-resources-cdn   # version web d'essai
```

Police : Baloo Bhaijaan 2 (licence SIL OFL, `assets/fonts/OFL.txt`).
