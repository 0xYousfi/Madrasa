# Conception technique : profils et arbre

*Agent Architecte technique. Version 1, 2 décembre 2026. Part de `docs/conception/fonctionnel.md` et des décisions du porteur du projet (profils sur l'appareil, défi contre soi-même et en famille, trésors après l'arbre, un seul parcours).*

## 1. Le choix : tout sur l'appareil

Aucun serveur pour le prototype. Les profils, le code parent et la progression sont enregistrés sur l'appareil (`shared_preferences` : le stockage local du navigateur sur le web). Rien ne quitte le téléphone, il n'y a rien à déclarer, et l'appli marche hors ligne.

**Limite connue :** un profil n'existe que sur l'appareil où il a été créé, et vider les données du navigateur l'efface. Le compte parent en ligne (étape 4) lèvera cette limite.

## 2. Le modèle de données

| Donnée | Où | Contenu |
| --- | --- | --- |
| Profils | `profils.liste` | Liste de `{id, name, age, avatar}`. `age` : `petits` (3-5), `moyens` (6-7), `grands` (8-10). `avatar` : un dessin (chouette, abeille, chameau, tortue, poisson, palmier). |
| Profil actif | `profils.actif` | L'`id` de l'enfant qui joue. |
| Code parent | `parent.code` | 4 chiffres. En clair sur l'appareil pour le prototype : il protège des enfants, pas d'un adulte qui a l'appareil. |
| Progression | `p.<id>.progress.done`, `p.<id>.progress.last`, `p.<id>.progress.unlockAll`, `p.<id>.progress.dates` | Les étapes terminées de chaque enfant (et ses missions), avec la date de chacune. |

**Migration (rien ne se perd) :** au premier lancement de cette version, si une progression d'avant les profils existe (`progress.done`…), elle devient un premier profil nommé « Explorateur », et les anciennes clés sont rangées sous ce profil.

## 3. Les règles de l'arbre (`lib/models/tree_stats.dart`)

- Une **feuille** par leçon terminée, de la couleur de son univers.
- Une **fleur** par mission validée par le parent (clés `mission:<leçon>`).
- Un **fruit** par univers dont toutes les leçons écrites sont terminées.
- La **taille** suit le nombre de feuilles : graine (0), pousse (1-5), arbuste (6-14), jeune arbre (15-39), grand arbre (40 et plus).
- L'arbre ne dépend que de ce qui est fait : il ne perd jamais rien.

**Les missions (décisions du 10 décembre 2026, `lib/models/missions.dart`).** Le compteur « Mes bonnes actions » de la carte compte les missions **validées** par le parent : il ne fait que monter. Le parent est relancé, jamais l'enfant : quand au moins 5 missions attendent sa validation, ou que la plus ancienne attend depuis plus de 3 jours (date de la clé `mission-faite:<leçon>`), une pastille couleur miel s'affiche sur le cadenas de la carte et sur le bouton « Parents » de « Qui joue ? » ; l'espace parents s'ouvre sur le bandeau « n missions attendent votre validation ». Le parent valide une mission, une sélection, ou tout d'un coup (`ProgressStore.validateMissions`). La règle des 75 % pour ouvrir un niveau ne change pas. Aucun changement de format enregistré.

## 4. L'organisation du code

| Fichier | Rôle |
| --- | --- |
| `lib/models/profiles.dart` | `ProfileStore` : profils, profil actif, code parent, migration. |
| `lib/models/progress.dart` | `ProgressStore` : la progression du profil actif (`useProfile`), et celle d'un autre profil sans le charger (`doneOf`). |
| `lib/models/tree_stats.dart` | Calcul de l'arbre à partir de la progression. |
| `lib/screens/profiles_screen.dart` | « Qui joue ? » (premier écran, route `/`), et l'accueil du premier lancement. |
| `lib/screens/add_profile_screen.dart` | « Ajouter un enfant » (`/profil/nouveau`). |
| `lib/screens/parent_gate.dart` | La porte parentale : une multiplication, puis le code (créé la première fois). |
| `lib/screens/tree_screen.dart` | « Mon arbre » (`/arbre`). |
| `lib/widgets/avatar.dart`, `lib/widgets/growing_tree.dart` | Les dessins des avatars et de l'arbre. |

