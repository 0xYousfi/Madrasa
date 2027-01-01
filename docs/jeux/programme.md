# Les jeux de l'esprit : programme

*Agent Concepteur de jeux, 3 décembre 2026. Instructions : `agents/concepteur-jeux.md`.*

**Pourquoi.** Les leçons forment le cœur de l'enfant ; il manquait de quoi exercer son esprit : la mémoire, l'attention, la logique, le contrôle de soi et les nombres. Ces capacités (les « fonctions exécutives ») se développent beaucoup entre 3 et 10 ans, et s'entraînent par des jeux courts, réguliers, dont la difficulté monte (Diamond, 2013 ; Diamond et Lee, 2011).

## Les compétences et leurs jeux

| Compétence | Jeu | Statut |
| --- | --- | --- |
| Mémoire de travail | **Les paires** : retourner les cartes et retrouver les paires | **Construit** (`docs/jeux/paires.md`) |
| Contrôle de soi | **Attrape les dattes** : toucher les dattes qui tombent, pas les cailloux | **Construit** (`docs/jeux/dattes.md`) |
| Nombres et vision dans l'espace (3D) | **La tour de cubes** : compter les cubes, même cachés, en tournant la tour ; chiffres arabes | **Construit** (`docs/jeux/cubes.md`) |
| Rotation mentale (3D) | **Le cube des formes** : quelle face sera devant après les quarts de tour ? lettres arabes | **Construit** (`docs/jeux/cube.md`) |
| Logique et planification (3D) | **Le labyrinthe en relief** : la datte glisse jusqu'au mur, la mener au panier ; les directions | **Construit** (`docs/jeux/labyrinthe.md`) |
| Apparier, compter (récit de Nouh) | **Deux par deux** : dans la leçon de Nouh, faire monter les animaux par couples ; animaux animés au rendu des vidéos | **Pilote** (`docs/jeux/arche.md`) |
| Mémoire auditive (arabe) | **L'écho des lettres** : écouter 2 à 6 lettres arabes, les toucher dans le même ordre | **Construit**, principe à valider (`docs/jeux/echo.md`) |
| Contrôle de soi | **La graine patiente** : arroser seulement quand la terre est sèche ; une vraie graine à la maison | Retenu (30 décembre) |
| Nombres | **Le partage juste** : répartir des dattes à parts égales entre les assiettes de la famille | Retenu (30 décembre) |
| Vision dans l'espace | **Les pièces de la lanterne** : reconstruire une lanterne, un chameau, un palmier (tangram) | **Construit**, principe à valider (`docs/jeux/lanterne.md`) |
| Mémoire de travail | **La suite des lanternes** : répéter une suite de lanternes qui s'allument, de plus en plus longue | Proposé |
| Attention | **L'intrus** : trouver l'objet qui n'est pas de la même famille | Proposé |
| Attention | **Les différences** entre deux dessins | Proposé |
| Logique | **La suite** : compléter une suite de formes ou de couleurs | Proposé |
| Souplesse | **Le tri** : ranger par couleur, puis par forme quand la règle change | Proposé |
| Nombres | **Compter et comparer** : combien de dattes ? Où y en a-t-il le plus ? | Proposé |

## Les règles communes (pour tous les jeux)

- **Une partie : 1 à 3 minutes.**
- **Difficulté qui s'adapte** : 3 parties réussies de suite → niveau au-dessus ; 2 parties ratées de suite → niveau en dessous. Chaque jeu garde son propre niveau, par enfant.
- **Niveau de départ selon l'âge du profil** : 3-5 ans au niveau 1, 6-7 ans au niveau 2, 8-10 ans au niveau 3 (chaque fiche peut préciser).
- **Le niveau monte avec le chemin** (décidé le 3 décembre 2026) : un palier toutes les 8 leçons faites (8 leçons : niveau 2 au moins ; 16 : niveau 3…). Le niveau est relevé une fois à chaque palier, puis il continue de s'adapter à l'enfant.
- **Deux buts** : chaque jeu entraîne une compétence **et** fait apprendre quelque chose de vrai (compter, les chiffres et les lettres arabes, les formes, les directions).
- **La 3D** : légère, dessinée dans le code (perspective, relief, objets qui tournent), sans moteur 3D ni fichier à télécharger. Pas de Unity (décidé le 30 décembre 2026 : trop lourd, fragile, et impossible à fabriquer par GitHub). Les animations sont faites dans le code ; un moteur comme Flame ou des animations Rive ne seront ajoutés que si un jeu en a vraiment besoin.
- **Des décors au rendu 3D** générés par IA (style des vidéos) sont possibles, mais seulement si le dessin dans le code ne suffit pas : on réutilise d'abord les images déjà payées pour les vidéos.
- **La vraie vie** (30 décembre 2026) : chaque jeu se termine par une mission dans la vraie vie, à faire avec la famille (ranger deux par deux, partager le goûter, arroser une vraie graine).
- **Prêt pour la projection tactile** : grandes cibles, toucher et glisser seulement, écran large géré, rien de petit ou d'illisible de loin.
- **Les récits en jeux** (décidé le 30 décembre 2026) : le jeu est un moment de la leçon du récit (champ `jeu`), entre la vidéo et la question ; la leçon garde sa place dans son univers. L'enfant agit sur des animaux, des objets ou le décor, jamais sur une personne ; jamais un prophète, un compagnon ou une personne pieuse montrés ; pas de récit de châtiment, de mort ou du monde caché ; le jeu vient après la vidéo.
- **Record personnel** à chaque niveau ; jamais de classement entre enfants.
- **Pas de chronomètre affiché pour les 3-5 ans**, et la vitesse n'est jamais récompensée pour elle-même.
- Les jeux comptent dans le **temps d'écran** réglé par le parent.

