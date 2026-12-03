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

**Partie réussie si** l'enfant attrape au moins 8 dattes sur 10 **et** touche 2 cailloux au plus. La justesse compte, pas la vitesse.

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
