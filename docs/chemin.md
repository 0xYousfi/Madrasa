# Le chemin de l'enfant

L'appli propose **un seul chemin**, comme si l'on faisait grandir un petit enfant pas à pas. Il remplace les tranches d'âge et les parcours séparés par univers. Ce document a été préparé avec l'agent pédagogique, selon `docs/charte-pedagogique.md`.

Le chemin est décrit dans `assets/path.json`.

## Cinq niveaux, comme un arbre qui grandit

La carte complète (titres, objectifs, valeurs, missions et sources de chaque étape) est dans Notion : page « Programme de l'enfant », base « Leçons à produire ». `assets/path.json` en est le reflet : 106 étapes et 5 défis.

| Niveau | Ce que l'enfant apprend | Étapes |
| --- | --- | --- |
| **La graine** · Je découvre Allah et mes premiers gestes | Allah m'a créé, Bismillah, salam, merci, al-Fatiha, al-Ikhlas, Adam, la naissance du Prophète ﷺ et l'orphelin, les lettres ا ب ت ث | 18 + défi |
| **La pousse** · J'apprends à bien faire | Les anges, les ablutions, les 5 piliers, la vérité, respecter ses parents, an-Nas, al-Falaq, Nouh, Ibrahim, Halima, le berger, al-Amin, ج ح خ د ذ | 19 + défi |
| **Le jeune arbre** · Je deviens digne de confiance | Les livres et les messagers, l'adhan, la prière, l'amana, la justice, al-Kawthar, al-'Asr, al-Kafirun, la Kaaba, Youssouf, Khadija, la Pierre noire, Hira, de ر à ظ, les voyelles | 21 + défi |
| **L'arbre en fleurs** · J'apprends la patience et le pardon | Les beaux noms d'Allah, le Paradis, le Ramadan, l'Aïd, la sadaqa, le vendredi, la colère, le pardon, an-Nasr, al-Fil, al-Masad, Quraych, Younous, Ayyoub, Taïf, de ع à ي, soukoun et chadda | 24 + défi |
| **L'arbre qui donne des fruits** · Je fais grandir le bien autour de moi | Les 6 piliers de la foi, le destin, la zakat, le Hajj, les voisins, les animaux, l'humilité, al-Ma'un, al-Humaza, at-Takathur, Moussa, Souleymane, Issa, Luqman, la Hijra, Médine, le grand pardon, les compagnons, lire et parler | 24 + défi |

Les 8 matières de la carte sont rangées dans 7 univers : Ma Foi (croire), Ma Pratique, Le Bon Caractère, Le Coran et les Prophètes (mémorisation et histoires des prophètes), Le Chemin du Prophète ﷺ (Sira), Mon Arabe, La Création d'Allah.

## Les règles du chemin

1. **Les univers sont mélangés.** Une étape Sira, puis une étape Arabe, puis une étape Bon Caractère : l'enfant avance comme dans un jeu, et chaque étape garde la couleur de son univers.
2. **Une valeur revient, plus profonde (programme en spirale).**
   - La propreté au niveau 1 (« être propre ») revient au niveau 2 avec les ablutions.
   - La vérité (niveau 2) revient avec Khadija et l'amana (niveau 3).
   - La patience de Nouh (niveau 2) revient avec Younous, Ayyoub et Taïf (niveau 4).
   - Le pardon de Youssouf (niveau 4) revient avec le grand pardon de La Mecque (niveau 5).
   - Croire : Allah Unique (1), les anges (2), les livres et les messagers (3), le Paradis (4), puis les 6 piliers de la foi qui rassemblent tout (5).
3. **Les étapes s'ouvrent dans l'ordre.** Une étape « bientôt » (pas encore écrite) ne bloque pas.
4. **Un défi à la fin de chaque niveau.** Il reprend 8 questions au plus, tirées des leçons du niveau, avec au moins une question par univers : un défi trop long fatigue l'enfant. L'enfant peut se tromper et réessayer sans pénalité.
5. **Le feu vert du parent ouvre le niveau suivant.** Après le défi, le parent confirme dans son espace que les missions ont bien été vécues à la maison. L'écran ne suffit pas : le caractère se vérifie dans la vraie vie.
6. **On ne voit pas tout le chemin d'avance.** Comme dans un jeu, la carte montre les niveaux ouverts, puis le nom du niveau suivant dans les nuages, sans ses étapes. Il se dévoile quand le défi est réussi et que le parent a donné son feu vert. Le bouton « tout débloquer » de l'espace parents montre tout le chemin.
7. **La bibliothèque** permet de revoir, par univers, les étapes des niveaux déjà ouverts.

## Ajouter une étape

1. L'agent Scénario écrit la leçon (`assets/lessons/<id>.json`).
2. Dans `assets/path.json`, remplir l'étape « bientôt » correspondante avec `"lesson": "<id>"`, ou ajouter une étape au bon niveau.
3. `flutter test` vérifie que chaque leçon est placée une seule fois, avec le bon univers.
