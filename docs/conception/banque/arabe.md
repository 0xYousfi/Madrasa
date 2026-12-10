# La banque de questions : l'arabe

*Agent Enseignant d'arabe. Version 1, 10 décembre 2026. À valider par le porteur du projet.*

Règles générales (décidées le 10 décembre 2026) : les agents écrivent, un administrateur valide, l'enfant ne voit que du validé ; trois réserves séparées (leçon, atelier, révision) ; le Coran n'est jamais modifié et il est toujours écouté (récitation humaine) ; l'écriture d'école dans les leçons ; la dictée se fait en touchant l'écran.

## 1. Ce qui peut rester fabriqué, ce qui doit être écrit

Aujourd'hui, le moteur (`lib/models/atelier.dart`, `atelier/lettres.dart`, `atelier/mots.dart`) fabrique la plupart des exercices en croisant les lettres, leurs formes, les voyelles et les mots. On garde ce moteur **seulement là où la réponse est juste par construction**, c'est-à-dire quand elle se lit directement dans une fiche validée.

**Fabriqué sans valider chaque question :**
- les faits sur une lettre : son nom, ses points (combien, dessus ou dessous), sa famille, sa jumelle, sa place dans l'alphabet, sa forme au début, au milieu ou à la fin (« la forme finale de ب ? » → ـب) ;
- les syllabes : lettre × voyelle (بَ بِ بُ), voyelle longue (بَا بِي بُو), soukoun, tanwin, qu'on entend ou qu'on lit ;
- le petit signe (« quelle voyelle sur بُ ? ») ;
- sur un **mot déjà validé** : par quelle lettre il commence, où est une lettre, combien de lettres, lire le mot (3 sons proposés), la dictée en touchant ;
- le sens d'un mot validé (mot → image ou traduction), à une condition : les autres choix ont des sens bien différents (pas deux mots pour « la maison »).

