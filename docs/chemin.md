# Le chemin de l'enfant

L'appli propose **un seul chemin**, comme si l'on faisait grandir un petit enfant pas à pas. Il remplace les tranches d'âge et les parcours séparés par univers. Ce document a été préparé avec l'agent pédagogique, selon `docs/charte-pedagogique.md`.

Le chemin est décrit dans `assets/path.json`.

## Quatre niveaux, comme un arbre qui grandit

| Niveau | Ce que l'enfant apprend | Exemples d'étapes |
| --- | --- | --- |
| **La graine** · Mes premiers gestes | Des gestes simples du quotidien, les premières lettres, la première rencontre avec le Prophète ﷺ | Dire Bismillah, l'alif, dire merci, être propre, l'orphelin de La Mecque |
| **La pousse** · J'apprends à bien faire | Bien agir quand c'est un peu difficile, et les premières pratiques | Partager, dire la vérité, les ablutions, chez Halima, Nouh |
| **Le jeune arbre** · Je deviens digne de confiance | Des valeurs qui demandent plus d'effort : la confiance, la justice, le respect | Al-Amin, respecter ses parents, la Pierre noire, les invocations |
| **L'arbre qui donne des fruits** · Je fais grandir le bien autour de moi | Maîtriser ses émotions, pardonner, transmettre | Calmer sa colère, Youssouf pardonne, Ibrahim, al-Fatiha |

## Les règles du chemin

1. **Les univers sont mélangés.** Une étape Sira, puis une étape Arabe, puis une étape Bon Caractère : l'enfant avance comme dans un jeu, et chaque étape garde la couleur de son univers.
2. **Une valeur revient, plus profonde (programme en spirale).**
   - La propreté au niveau 1 (« être propre ») revient au niveau 2 avec les ablutions.
   - La vérité au niveau 2 (« dire la vérité ») revient au niveau 3 avec al-Amin (« être digne de confiance »).
   - La douceur envers celui qui est seul (l'orphelin, niveau 1) revient au niveau 4 avec le pardon (Youssouf).
   - « Bismillah » au niveau 1 revient avec la lettre ب, puis avec al-Fatiha au niveau 4.
3. **Les étapes s'ouvrent dans l'ordre.** Une étape « bientôt » (pas encore écrite) ne bloque pas.
4. **Un défi à la fin de chaque niveau.** Il reprend les questions des leçons du niveau. L'enfant peut se tromper et réessayer sans pénalité.
5. **Le feu vert du parent ouvre le niveau suivant.** Après le défi, le parent confirme dans son espace que les missions ont bien été vécues à la maison. L'écran ne suffit pas : le caractère se vérifie dans la vraie vie.
6. **La bibliothèque** permet de revoir, par univers, toutes les étapes déjà ouvertes.

## Ajouter une étape

1. L'agent Scénario écrit la leçon (`assets/lessons/<id>.json`).
2. Dans `assets/path.json`, remplir l'étape « bientôt » correspondante avec `"lesson": "<id>"`, ou ajouter une étape au bon niveau.
3. `flutter test` vérifie que chaque leçon est placée une seule fois, avec le bon univers.
