# Lot de révision : « Les lettres ر ز س ش » (`arabe-lettres-ra-zay-sin-shin`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 2, 22e étape : lettres connues ا ب ت ث ج ح خ د ذ ر ز س ش. 18 faits, 31 questions (b01 à b31). `#q` (sens, fait 12), `#r1` (sens, fait 10), `#r2` (vrai-faux, fait 14) rattachées.*

## Vérifications

- Formes, points, familles « vague » et « dents », ر ز non liées : comme `lettres.json`.
- رُمَّان, زَيْتُون, سَمَك, شَمْس : voyelles relues. زَيْتُون : la leçon dit « l'olive », `mots.json` « les olives » (même mot).
- **Faits 15 à 17** (syllabes de س, ش, ر) et **fait 18** (ش au début et س à la fin de شَمْس) : lecture des lettres vues, pas dite dans l'histoire (comme le fait 09 de arabe-02-lettre-ba). **Au comité**, avec le fait 12 de د ذ.
- **Transcriptions** : la leçon écrit « sine » et « chine » (bien lus par la voix française) ; `lettres.json` « sin » et « chin ». Garder « sine » et « chine » partout ? (Pour l'Architecte : le champ `nom` de `lettres.json`.)

## Répartition

quoi 8 (25 %), vrai-faux 7 (23 % ; 5 vrais, 2 faux), lis 5, qui 4, situation 3, sens 2, pourquoi 1, complete 1. Difficultés 10 / 11 / 10.
- `lis` : سَمَك et شَمْس (le piège : la lettre jumelle au début), سَ سِ سُ, شُ شِ شَ, رِ رَ رُ de droite à gauche. Que des sons que la voix française dit bien (s, ch, r).
- `pourquoi` (b17) : la raison se voit sur la lettre (trois points).

## Ce qui n'est pas écrit, et pourquoi

- Déjà en atelier a06 : « ث et ش ont trois points » (a06-19), « ر et ز donnent la main » (a06-20), « trois points sur س » (a06-21), « J'enlève le point de ز » (a06-22). Fabriqué : nom, points, jumelles.
- Réécrites au calcul des répétitions : b04 et b18 (trop proches de arabe-lettre-tha b01).
- « Combien de points a ش ? » : modèle fabriqué de l'atelier.
- Pas d'intruse : chaque famille n'a que 2 lettres.

## Voix arabe (en attente, non écrites)

- ز : lire زَيْتُون, lire زَ زِ زُ, « Écoute : ر ou ز ? », « س ou ز ? ». Les questions sur ز sont toutes à l'œil.
- « Écoute : س ou ش ? » (possible avec la voix française, mais le modèle 1 est fabriqué).
- Le ر arabe est roulé : les syllabes lues (b31) sont justes à l'écrit ; l'écoute attend la voix arabe.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
