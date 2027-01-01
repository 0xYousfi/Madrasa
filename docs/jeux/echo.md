# Jeu : L'écho des lettres

*1er janvier 2027. Statut : construit, principe à valider (`lib/screens/games/echo_game_screen.dart`).*

**Compétence : la mémoire des sons (mémoire de travail auditive), en arabe.** La voix dit quelques syllabes (بَ، تَ، سَ…) ; l'enfant touche les lettres dans le même ordre. Il entend et reconnaît les lettres de ses ateliers.

## Déroulé
1. Des lettres sont posées sur la table, en grandes cases (3 à 6).
2. La voix dit l'écho ; aux premiers niveaux, chaque lettre s'allume pendant qu'on l'entend.
3. L'enfant touche les lettres dans le même ordre ; chaque toucher redit la syllabe.
4. Une erreur arrête l'écho : la voix redit la bonne suite, sans son d'erreur. On passe au suivant.
5. Une partie = 4 échos ; gagné avec 3 échos réussis. Bouton « Réécouter » avant de commencer à toucher.

## Niveaux
| Niveau | Lettres | Écho | La lettre s'allume | Voyelles mélangées (بَ بِ بُ) |
| --- | --- | --- | --- | --- |
| 1 | 3 | 2 | oui | non |
| 2 | 3 | 3 | oui | non |
| 3 | 4 | 3 | oui | non |
| 4 | 4 | 4 | oui | non |
| 5 | 4 | 3 | non (le son seul) | non |
| 6 | 5 | 4 | oui | non |
| 7 | 5 | 4 | non | non |
| 8 | 5 | 5 | oui | non |
| 9 | 6 | 5 | non | non |
| 10 | 6 | 5 | non | oui |
| 11 | 6 | 6 | non | non |
| 12 | 6 | 6 | non | oui |

Niveaux 1 à 5 : les 12 premières lettres ; ensuite les 28. Tant que la voix arabe est la voix française provisoire, deux lettres qu'elle dit pareil (« oreille » de `assets/arabe/lettres.json`) ne sont jamais sur la même table.

## Sons
Les syllabes des ateliers (`medias/audio/arabe/syl-<lettre>-<voyelle>.mp3`) : aucun son nouveau, rien à payer. Elles seront meilleures avec les enregistrements humains prévus pour les ateliers.

## Projection tactile
Cases de 96 points, toucher seulement, grand contraste. La lumière aide les 3-5 ans ; le son seul entraîne les grands.

## Dans la vraie vie
À la fin : « Avec Papa ou Maman, dites trois lettres l'un après l'autre. L'autre les répète dans le même ordre. Puis on échange ! »

## Points à valider
- [ ] Le principe, et 4 échos par partie.
- [ ] Les niveaux (longueur des échos).
- [ ] Une consigne dite à voix haute au début pour les 3-5 ans.
