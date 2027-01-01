# Ajouter des leçons dans Fanoosi

Tout le contenu est dans `assets/content/`, en fichiers JSON. On n'a pas besoin de toucher au code pour ajouter une leçon.

## Organisation

- `assets/content/index.json` : les niveaux (CP, CE1…, CM2, 2e année du collège) et leurs matières. Chaque matière pointe vers un fichier, par exemple `cm2/francais.json`, et indique la langue de son contenu (`ar`, `fr` ou `en`).
- Un fichier par matière et par niveau : `cp/arabe.json`, `cm2/maths.json`, etc. Un fichier sans leçon affiche « Bientôt » dans l'app.
- Pour ouvrir un niveau encore fermé (CE1, CE2, CM1), passer `"available": true` et lui ajouter des matières.

## Format d'un fichier de matière

```json
{
  "domains": [{"id": "grammaire", "title": "Grammaire"}],
  "lessons": [
    {
      "id": "fr-sujet",
      "domain": "grammaire",
      "title": "Le sujet du verbe",
      "summary": "Le rappel de cours, affiché avant la série.",
      "sample": false,
      "exercises": [ ... ],
      "cards": [{"front": "Question", "back": "Réponse"}]
    }
  ]
}
```

- `id` : unique dans toute l'app (il sert à garder la progression).
- `summary` : le rappel de leçon (les retours à la ligne s'écrivent `\n`).
- `cards` : les cartes de révision (onglet Réviser).
- `sample: true` affiche l'étiquette « Exemple » (contenu provisoire).
- Une série prend au plus 10 exercices de la leçon.

## Les 5 types d'exercices

Chaque exercice a `type`, `prompt` (la consigne lue par la mascotte) et `explain` (l'explication montrée après une erreur).

| type | champs | exemple |
|---|---|---|
| `qcm` | `options`, `answer` (numéro de la bonne réponse, à partir de 0), `text` facultatif | `{"type":"qcm","prompt":"1 kg = ?","options":["1 000 g","100 g"],"answer":0}` |
| `tf` | `text` (la phrase), `answer` : `true` ou `false` | `{"type":"tf","text":"Steam is a gas.","answer":true}` |
| `fill` | `text` avec `___` pour chaque trou, `answers` (une par trou), `choices` (étiquettes en plus) | `{"type":"fill","text":"Regarde ___ nuages !","answers":["ces"],"choices":["ses"]}` |
| `order` | `items` dans le bon ordre (l'app les mélange) | `{"type":"order","items":["Évaporation","Nuages","Pluie"]}` |
| `match` | `pairs` : liste de paires à associer (pas deux fois le même texte à droite) | `{"type":"match","pairs":[["chanter","chanté"],["finir","fini"]]}` |

Les options d'un QCM sont mélangées à l'affichage : on peut toujours mettre la bonne réponse en premier.

## Vérifier

`flutter test` charge tous les fichiers et signale une leçon mal formée (trou sans réponse, bonne réponse hors liste, domaine inconnu…).

## Bibliothèque (documents à imprimer)

La bibliothèque montre les fiches de leçons (le `summary` de chaque leçon) et une liste de PDF à imprimer décrite dans `assets/content/library.json` :

```json
{"docs": [
  {"subject": "cm2-francais", "kind": "exam", "title": "Contrôle 2 : entraînement", "url": "https://…/controle2.pdf", "size": "8 Mo"}
]}
```

`kind` : `lessons` (rappels de cours), `exercises`, `exam` (exemples d'examens) ou `corrections`. Les PDF ne sont pas dans l'app : ils s'ouvrent depuis leur adresse (téléchargés à la demande), pour garder l'app légère.

## Dictées

`assets/content/dictees.json` contient les dictées prêtes à l'emploi (`id`, `level`, `lang` : fr ou ar, `title`, `focus` : ce que l'enfant vérifie en relisant, `text`). Les textes arabes sont entièrement vocalisés. L'app découpe le texte en phrases puis en petits groupes de mots, les lit deux fois chacun avec le temps d'écrire, puis relit tout le texte. Les parents peuvent ajouter leurs propres textes et enregistrer leur voix phrase par phrase : textes et enregistrements restent sur l'appareil.

## Résumés de cours (bibliothèque)

`library.json` → `sheets` : chaque résumé pointe vers un fichier texte de `assets/content/sheets/`. Format : `# Titre`, `## Sous-titre`, `> encadré à retenir`, `- élément de liste`, `| tableau | en | colonnes |`, `=> étape 1 → étape 2`, `! svt/fichier.webp | description` (un schéma rangé dans `assets/images/`), et `**gras**`.

### Photo de la page (dictées en français)

Après une dictée sur le cahier, l'enfant peut photographier sa page. Le téléphone lit l'écriture lui-même (ML Kit, écriture latine, la photo n'est envoyée nulle part), puis l'app compare au texte. Les mots dont elle n'est pas sûre sont montrés au parent, qui touche « Juste » ou « Faute » pour chacun.

Pour iPhone, deux réglages se font dans Xcode avant de publier : ajouter `-ObjC` et `-all_load` dans Other Linker Flags, et ajouter `LatinOCRResources.bundle` au projet (voir le README du paquet google_mlkit_text_recognition). Sur Android, il n'y a rien à faire.
