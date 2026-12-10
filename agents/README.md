# Les agents de l'équipe

> **Avant tout travail :** lire `docs/decisions.md` (décisions du porteur du projet, qui priment sur les instructions des agents).

Quatre agents préparent chaque leçon. Aucun ne publie : le **comité religieux** humain relit et valide toujours en dernier.

```
Scénario  →  Sources  →  Pédagogue  →  Réalisateur  →  Comité
 écrit       vérifie       vérifie        met en         valide
 la leçon    chaque        comment        scène
             phrase        on apprend
```

| Agent | Fichier | Rôle | Ce qu'il produit |
| --- | --- | --- | --- |
| Scénario | `agents/scenario.md` | Écrire une leçon vivante, créative dans le cadre et fidèle dans le fond | `assets/lessons/<id>.json`, fiche `docs/relecture/<id>.md` |
| Sources | `agents/sources.md` | Classer chaque phrase : fond sourcé, cadre ou sans source. Bloquer dans le doute | `docs/verification/<id>.md` |
| Pédagogue | `agents/pedagogue.md` | Noter la leçon sur 20 (18 minimum), appliquer les critères éliminatoires | `docs/revue-pedagogique/<id>.md` |
| Réalisateur | `agents/realisateur.md` | Découper la leçon en plans, sons et silences, sans aucun visage | `docs/storyboards/<id>.md` |

**La boucle :** si l'agent Sources ou le Pédagogue demande une correction, l'agent Scénario corrige, puis la leçon repasse par Sources. Le Réalisateur ne commence que quand le texte est fixé.

**La règle commune : créatif dans le cadre, fidèle dans le fond.** Le cadre (la situation d'aujourd'hui, la voix du narrateur, le rythme, les questions, la mise en scène) est libre. Le fond (les faits, les paroles, les gestes, les émotions des prophètes et des compagnons) ne vient que des sources fiables : le Coran avec le tafsir d'as-Sa'di, les recueils de hadiths reconnus, la Sira d'Ibn Hicham et *Le Nectar cacheté*.

## Les agents de la structure de l'appli

Deux agents s'occupent de l'appli elle-même (écrans, comptes, progression), pas des leçons.

| Agent | Fichier | Rôle | Ce qu'il produit |
| --- | --- | --- | --- |
| Designer fonctionnel | `agents/designer-fonctionnel.md` | Écrans, parcours, profils, motivation (arbre, badges, défis), d'après le marché et l'intérêt de l'enfant | `docs/conception/fonctionnel.md` |
| Architecte technique | `agents/architecte.md` | Modèle de données, organisation du code, comptes et serveur, découpage en étapes | `docs/conception/technique.md` |

Le Designer passe d'abord, l'Architecte part de son document. Le porteur du projet tranche les décisions qu'ils listent.

## L'agent des jeux de l'esprit

Les leçons forment le cœur de l'enfant ; les jeux de l'esprit entraînent sa mémoire, son attention, sa logique, son contrôle de soi et le sens des nombres.

| Agent | Fichier | Rôle | Ce qu'il produit |
| --- | --- | --- | --- |
| Concepteur de jeux | `agents/concepteur-jeux.md` | Concevoir des jeux courts qui entraînent une compétence (fonctions exécutives), avec des niveaux qui s'adaptent à l'enfant | `docs/jeux/<id>.md`, tableau `docs/jeux/programme.md` |

La chaîne : **Concepteur de jeux → Pédagogue** (grille de la charte, sans les critères religieux) **→ Designer fonctionnel** (place du jeu dans l'appli) **→ Architecte** (construction) **→ porteur du projet**.

## L'agent de la langue arabe

| Agent | Fichier | Rôle | Ce qu'il produit |
| --- | --- | --- | --- |
| Enseignant d'arabe | `agents/enseignant-arabe.md` | Tenir le programme d'arabe (lettres, sons, signes, mots, révision), écrire les ateliers, donner à Scénario la fiche d'arabe de chaque leçon | `docs/arabe/programme.md`, `docs/arabe/fiches/<id>.md`, `assets/ateliers/<id>.json` |

La chaîne d'une leçon d'arabe : **Enseignant d'arabe → Scénario → Sources → Pédagogue → Réalisateur → Comité**. Les ateliers : **Enseignant d'arabe → Concepteur de jeux → Pédagogue**.

## L'agent du design pour enfants

| Agent | Fichier | Rôle | Ce qu'il produit |
| --- | --- | --- | --- |
| Designer d'applis pour enfants et de jeux | `agents/designer-enfant.md` | Rendre chaque écran simple, beau et vivant sur le téléphone : moins chargé, plus animé, des récompenses qu'on a envie de collectionner | Revue écran par écran (captures sur 390 × 844), maquettes, puis vérification après construction |