Dans ce cas, l'appli ne fait varier que ce qui est sans risque : la lettre ou le mot ciblé (dans la liste permise), l'ordre des choix et les mauvais choix (pris dans la même liste, sans deux lettres qui se confondent à l'oreille tant que `voix_arabe` vaut `false`).

**Écrit par un agent et validé une par une :**
- toute question avec une phrase française qui explique ou raconte (devinettes, « pourquoi », vrai ou faux sur une règle) ;
- les phrases arabes (هٰذَا بَيْتٌ), compléter une phrase, remettre des mots dans l'ordre ;
- les questions de compréhension (« Que veut dire هُوَ ? », « Qui parle ? ») ;
- **tout ce qui touche au Coran** : un mot ou un verset du Coran, son sens, son ordre, sa lecture. Le texte vient de `assets/quran/` sans changement ; le son vient de la récitation humaine ; jamais de mélange de choix fabriqués avec un verset ;
- ال solaire ou lunaire, la hamza, le madd, la ghunna, quand la question porte sur la règle (et pas seulement sur l'écoute d'un mot validé).

**Ce que l'administrateur valide pour le fabriqué (au lieu de chaque question) :**
1. **Les fiches des lettres** (`lettres.json`) : forme, points, famille, jumelle, les 4 formes, les syllabes écrites.
2. **La liste des mots** (`mots.json`) : chaque mot voyellé, son sens, son image, son thème, son niveau d'arrivée ; la liste des « mots qui veulent dire pareil » (jamais ensemble dans un choix).
3. **Les sons** : chaque enregistrement arabe, écouté une fois (voir § 4).
4. **Le modèle** : sa phrase française, sa voix, la règle de ses mauvais choix.
5. **Un échantillon** : l'écran d'administration tire 20 questions par modèle et par niveau (tirage fixe, toujours le même) ; l'administrateur les regarde toutes. Changer une fiche, un mot, un son ou un modèle remet son échantillon « à valider ».

Un test vérifie en plus, sur 10 000 tirages, que chaque question fabriquée a une seule bonne réponse et que tous ses sons existent ; sinon le modèle ne la fabrique pas.

## 2. Les modèles de questions

F = fabriqué (ingrédients validés) ; E = écrit et validé une par une.

| # | Modèle | Niveaux | | Exemple |
| --- | --- | --- | --- | --- |
| 1 | Écoute et touche la lettre | 1-3 | F | on entend « ba » → ب parmi ب ت ث |
| 2 | Combien de points, dessus ou dessous | 1-3 | F | « Combien de points a ث ? » → 3 |
| 3 | Les jumelles | 1-4 | F | « Laquelle est خ ? » → خ parmi ح خ ج |
| 4 | Écoute la syllabe | 1-5 | F | on entend « tou » → تُ parmi تَ تِ تُ |
| 5 | Lis la syllabe | 1-5 | F | on voit بِ → touche le son « bi » |
| 6 | Le petit signe | 1-6 | F | « Quel signe fait "ou" sur بُ ? » → la damma |
| 7 | L'ordre de l'alphabet | 2-3 | F | « Qui vient après د ? » → ذ |
| 8 | Les formes de la lettre | 4 | F | « La forme finale de ب ? » → ـب |
| 9 | Où est la lettre dans le mot | 2-5 | F | « Où est ب dans بَاب ? » (début, milieu, fin) |
| 10 | Lis le mot | 4-10 | F | on voit قَلَم → touche « qalam » parmi 3 sons |
| 11 | Le sens du mot | 2-10 | F | قَمَر → l'image de la lune |
| 12 | La dictée en touchant | 5-10 | F | on entend « kataba » → l'enfant touche ك ت ب puis les voyelles |
| 13 | La devinette et le vrai ou faux | 1-6 | E | « Je suis une barque avec deux points dessus. Qui suis-je ? » → ت |
| 14 | La phrase | 7-10 | E | « هٰذَا … » → بَيْتٌ (une maison), parmi 3 mots |
| 15 | Le mot du Coran | 5-10 | E | on écoute 1:2 récité ; « Que veut dire رَبِّ ? » → Seigneur |

Les modèles 13 à 15 couvrent aussi les questions d'écoute sur ال solaire, le tanwin, la hamza, le madd et la ghunna (niveaux 6 à 9), qui restent fermées tant que `voix_arabe` vaut `false`.

## 3. Séparer l'atelier et la révision

**La règle : on sépare par modèle.** Chaque modèle appartient à une seule réserve. Les lettres et les mots sont partagés (c'est la matière, pas la question) ; la question, elle, est faite d'un modèle et d'une cible, donc deux réserves sans modèle commun n'ont jamais la même question.

| Réserve | Modèles |
| --- | --- |
| Leçon | seulement des questions écrites (E), dans le fichier de la leçon |
| Atelier | 2 à 12, et les questions écrites marquées `atelier` |
| Révision (« Je me souviens ») | 1 (« Écoute et touche la lettre », déjà le bonus de révision), plus trois modèles propres : « Quel est le nom de cette lettre ? », « Trouve la lettre ح dans ces trois mots », la dictée d'une syllabe qui revient ; et les questions écrites marquées `revision` |

Conséquence pour le code (à faire par l'Architecte) : `questionsLettresDues` et `ecouteLettre` dans `revision_seance.dart` ne prennent plus les types d'atelier (`jumelles`, `points`, `devinette`) ; `ecoute-lettre` et `nom` sortent des ateliers.

**Le test :** chaque question a une clé `modèle:cible` et un champ `reserve` ; le test vérifie que (1) chaque modèle a une seule réserve, (2) 10 000 tirages d'atelier et 10 000 tirages de révision (graines fixes) n'ont aucune clé commune, (3) aucune question écrite n'a le même texte (sans espaces ni signes) dans deux réserves.

## 4. La voix arabe

Une question fabriquée ne se fait entendre juste que si **chaque son arabe est un enregistrement entier**. On ne colle jamais des morceaux pour faire un mot (les sons se transforment au contact : ال solaire, chadda, tanwin).

| À enregistrer (voix arabe humaine) | Nombre |
| --- | --- |
| Le nom des lettres (alif, ba…) | 28 |
| Les syllabes courtes (بَ بِ بُ) | 84 |
| Les syllabes longues (بَا بِي بُو) | 84 |
| Les syllabes avec soukoun (أَبْ) et le tanwin (بٌ بٍ بًا), pour les modèles 4 à 6 | environ 170 |
| Les mots (objectif de `mots.json`), avec ال quand on l'utilise | environ 600 |
| Les phrases utiles et les phrases des niveaux 7 à 10 | environ 250 |
| **Total** | **environ 1 200 sons**, soit une dizaine d'heures d'enregistrement |

Les consignes françaises restent dans la voix du narrateur, et le son arabe passe juste après. Le Coran ne fait pas partie de cet enregistrement : il vient d'un récitateur (Hafs 'an 'Asim, lecture lente), découpé verset par verset (ou mot à mot au niveau 7, sans rien recoller), et chaque découpage est validé. Un modèle dont un son manque ne fabrique pas la question.

## 5. Combien de questions par niveau

Le fabriqué est limité par la matière (le nombre de lettres et de mots), pas par l'imagination ; on compte les questions vraiment différentes (modèle + cible).

| Niveau | Matière | Fabriquées | Écrites (atelier / révision) |
| --- | --- | --- | --- |
| 1 | 4 lettres, 3 voyelles, 12 syllabes | ~80 | 40 / 20 |
| 2 | 11 lettres, ~60 mots | ~300 | 70 / 35 |
| 3 | 28 lettres, ~150 mots | ~700 | 90 / 45 |
| 4 | formes, syllabes collées, soukoun, chadda | ~800 | 80 / 40 |
| 5 | voyelles longues, mots du Coran | ~600 | 80 / 40 (dont ~30 Coran) |
| 6 | ال, tanwin, ة, petits alifs | ~500 | 90 / 45 |
| 7 à 10 | sens, phrases, Coran mot à mot | ~300 à 400 chacun | 120 / 60 chacun |

Un enfant voit environ 7 questions par atelier (5 ateliers par niveau, souvent 2 ou 3 passages) : à peu près 100 questions d'atelier par niveau. Avec ces chiffres, une même question revient rarement avant plusieurs semaines. Ce qui coûte du temps à l'administrateur, ce sont surtout les questions écrites : environ 1 200 au total jusqu'au niveau 10, à valider par lots de 50.