La carte du chemin passe de `/` à `/carte`. Toucher son dessin sur la carte ramène à « Qui joue ? ». Le bouton Parents passe par la porte parentale.

## 5. Les étapes

1. **Fait (2 décembre) :** profils sur l'appareil, migration, « Qui joue ? », « Ajouter un enfant », porte parentale, « Mon arbre », tests (`test/profiles_test.dart`).
2. **Fait (2 décembre) : missions par profil.** « Je l'ai faite » (clé `mission-faite:<leçon>`) et la validation du parent (`mission:<leçon>`, une fleur), enregistrés pour chaque enfant. Espace parent avec un onglet par enfant : missions à valider, feu vert, progression, renommer, recommencer, supprimer un profil.
3. **Fait (2 décembre) : le défi contre soi-même.** Chaque étape terminée est datée (`p.<id>.progress.dates`) ; « Mon arbre » affiche « +N feuilles cette semaine ». Le jardin de la famille additionne les feuilles de tous les enfants sur « Qui joue ? ».
4. **Compte parent en ligne (plus tard) :** connexion du parent, synchronisation entre appareils, avec un hébergement dans l'Union européenne. Options à comparer à ce moment-là : Supabase (région UE possible) ou Firebase (région UE possible). Les profils de l'appareil seront repris dans le compte.
5. **Les trésors**, une fois leurs noms validés par le comité.
6. **Fait (3 décembre) : le temps d'écran par jour** (`lib/models/screen_time.dart`). Le parent choisit une limite par enfant (sans limite, 10, 15, 20, 30 ou 45 minutes). Le temps compte toutes les 15 secondes, seulement quand un enfant joue, que l'appli est visible et hors de l'espace parents (clés `p.<id>.ecran.limite` et `p.<id>.ecran.jour`). À la limite, une pause douce couvre l'appli : « Changer d'enfant », ou un parent ajoute 15 minutes après la porte parentale. Chaque jour repart de zéro.

## La carte animée (3 décembre 2026)

Validé par le porteur du projet ; l'appli sera surtout utilisée sur téléphone.

- **Tout est dessiné dans le code** (`lib/widgets/journey_map.dart`) : pas de Lottie, Rive, GIF ni vidéo. Poids ajouté : quelques kilo-octets de code.
- **Ce qui bouge :** le halo de l'étape en cours ; la marche de l'avatar vers l'étape suivante après une leçon (le chemin se colore, puis le nouveau rond rebondit) ; trois nuages et un oiseau ; une pluie de feuilles et un bravo quand toutes les étapes d'un univers sur la carte sont finies.
- **Batterie et fluidité :** une seule horloge en boucle pour le décor, arrêtée après 40 s sans toucher l'écran et quand la carte est cachée (une leçon par-dessus). Le ciel est une couche à la taille de l'écran, isolée (`RepaintBoundary`), et non une image de toute la carte. Le chemin ne se redessine que s'il change.
- **Accessibilité :** avec « réduire les animations » activé sur le téléphone, rien ne bouge.
- Test : `test/journey_map_test.dart`.
- **Deuxième vague :**
  - `lib/widgets/sky.dart` : le ciel selon l'heure, les papillons et les lucioles ;
  - `lib/widgets/celebrations.dart` : les étoiles, le balancement et la feuille de fin de leçon ;
  - `GrowingTree(animated: true)` ;
  - le nombre de feuilles vues est enregistré sous `p.<id>.arbre.vu`.
  - Règles : même horloge pour le décor, vent de l'arbre arrêté après 30 s, rien ne bouge avec « réduire les animations ».
  - Test : `test/animations_test.dart`.

## Faire grandir le chemin (5 décembre 2026)