## Où sont les jeux dans l'appli

1. **La salle de jeux** (fait) : dans la Bibliothèque, une carte « Les jeux de l'esprit » ouvre la salle ; chaque jeu montre la compétence, le niveau de l'enfant et son record.
2. **La pause-jeu sur le chemin** (fait, décidé le 3 décembre 2026) : une étape de jeu toutes les 4 leçons (4 dans la graine, 3 dans la pousse, en plus du jeu des ablutions) ; les cinq jeux y passent à tour de rôle. Elle compte comme faite quand la partie est jouée, réussie ou non. Pour un enfant déjà plus loin sur le chemin, une pause ajoutée derrière lui reste ouverte et ne le bloque pas.
3. **L'espace parents** (à faire) : une carte par compétence, avec le niveau atteint et une petite courbe des 30 derniers jours.

## Décisions à prendre par le porteur du projet

- [x] **La pause-jeu sur le chemin** : oui, toutes les 4 leçons.
- [x] **Les jeux en 3D** : les trois construits (tour de cubes, cube des formes, labyrinthe en relief).
- [ ] **L'ordre des prochains jeux** : je recommande la suite des lanternes (mémoire), puis l'intrus (attention), puis la suite logique.
- [ ] **Un agent Évaluateur**, plus tard, pour régler la difficulté d'après les résultats réels des enfants ?

## Références

- Adele Diamond, « Executive Functions », *Annual Review of Psychology*, 64, 2013.
- Adele Diamond et Kathleen Lee, « Interventions shown to aid executive function development in children 4 to 12 years old », *Science*, 333, 2011.

## La difficulté par étape (décidé le 8 décembre 2026)

Avant, une pause-jeu se jouait au niveau adaptatif de l'enfant : elle restait souvent au même niveau d'un bout à l'autre du chemin. Maintenant, **chaque pause-jeu a son niveau** (champ `niveau` dans `assets/path.json`), et ce niveau monte le long du chemin. Les quatre jeux du chemin (paires, dattes, tour de cubes, labyrinthe) ont désormais **12 niveaux** (9 décembre 2026 : les niveaux 9 à 12 servent aux niveaux 6 à 10 du chemin) ; le cube des formes en garde 5. La fourchette de chaque niveau du chemin est dans `assets/niveaux.json` (champ `jeux`), et un test vérifie que chaque pause-jeu y reste.

| Niveau | Paires | Dattes | Tour de cubes | Labyrinthe |
| --- | --- | --- | --- | --- |
| 9 | 12 paires, 22 essais | chute 1,35 s | 17 à 22 cubes | 8×8, 9 à 12 coups |
| 10 | 12 paires, 21 essais | chute 1,25 s | 19 à 25 cubes, 5 étages | 9×9, 10 à 13 coups |
| 11 | 12 paires, 20 essais | chute 1,15 s | 22 à 28 cubes | 9×9, 11 à 15 coups |
| 12 | 12 paires, 19 essais | chute 1,05 s | 25 à 32 cubes | 10×10, 12 à 16 coups |

| Chapitre | Pauses-jeux et niveau |
| --- | --- |
| La graine | 1, 1, 2, 2 |
| La pousse | 2, 3, 3 |
| Le jeune arbre | 3, 4, 4 |
| L'arbre en fleurs | 4, 5, 5, 6 |
| L'arbre à fruits | 6, 7, 7, 8 |

- **Sur le chemin**, la partie se joue au niveau de la pause. **Il faut la gagner pour continuer le chemin** (décidé le 8 décembre 2026). Pour ne jamais bloquer l'enfant, la pause devient un cran plus douce tous les 2 échecs de suite (jusqu'au niveau 1) ; une victoire la remet à son niveau.
- **Les paires** s'arrêtent dès que les essais sont épuisés ; **les dattes** donnent 2 vies (au 2e caillou touché, c'est perdu) ; **le labyrinthe** affiche l'objectif de coups.
- **Dans la salle de jeux**, le niveau reste adaptatif (3 victoires de suite → au-dessus ; 2 échecs → en dessous). Il commence au moins au niveau de la plus haute pause déjà jouée sur le chemin, et une victoire sur le chemin le relève.
- Un test vérifie que chaque pause a un niveau, et que ce niveau ne baisse jamais le long du chemin.
