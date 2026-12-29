# Mettre la webapp de Fanoosi en ligne (Firebase Hosting)

La webapp utilise le même projet Firebase que les notifications : le projet
« Fanoosi », séparé des autres apps. Une fois les étapes faites, chaque mise à
jour de `main` met la webapp en ligne toute seule (fichier
`.github/workflows/web.yml`).

1. **Créer le projet** : console.firebase.google.com → « Ajouter un projet » →
   nom : Fanoosi. Noter son **identifiant de projet** (sous le nom, par exemple
   `fanoosi-1a2b3`).
2. **Activer Hosting** : dans le projet, menu Build → Hosting → « Commencer ».
   On peut passer les étapes de la ligne de commande.
3. **Créer une clé pour GitHub** : roue crantée → Paramètres du projet →
   Comptes de service → « Générer une nouvelle clé privée ». Un fichier JSON se
   télécharge. Il donne accès au projet : ne l'envoyer à personne.
4. **Donner la clé à GitHub** : dépôt app-enfants → Settings → Secrets and
   variables → Actions.
   - Onglet **Secrets** → New repository secret → nom
     `FIREBASE_SERVICE_ACCOUNT`, valeur : tout le contenu du fichier JSON.
   - Onglet **Variables** → New repository variable → nom
     `FIREBASE_PROJECT_ID`, valeur : l'identifiant de l'étape 1.
5. **Lancer la mise en ligne** : onglet Actions → « Webapp » → Run workflow.
   L'adresse sera `https://<identifiant>.web.app`.

On peut ensuite relier un sous-domaine (par exemple fanoosi.preprodlab.com)
dans Hosting → « Ajouter un domaine personnalisé ».