Le chemin doit pouvoir grandir pendant des années : des niveaux ajoutés au début (un prélude pour les 3-4 ans), au milieu ou à la fin, des étapes ajoutées dans un niveau, sans jamais faire perdre sa place à un enfant.

**Les règles**

1. **Des identifiants éternels.** Un niveau, une leçon, une pause-jeu, un épisode de la frise, une histoire du soir ont un identifiant (`graine`, `sira-khadija`, `graine-1`…). La progression est enregistrée avec ces identifiants, jamais avec une position. On ne les renomme jamais, on ne les réutilise jamais : `test/identifiants_publies.txt`.
2. **L'ordre vient de la place dans `assets/path.json`.** Les numéros (« Chapitre 3 ») se calculent ; ils peuvent changer, ce n'est pas grave.
3. **Ce qui a été ouvert ne se referme jamais.** Chaque profil retient les niveaux qu'il a ouverts lui-même (`progress.opened`), pas ceux que le parent a débloqués pour essayer (`journeyOf` dans `lib/models/journey.dart`).
4. **Un niveau ajouté derrière l'enfant est « à découvrir ».** Il est ouvert, mais il ne bloque rien, et l'en-tête continue de montrer le niveau de l'enfant (`LevelView.behind`). Un nouvel enfant, lui, le fait dans l'ordre.
5. **Une étape ajoutée sur un bout de chemin déjà parcouru reste ouverte**, sans bloquer : l'enfant continue là où il en était (`computeStepStates`).
6. **Un niveau ajouté à la fin** s'ouvre comme les autres, après le défi et le feu vert du niveau d'avant.

**Comment ajouter**

| Je veux ajouter… | Je touche | Je ne touche pas |
| --- | --- | --- |
| Une leçon | `assets/lessons/<id>.json`, `assets/lessons/index.json`, sa place dans `assets/path.json`, `test/identifiants_publies.txt` | le code |
| Un niveau (début, milieu, fin) | un bloc dans `assets/path.json` (avec son `chapter`), `test/identifiants_publies.txt` | le code |
| Un épisode de la frise, une histoire de Papi | `assets/frise.json`, `assets/histoires_soir.json` et son audio | le code |

Les tests `test/chemin_grandit_test.dart` jouent ces cas : un niveau ajouté au début, au milieu et à la fin, une étape ajoutée au début d'un niveau déjà commencé.

## La suite de l'architecture (proposée le 5 décembre 2026)

1. **Fait :** les règles du chemin, les identifiants éternels, les budgets de taille (`test/identifiants_test.dart`), les règles de maintenance de l'Architecte.
2. **Fait :** découper les fichiers trop longs. Plus aucun fichier de code ne dépasse 400 lignes.
3. **Fait :** le contenu en « pack » versionné, avec la liste de ses fichiers ; deux points d'entrée dans le code (le contenu, la progression).
4. Les médias sur un stockage avec CDN : **fait le 8 décembre 2026 pour les vidéos** (Cloudflare R2, bucket « media », dossier videos/, adresse publique r2.dev, envoi par `.github/workflows/r2.yml`). **Fait aussi pour les sons lourds** (histoires du soir et voix des questions : `medias/audio/`, dossier audio/ du bucket). Reste : un nom de domaine, et un dépôt allégé.
5. Le contenu téléchargé à distance : un nouveau niveau sans nouvelle version sur l'App Store.
6. Un compte parent facultatif pour sauvegarder et synchroniser, hébergé en Europe (proposé : Supabase), quand de vraies familles le demandent.

## Le découpage de la veillée et de la carte (5 décembre 2026)

