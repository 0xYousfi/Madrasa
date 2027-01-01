# Jeu : Les pièces de la lanterne

*1er janvier 2027. Statut : construit, principe à valider (`lib/screens/games/lanterne_game_screen.dart`). Dessiné dans le code ; des images au rendu des vidéos viendront seulement si le principe plaît.*

**Compétence : la vision dans l'espace.** L'enfant regarde l'ombre d'une figure et cherche où va chaque pièce. Aux niveaux plus hauts, il doit aussi la tourner dans sa tête avant de la tourner du doigt. C'est un tangram : des triangles, des carrés, des rectangles et des parallélogrammes.

## Déroulé
1. L'ombre d'une figure : la maison, le bateau, la lanterne, le palmier ou le chameau.
2. Les pièces attendent dans le bac (dessous, ou à droite sur un écran large).
3. L'enfant glisse une pièce sur l'ombre : à la bonne place et dans le bon sens, elle s'aimante et se pose.
4. Une pièce mal placée secoue doucement la tête ; si elle est seulement dans le mauvais sens, une petite flèche dit de la tourner. Pas de son d'erreur.
5. Toucher une pièce la fait tourner (niveaux 4 et suivants).
6. Figure finie : elle s'illumine (la lanterne s'allume), des étincelles dorées montent.

Deux pièces pareilles s'échangent : un triangle va dans n'importe quel trou de sa forme.

## Niveaux
| Niveau | Figure | Aide | Tourner | Pièces en trop | Gagné si… |
| --- | --- | --- | --- | --- | --- |
| 1 | maison (3 pièces) | contours | non | 0 | 3 pièces mal placées au plus |
| 2 | bateau (4) | contours | non | 0 | 3 au plus |
| 3 | lanterne (5) | contours | non | 0 | 4 au plus |
| 4 | maison ou bateau | contours | quart de tour | 0 | 4 au plus |
| 5 | lanterne (6) | ombre seule | non | 0 | 4 au plus |
| 6 | lanterne (5) ou bateau | ombre seule | quart de tour | 0 | 4 au plus |
| 7 | palmier ou chameau (7) | contours | quart de tour | 0 | 5 au plus |
| 8 | palmier, chameau ou lanterne | ombre seule | quart de tour | 0 | 5 au plus |
| 9 | lanterne ou bateau | contours | huitième de tour | 0 | 5 au plus |
| 10 | palmier ou chameau | ombre seule | huitième de tour | 0 | 5 au plus |
| 11 | palmier, chameau ou lanterne | ombre seule | huitième de tour | 1 | 4 au plus |
| 12 | palmier, chameau ou lanterne | ombre seule | huitième de tour | 2 | 3 au plus |

La figure se termine toujours : l'enfant n'est jamais bloqué. Pas de chronomètre.

**Niveau de départ :** la règle commune (3-5 ans niveau 1 ; 6-7 ans niveau 2 ; 8-10 ans niveau 3).

## Projection tactile
Grandes pièces (au moins 0,5 unité carrée, vérifié par les tests et par `tools/jeux/figures_lanterne.py`), glisser et toucher seulement, plateau qui s'adapte à l'écran large.

## Dans la vraie vie
À la fin : « Avec Papa ou Maman, découpe des carrés et des triangles dans du papier. Construis une figure, et montre-la à ta famille. »

## Points à valider
- [ ] Le principe et les figures (maison, bateau, lanterne, palmier, chameau).
- [ ] Les seuils de réussite.
- [ ] Des pièces au rendu des vidéos (bois, laiton, tissu), plus tard, si le jeu plaît.
- [ ] Une consigne dite à voix haute pour les 3-5 ans qui ne lisent pas.
