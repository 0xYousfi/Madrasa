# Jeu : Attrape les dattes

*Agent Concepteur de jeux, 3 décembre 2026. Statut : construit (`lib/screens/games/catch_game_screen.dart`).*

**Compétence : le contrôle de soi (inhibition).** Les dattes et les cailloux tombent du palmier. L'enfant touche les dattes pour les mettre dans le panier, et **retient son doigt** devant les cailloux. Retenir un geste qu'on a pris l'habitude de faire, c'est exactement ce qu'entraîne ce jeu.

## Déroulé
1. Un palmier en haut, un panier en bas.
2. Vingt objets tombent, un par un (deux à la fois aux niveaux 3 et plus).
3. Toucher une datte la met dans le panier ; toucher un caillou le fait juste rebondir.
4. La partie s'arrête après les vingt objets. Pas de chronomètre affiché.

## Niveaux
| Niveau | Chute (secondes) | Cailloux | Ce qui change |
| --- | --- | --- | --- |
| 1 | 4,2 | 2 sur 10 | Un objet à la fois, cailloux gris bien différents |
| 2 | 3,4 | 3 sur 10 | |
| 3 | 2,8 | 3 sur 10 | Parfois deux objets à la fois |
| 4 | 2,4 | 4 sur 10 | Cailloux bruns, presque de la couleur des dattes |
| 5 | 2,0 | 4 sur 10 | Cailloux bruns, deux objets à la fois |
| 6 | 1,8 | 4 à 5 sur 10 | Plus rapide |
| 7 | 1,6 | 5 sur 10 | Plus rapide |
| 8 | 1,45 | 5 sur 10 | Le plus rapide |

**Partie réussie si** l'enfant attrape au moins 8 dattes sur 10 **sans toucher 2 cailloux** : il a 2 vies (deux cœurs) ; au 2e caillou touché, la partie s'arrête tout de suite, perdue (décidé le 8 décembre 2026). La justesse compte, pas la vitesse.

**Niveau de départ :** 3-5 ans niveau 1 ; 6-7 ans niveau 2 ; 8-10 ans niveau 3.

## Retours
- **Datte touchée :** elle saute dans le panier.
- **Caillou touché :** il rebondit et tombe à côté ; « Oups, un caillou ! » s'affiche un instant. Rien n'est retiré du panier.
- **Fin :** « 14 dattes dans ton panier ! » ; « Nouveau record ! » ; ou « Attention aux cailloux : regarde bien avant de toucher. »

## Ce que le parent voit
Le niveau atteint et le record (le plus de dattes) à chaque niveau.

## Points à valider
- [ ] Les vitesses de chute, à essayer sur un vrai téléphone avec un enfant de 4 ans.
- [ ] La règle de réussite (8 dattes sur 10, 2 cailloux au plus).

## Nouveau format (revue du Designer fonctionnel, 3 décembre 2026)

Ce qui n'allait pas sur téléphone : la couronne du palmier débordait sur le titre, un grand vide sans repère, une seule information (le nombre dans le panier), rien quand une datte tombe à terre, et des parties trop longues (20 objets).

- **En haut, un bandeau clair** : « 5 / 13 dattes » avec une barre jusqu'à l'objectif (verte quand il est atteint), les **2 cailloux permis** (gris, puis rouges quand on en touche un), et « reste N ».
- **La consigne de victoire dès le départ** : « attrape presque toutes les dattes (80 % des dattes du niveau), et touche 2 cailloux au plus ».
- **Le décor tient dans l'aire de jeu** : un palmier avec son tronc et ses grappes, le sable, le panier posé au sol.
- **Plus gros** : dattes de 30 px de rayon, 70 px autour du doigt pour les attraper.
- **Des retours à chaque geste** : « +1 » qui s'envole, la datte qui saute dans le panier ; une datte ratée se pose sur le sable puis s'efface ; « Oups, un caillou ! » dans une bulle lisible.
- **16 objets** au lieu de 20 : une partie d'environ une minute.

## La fin de partie (tous les jeux)

- **Gagné** : « Gagné ! », des confettis, une étoile qui rebondit.
- **Pas encore** : « Presque ! », un cœur qui bat doucement, et ce qu'il manquait (« Il te manquait 2 dattes »).
- Toujours : le détail (score et objectif, en vert ou orange), le niveau (« Encore 2 victoires de suite pour passer au niveau 3 »).
- **Depuis le chemin** : gagnée, la pause-jeu devient une **étoile dorée** sur la carte et l'arc-en-ciel accompagne la marche de l'avatar ; jouée sans gagner, elle compte quand même (l'avatar avance, sans arc-en-ciel) et la carte dit « Joué · rejoue pour l'étoile ».
