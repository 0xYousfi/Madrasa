# Lot de révision : « Lire des syllabes » (`arabe-syllabes`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 4 (arbre en fleurs), après « Les lettres se donnent la main » : les 28 lettres, fatha, kasra, damma, les formes liées ; soukoun et chadda **pas encore vus**. 10 faits, 19 questions (b01 à b19). `#q` (sens, fait 03), `#r1` (sens, fait 05), `#r2` (vrai-faux, fait 08) rattachées.*

## Vérifications

- كَتَبَ (il a écrit), جَلَسَ (il s'est assis), ذَهَبَ (il est parti) : voyelles et sens exacts ; les trois sont dans `mots.json` (thème « lecons »). Chaque lettre porte une fatha (fait 10 : se voit, et la note de la source le dit).
- **Piège écarté : ذَهَبَ (il est parti) et ذَهَب (l'or, `mots.json`, niveau 2)** ne diffèrent que par la fatha finale. ذَهَب n'est jamais proposé avec ذَهَبَ, et « l'or » n'est jamais une mauvaise réponse pour ذَهَبَ.
- أَكَلَ (il a mangé) sert de mauvais choix : c'est le seul autre verbe de `mots.json`. Les autres mauvais choix arabes sont des mots vus (كِتَاب, قَلَم, جَمَل, جَبَل, جَرَس, ذِرَاع, خَشَب), chacun avec son sens dans le retour.
- Aucun mot affiché n'a de soukoun, de chadda, de tanwin ni de ة.

## Répartition

situation 4, complete 4, quoi 4, vrai-faux 3 (2 vrais, 1 faux), lis 2, sens 1, combien 1. Difficultés 8 / 6 / 5.
- `lis` (b05, b06) : lire de droite à gauche, syllabe par syllabe ; les pièges sont la lecture à l'envers et une autre voyelle. Pas le modèle fabriqué « lire un mot » (3 sons d'autres mots).
- Les « complete » (b07 à b09) ne demandent jamais la même syllabe : بَ, لَ, ذَ.

## Ce qui n'est pas écrit, et pourquoi

- « Pourquoi les lettres changent-elles de forme ? » : écrite dans le lot « Les lettres se donnent la main » ; ici, elle répéterait `#r2` et ce lot.
- « Où est لَ dans جَلَسَ ? », « Par quelle syllabe commence… ? » : modèles fabriqués de l'atelier a12 (« place », « son-debut »).
- « Combien de lettres lâchent la main dans ذَهَبَ ? » : la liaison vient de la leçon d'avant, pas de celle-ci.
- b09 : دَ n'est pas proposé à côté de ذَ (la voix française les dit pareil).

## Questions existantes

`#q`, `#r1`, `#r2` : conformes, rien à réécrire.
- **Au Scénario, conseil aux parents à corriger** : « Ces trois verbes reviennent souvent dans le Coran » est inexact pour جَلَسَ. La racine ج ل س n'est qu'une fois dans le Coran, et seulement en nom (الْمَجَالِس, 58:11) ; le verbe جَلَسَ n'y est pas (corpus.quran.com, dictionnaire, racine jls). Proposé : « كَتَبَ et ذَهَبَ reviennent souvent dans le Coran. » Jamais questionné.

## Pour l'Architecte

- `ateliers.json`, `sens_revises` : ajouter ذَهَبَ (b01). جَلَسَ y est déjà ; كَتَبَ n'est demandé qu'en leçon (`#q`).

## Voix arabe (en attente, non écrites)

- **ذَهَبَ** : la voix française dit ذ comme د et ne dit pas ه (`lettres.json`, oreille « d » et « a ») : « dhahaba » deviendrait « da-a-ba ». En attente : « Lis ذَهَبَ », « Écoute : quel mot ? » sur les trois verbes, et la dictée de ذَهَبَ. Les questions écrites ici sur ذَهَبَ se lisent des yeux et n'écrivent pas « dhahaba ».
- L'histoire de la leçon dit « ذَ (dha), هَ (ha) » : à réenregistrer avec la voix arabe.

## Vérification par script

Comme le lot « Les lettres se donnent la main » : JSON, phrases de 15 mots au plus, clés uniques, 5 ou 6 mauvaises réponses avec retour, faits `verifie` de niveau 4, aucun signe pas encore vu, mots arabes tous dans `mots.json`, ressemblance par PostgreSQL (pg_trgm, `normaliser`) contre toute la banque connue : aucune répétition. b02 était trop proche de arabe-lettres-dal-dhal `#q` (« Quel mot veut dire l'or ? » → ذَهَب : la base ignore les voyelles, donc ذَهَبَ et ذَهَب comptent comme la même réponse) : énoncé réécrit. Versement essayé hors du dépôt : sans erreur.
