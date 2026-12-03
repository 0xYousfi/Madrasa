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