Premier chantier de maintenance (règle 3 de l'Architecte : 400 lignes au plus par fichier). Le comportement ne change pas : seul le rangement change. Chaque écran reste **une seule bibliothèque Dart** (un seul `import` pour les autres écrans), découpée en parties (`part`) d'un seul sujet chacune.

| Avant | Après |
| --- | --- |
| `lib/screens/bedtime_screen.dart` (1 100 lignes) | `bedtime_screen.dart` (l'écran et le choix de la veillée, 170 lignes) et `bedtime/` : `histoire.dart` (Papi et les histoires bonus), `coran.dart` (le Coran du soir), `bilan.dart` (le petit bilan), `invocations.dart` (les invocations et Ayat al-Kursi), `bonne_nuit.dart` (la fin et le décor) |
| `lib/widgets/journey_map.dart` (970 lignes) | `journey_map.dart` (les imports, 20 lignes) et `map/` : `arrets.dart` (les arrêts et l'ouverture d'une étape), `carte.dart` (la carte animée), `morceaux.dart` (les petites bêtes, l'avatar, chaque arrêt), `bannieres.dart` (les bannières et les boutons), `dessins.dart` (le chemin, le halo, les feuilles) |

**Pour retrouver quelque chose :** un sujet, un fichier. Une règle (qui décide quoi) ne va jamais dans ces fichiers d'écran : elle va dans `lib/models/`, avec son test.

**Suite du découpage (7 décembre 2026).** Les six derniers fichiers trop longs sont découpés de la même façon : plus aucun fichier de code ne dépasse 400 lignes, et le test n'en tolère plus aucun.

| Écran | Parties |
| --- | --- |
| `parents_screen.dart` | `parents/cartes.dart` (temps d'écran, niveaux, trésors), `parents/missions.dart` (missions à valider : une, une sélection ou toutes), `parents/progression.dart` (univers, dernière étape, famille) |
| `home_screen.dart` | `home/progression.dart` (le chapitre, Papi raconte), `home/navigation.dart` (la barre du bas) |
| `universe_map_screen.dart` (la bibliothèque) | `library/univers.dart` (la carte d'un univers) |
| `games/catch_game_screen.dart`, `cube_game_screen.dart`, `maze_game_screen.dart` | `catch_game/dessins.dart`, `cube_game/dessins.dart`, `maze_game/dessins.dart` (les dessins de chaque jeu) |

## Le pack de contenu (7 décembre 2026)

Étape 3 de l'architecture. Rien ne change pour l'enfant : on prépare le jour où le contenu sera servi à distance, et où les vidéos quitteront git.

**Deux points d'entrée, et seulement deux**

| Quoi | Le point d'entrée | Ce qu'il cache |
| --- | --- | --- |
| Le contenu (leçons, chemin, frise, histoires, veillée, Coran, audio, vidéos) | `Contenu` (`lib/content/contenu.dart`) | d'où vient le fichier : aujourd'hui les fichiers embarqués (`SourceEmbarquee`), demain un pack téléchargé et gardé en cache |
| La progression de l'enfant | `ProgressStore` (`lib/models/progress.dart`) | où elle est enregistrée : aujourd'hui sur l'appareil, demain aussi dans le compte parent |

Aucun écran, aucun modèle ne lit plus `rootBundle` ni `AssetSource` directement : tout passe par `Contenu.texte`, `Contenu.octets`, `Contenu.audio` et `Contenu.media`. L'adresse des vidéos est écrite **une seule fois** (`Contenu.baseMedias`) : le jour du passage au CDN, c'est la seule ligne à changer.

**Le manifeste (`assets/contenu.json`)**

- Il donne la **version** du contenu, son **schéma** (1) et la liste de **tous ses fichiers** (chemin, taille, empreinte) : 279 fichiers, 22,7 Mo aujourd'hui.
- Il est fabriqué par `python3 tools/contenu.py` ; GitHub Actions le refabrique avant chaque construction, avec le numéro du commit comme version.
- `test/contenu_test.dart` vérifie qu'il est complet, que chaque fichier existe avec sa taille, et que tout est déclaré dans `pubspec.yaml`.

**La suite (étape 4) :** les vidéos et les voix sur un stockage avec CDN ; la source « pack téléchargé » qui lit le même manifeste, ne télécharge que les fichiers dont l'empreinte a changé, et garde la version embarquée en secours hors ligne.
