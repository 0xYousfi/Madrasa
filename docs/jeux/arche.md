# Deux par deux (`arche`) — jeu pilote tiré d'un récit

*Agent Concepteur de jeux, relu par le Pédagogue et le Designer enfant, 30 décembre 2026. Décision du
propriétaire : quelques récits passent d'une vidéo à un jeu ; Nouh est le pilote ; tout est gratuit (dessiné et
animé dans le code, aucune image payée).*

**Récit** : Nouh et l'arche (`coran-nouh-arche`). **Verset** affiché à l'intro, Hamidullah mot pour mot (début du
verset) : « Charge [dans l’arche] un couple de chaque espèce… » (Coran, 11:40).

**Ce que l'enfant fait** : il joue avec **son arche en bois** (ses jouets, sur le tapis de sa chambre). Il fait monter
les animaux **deux par deux** : il touche ou glisse un animal sur l'arche, l'animal attend à la porte avec un halo
doré, puis l'enfant trouve son pareil ; le couple monte sur le pont. Aux niveaux 4 et 5, l'arche doit **rester
droite** : l'enfant glisse le second animal à gauche ou à droite, un niveau à bulle montre si elle penche.

**Ce qu'il travaille** : trier et apparier (niveaux 1 à 3), compter les couples (aussi en chiffres arabes),
puis l'équilibre et la planification (niveaux 4 et 5).

| Niveau | Espèces | Équilibre | Erreurs permises pour gagner |
| --- | --- | --- | --- |
| 1 | 2 (mouton, canard) | non | 4 |
| 2 | 3 (+ lapin) | non | 4 |
| 3 | 4 (+ chameau) | non | 3 |
| 4 | 5 (+ éléphant) | oui | 3 |
| 5 | 6 (+ girafe) | oui | 2 |

Équilibre : poids lapin 1, canard 1, mouton 2, chameau 3, girafe 3, éléphant 4 (le couple pèse le double). L'arche
refuse un couple quand un côté porterait plus de 8 de plus que l'autre ; en mettant toujours un couple du côté le
plus léger, on ne dépasse jamais 8 : chaque partie a une solution (vérifié par `test/arche_test.dart`).

**Les règles respectées** :
- Nouh n'est **jamais** montré ; ni la pluie, ni l'eau qui monte, ni personne qui se noie : on joue avec une arche
  en bois à la maison. Le jeu ne dit pas « voici les animaux de l'arche » (aucune liste n'est sourcée).
- Aucune vie perdue, pas de chronomètre : un mauvais animal revient doucement à sa place, avec une phrase d'aide.
  Tous les couples montent toujours ; on « gagne » si on a fait peu d'erreurs.
- Gestes simples (toucher, glisser), grandes cibles (jusqu'à 92 points), écran large géré (le pré à gauche, l'arche
  à droite) : prêt pour la **projection tactile** sur une table ou un mur.
- **Dans la vraie vie** : à la fin, « range tes jouets deux par deux, avec Papa ou Maman ».

**Code** : `lib/screens/games/ark_game_screen.dart` (+ `ark_game/dessins.dart`, `ark_game/animaux.dart`), route
`/jeux/arche`, dans la salle de jeux (pas encore sur le chemin). Tests : `test/arche_test.dart`.

**À faire ensuite** (si le pilote plaît) : une voix pour la consigne (les 3-5 ans ne lisent pas), la mission
« vraie vie » à valider par le parent dans les missions, la place du jeu sur le chemin (après la leçon de Nouh),
et, si le rendu dessiné paraît trop simple, un décor au rendu 3D (≈ 1,50 $) à comparer.

**À mesurer sur le pilote** (Pédagogue) : parties terminées, erreurs par niveau, abandons, touchers manqués,
fluidité sur un téléphone d'entrée de gamme et sur le site ; l'enfant redit-il la phrase de la leçon le lendemain ?
