# Jeu : Le labyrinthe en relief (3D)

*Agent Concepteur de jeux, 3 décembre 2026. Statut : construit (`lib/screens/games/maze_game_screen.dart`).*

**Compétences : la logique et la planification.** Sur un plateau en relief, la datte glisse tout droit jusqu'au premier mur. Pour la mener au panier, l'enfant doit prévoir où elle s'arrêtera, et enchaîner ses mouvements dans le bon ordre.

**Ce qu'il apprend :** les directions (haut, bas, gauche, droite), écrites sous les flèches ; prévoir avant d'agir.

## Déroulé
1. Le plateau, vu un peu de haut : des blocs verts en relief, la datte, le panier.
2. L'enfant glisse le doigt (ou touche une flèche) : la datte glisse, le plateau penche un peu.
3. Si la datte passe sur le panier, elle tombe dedans.
4. Un bouton « Recommencer » remet la datte au départ. Trois plateaux par partie.

## Niveaux
| Niveau | Plateau | Coups minimum | Blocs |
| --- | --- | --- | --- |
| 1 | 4 × 4 | 1 ou 2 | 3 |
| 2 | 5 × 5 | 2 ou 3 | 5 |
| 3 | 5 × 5 | 3 ou 4 | 7 |
| 4 | 6 × 6 | 4 ou 5 | 10 |
| 5 | 7 × 7 | 5 à 7 | 14 |
| 6 | 7 × 7 | 6 à 8 | 16 |
| 7 | 8 × 8 | 7 à 9 | 20 |
| 8 | 8 × 8 | 8 à 11 | 22 |

Chaque plateau est tiré au hasard, puis vérifié par l'appli : il a toujours une solution, de la bonne longueur.

**Plateau réussi** si l'enfant arrive au panier en 2 coups de plus que le plus court chemin, au plus. **Partie réussie :** 2 plateaux réussis sur 3.
