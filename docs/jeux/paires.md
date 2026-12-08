# Jeu : Les paires

*Agent Concepteur de jeux, 3 décembre 2026. Statut : construit (`lib/screens/games/memory_game_screen.dart`).*

**Compétence : la mémoire de travail.** L'enfant garde en tête la place des cartes déjà vues, et s'en sert pour retrouver leur jumelle. Plus il y a de cartes, plus il doit retenir de places à la fois.

## Déroulé
1. Les cartes sont posées face cachée.
2. L'enfant en retourne deux.
3. Si elles sont pareilles, elles restent ouvertes. Sinon, elles se referment.
4. La partie s'arrête quand toutes les paires sont trouvées. Il n'y a pas de chronomètre.

## Niveaux
| Niveau | Cartes | Ce qui change | Partie réussie si… |
| --- | --- | --- | --- |
| 1 | 6 (3 paires) | Formes et couleurs très différentes | 6 essais au plus |
| 2 | 8 (4 paires) | | 8 essais au plus |
| 3 | 12 (6 paires) | | 11 essais au plus |
| 4 | 16 (8 paires) | | 15 essais au plus |
| 5 | 16 (8 paires) | Des formes pareilles de couleurs proches : il faut bien regarder | 16 essais au plus |
| 6 | 20 (10 paires) | | 19 essais au plus |
| 7 | 20 (10 paires) | Couleurs proches | 20 essais au plus |
| 8 | 24 (12 paires) | Couleurs proches | 24 essais au plus |

Un essai = deux cartes retournées. La règle : au plus deux essais par paire en moyenne (un peu plus au niveau 5).

**Niveau de départ :** 3-5 ans niveau 1 ; 6-7 ans niveau 2 ; 8-10 ans niveau 3. Ensuite, 3 parties réussies de suite → niveau au-dessus ; 2 parties ratées de suite → niveau en dessous.

## Retours
- **Paire trouvée :** les deux cartes font un petit bond et gardent un contour vert.
- **Cartes différentes :** elles restent visibles un instant, puis se referment doucement. Pas de son d'erreur.
- **Fin de partie :** « Bravo ! Toutes les paires en 7 essais. » ; « Nouveau record ! » si c'est mieux qu'avant à ce niveau ; sinon un encouragement (« Essaie de te souvenir où sont les cartes déjà vues »).

## Ce que le parent voit
Le niveau atteint et le record à chaque niveau (dans la salle de jeux ; la courbe des 30 jours viendra dans l'espace parents).

## Points à valider
- [ ] Les seuils de réussite (deux essais par paire).
- [ ] Des cartes avec les lettres arabes déjà apprises, en plus des formes ?
