# Lot de révision : « La lettre ب (ba) » (`arabe-02-lettre-ba`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 14 décembre 2026. Niveau 1, 8e étape : lettres connues ا et ب. 9 faits, 9 questions (b01 à b09). `#q`, `#r1`, `#r2` rattachées.*

## Vérifications

- 1:1 relu dans `assets/quran/1.json` (« بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ ») ; Hamidullah (`traduction_fr.json`) : « Au nom d'Allah, le Tout Miséricordieux, le Très Miséricordieux. » Faits 4 et 5 : `source_type` « coran » (et non « arabe »), car ils citent le verset.
- بَاب, بَيْت : voyelles et sens relus (`mots.json`). Les mots مَاء (l'eau) et نُور (la lumière) de `#q` servent de mauvaises réponses dans b08, b09 : la leçon les montre et donne leur sens.

## Répartition

vrai-faux 4 (44 % ; 3 vrais, 1 faux), sens 2, situation 2, quoi 1. Difficultés : 4 / 3 / 2. Même raison qu'à l'alif : deux lettres connues seulement, aucune devinette à choix de lettres possible.

## Ce qui n'est pas écrit

- « Que veut dire Bismillah ? » : déjà `pratique-bismillah#r1`. b04 le dit en vrai-faux.
- « Bismillah commence par ب » en vrai-faux : trop proche de `pratique-bismillah#b01` (« Le Coran commence par Bismillah », vrai ; similarité 0,51 au calcul de la base). Réécrit : « La toute première lettre de بِسْمِ اللَّهِ est la petite barque ب. » (b03).
- Fabriqué : le nom et l'écoute de ب, ses points (b02 garde un vrai-faux avec la barque), « par quelle lettre commence بَاب ».
- La basmala au début de la Fatiha : dans la source, pas dans l'histoire. Pas questionnée.
- **Devinette à proposer quand la règle le permettra** : « Je suis une petite barque avec un point dessous. Qui suis-je ? » (ب) : une seule mauvaise réponse connue (ا). C'est aussi la devinette fabriquée de l'atelier a01.

## Points pour le comité

1. `sens_revises` (`ateliers.json`) : ajouter بَاب et بَيْت (déjà demandé en `#r2` pour بَيْت).
2. b08, b09 : le mot arabe est donné avec sa transcription, comme dans la leçon ; l'enfant ne sait pas encore lire les voyelles.

## Voix arabe

Rien ne dépend d'un son mal dit. En attente : « Écoute : bab ou bayt ? » (mots récités).
