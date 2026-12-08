# Jeu : La tour de cubes (3D)

*Agent Concepteur de jeux, 3 décembre 2026. Statut : construit (`lib/screens/games/tower_game_screen.dart`).*

**Compétences : les nombres et la vision dans l'espace.** L'enfant compte les cubes d'une tour en 3D. Certains sont cachés derrière ou dessous : pour les trouver, il fait tourner la tour avec son doigt, ou il raisonne (un cube en hauteur est forcément posé sur un autre).

**Ce qu'il apprend :** compter jusqu'à 13 ; les chiffres arabes (٠ à ٩), écrits sous chaque réponse.

## Déroulé
1. Une tour de cubes apparaît, un peu de haut, en relief.
2. L'enfant la fait tourner du doigt, puis touche le bon nombre parmi 3 ou 4.
3. Bonne réponse : « Oui ! 7 cubes. » Sinon, la tour fait un tour complet pour montrer les cubes cachés.
4. Cinq tours par partie.

## Niveaux
| Niveau | Cubes | Socle | Hauteur | Choix |
| --- | --- | --- | --- | --- |
| 1 | 3 ou 4 | une rangée | 1 (tout est visible) | 3 |
| 2 | 4 à 6 | 2 × 2 | 2 | 3 |
| 3 | 6 à 8 | 3 × 2 | 2 (des cubes cachés) | 3 |
| 4 | 7 à 10 | 3 × 3 | 3 | 4 |
| 5 | 9 à 13 | 3 × 3 | 3 | 4 |
| 6 | 11 à 15 | 3 × 3 | 4 | 4 |
| 7 | 13 à 17 | 4 × 3 | 4 | 5 |
| 8 | 15 à 20 | 4 × 4 | 4 | 5 |

**Partie réussie :** 4 tours bien comptées sur 5.

## Points à valider
- [ ] Les chiffres arabes sous les réponses : en plus, ou seulement à partir du niveau 3 ?
