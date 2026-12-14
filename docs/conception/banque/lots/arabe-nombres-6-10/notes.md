# Lot de révision : « Je compte de 6 à 10 » (`arabe-nombres-6-10`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 2, 11e étape : lettres connues ا ب ت ث ج ح خ. 12 faits, 21 questions (b01 à b21). `#q` (quoi, fait 05), `#r1` (sens, fait 02), `#r2` (vrai-faux, faits 04 et 03) rattachées.*

## Vérifications

- سِتَّة، سَبْعَة، ثَمَانِيَة، تِسْعَة، عَشَرَة : voyelles relues (forme de comptage, comme la revue du 9 décembre). Transcriptions de la leçon et de `mots.json`.
- عَشَرَة manque toujours dans `mots.json` (thème nombres).
- La valeur dit « parler la langue du Coran » (les leçons de lettres : « apprendre ») : à harmoniser, comme déjà noté pour 1 à 5.

## Répartition

quoi 8 (38 %), combien 4, sens 3, vrai-faux 3 (3 vrais), complete 2, situation 1. Difficultés 7 / 8 / 6.
- `quoi` dépasse 25 % : « Comment dit-on… ? », « Quel nombre vient… ? » et deux lectures de première lettre. Avec dix nombres, une réponse « en arabe » a enfin 5 ou 6 mauvaises réponses (refusé au niveau 1, où il n'y en avait que 5).
- Aucun mot arabe à lire en entier : س ع م ن ي ne sont pas vues. Deux questions seulement montrent un mot : ثَمَانِيَة et تِسْعَة, pour leur **première lettre** (ث, ت), déjà connue. L'énoncé ne lit pas le mot (la voix française dit « tamaniya »).

## Ce qui n'est pas écrit, et pourquoi

- Déjà en atelier a05 : « Que veut dire sitta ? » (a05-20), « Comment dit-on huit ? » (a05-21), « Sitta, sab'a, thamaniya… ensuite ? » (a05-22). Donc pas de `sens` sur sitta, pas de `quoi` sur thamaniya, pas de « juste avant 'ashara » (même réponse tis'a).
- Vrai-faux du type « X veut dire Y » ou « X vient juste après Y » : trop proches de `#r2` et de arabe-nombres-1-5 b09 au calcul de la base (même réponse « faux »). b17 est tourné autrement.
- Soustraction (« Papi a tis'a oranges, il en veut dix : combien manque-t-il ? ») : calcul absent de la leçon.

## Voix arabe

Les questions ne demandent jamais de reconnaître un son, mais la voix française lit mal sab'a, tis'a, 'ashara (ع), thamaniya (ث dit « t »), wahid, khamsa : à réenregistrer quand la voix arabe arrive. **En attente (non écrites)** : « Écoute le nombre et touche les oranges » (exercice `compte`), « Écoute : sitta ou sab'a ? », lire ثَمَانِيَة en entier.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
