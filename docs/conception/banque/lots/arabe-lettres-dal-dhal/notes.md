# Lot de révision : « Les lettres د ذ » (`arabe-lettres-dal-dhal`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 2, 16e étape : lettres connues ا ب ت ث ج ح خ د ذ. 12 faits, 22 questions (b01 à b22). `#q` (sens, fait 06), `#r1` (situation, faits 09 et 08), `#r2` (vrai-faux, fait 10) rattachées.*

## Vérifications

- د sans point, ذ un point dessus ; famille « coin » ; ne se lient pas à la lettre suivante : comme `lettres.json` (`lie: false`).
- ذ : langue entre les dents, avec la voix (interdentale sonore) ; ث : sans la voix. Exact.
- دُبّ, ذَهَب : voyelles relues (chadda de دُبّ jamais questionnée).
- **Fait 12 (دَ دِ دُ se lisent da, di, dou)** : pas dit dans l'histoire. Il vient de `lettres.json` et de la leçon des voyelles (le programme : au niveau 2, l'enfant lit toutes les syllabes de ses lettres). **Au comité** : garder ce genre de fait de lecture, ou le laisser à l'atelier ?

## Répartition

quoi 6 (27 %), vrai-faux 6 (27 % ; 3 vrais, 3 faux), qui 2, situation 2, lis 2, sens 1, ou-quand 1, pourquoi 1, complete 1. Difficultés 7 / 8 / 7.
- `lis` (b09 دُبّ ; b22 دَ دِ دُ de droite à gauche) et `pourquoi` (b15) : leçon de lecture (décision du 14 décembre). Le piège de b22 est la lecture à l'envers ; ses choix n'ont que des sons bien dits par la voix française.
- Choix de lettres : seulement les 9 lettres vues.

## Ce qui n'est pas écrit, et pourquoi

- Fabriqué en atelier a05 : jumelles د/ذ, points, nom, « où est la lettre ».
- Vrai-faux « Pour dire ذ, le bout de la langue va entre les dents » : même énoncé et même réponse que arabe-lettre-tha b02 (ث). Remplacé par b16 (« Quelle autre lettre se dit ainsi ? » → ث).
- Réécrite au calcul des répétitions : b11 (« دُبّ commence par la lettre ذ », trop proche d'autres vrai-faux « commence par »).
- Un 2e `lis` de syllabes (دُ دَ دِ) : il aurait eu le même fait et le même type que b22.

## Question existante à reprendre (proposition, non modifiée)

`#r1` : les retours disent « dha » juste après « langue entre les dents » ; la voix française dit « da ». Proposé :
```json
{"type": "choix", "difficulte": 2, "prompt": "Pour dire ذ, que fais-tu ?", "choices": [
 {"text": "La langue entre les dents, avec la voix", "correct": true, "feedback": "Oui ! Comme ث, mais avec la voix."},
 {"text": "La langue entre les dents, sans la voix", "correct": false, "feedback": "Sans la voix, c'est ث ! Et ذ ?"},
 {"text": "Les lèvres fermées", "correct": false, "feedback": "Les lèvres fermées ? Pour ذ, où va la langue ?"}]}
```

## Voix arabe (en attente, non écrites)

- La voix française dit ذ comme د (`lettres.json`, oreille « d ») : « Écoute : د ou ذ ? », « ث ou ذ ? », lire ذَهَب, lire ذَ ذِ ذُ.
- dhahab est lu « dahab » dans les énoncés et retours (b12, b13) : à réenregistrer. Les questions « Par quelle lettre commence ce mot ? » ne lisent pas le mot.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
