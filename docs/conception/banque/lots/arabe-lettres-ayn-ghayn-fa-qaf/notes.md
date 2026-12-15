# Lot de révision : « Les lettres ع غ ف ق » (`arabe-lettres-ayn-ghayn-fa-qaf`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 3 (jeune arbre), 14e étape : 21 lettres connues (jusqu'à ق, sans ك ل م ن ه و ي), fatha, kasra, damma. 17 faits, 27 questions (b01 à b27). `#q` (sens, fait 09), `#r1` (sens, fait 12), `#r2` (vrai-faux, fait 05) rattachées.*

## Vérifications

- Formes : غ a la forme de ع, avec un point **au-dessus** ; ف une petite boucle et un point ; ق une boucle plus ronde et deux points. Comme `lettres.json`. L'histoire ne décrit pas la forme de ع : aucune question ne la demande.
- Sons décrits (jamais écoutés) : ع vient de la gorge ; غ gratte comme le r français (r uvulaire) : juste pour un enfant français. **Au comité** : en tajwid, ع sort du **milieu** de la gorge (le fond, c'est ء et ه). « Le fond de la gorge » reste une image d'enfant ; elle est questionnée en b01 et b02. Pour ne pas fâcher plus tard, aucune mauvaise réponse de ه (lot ه و ي) ne dit « le fond de la gorge ».
- عِنَب, غَيْمَة, فِيل, قَمَر : voyelles relues, sens sûrs. غَيْمَة n'est pas dans `mots.json` (mot en ة) : à ajouter si l'atelier doit l'utiliser.
- **Fait 15** (فِيل se lit « fil ») : lecture donnée par l'histoire. Le ي long (niveau 5) n'est jamais questionné à part.
- **Faits 16** (فَ فِ فُ) **et 17** (ف se lie à la lettre suivante) : pas dits dans l'histoire ; lecture des lettres vues et liaison visible dans فِيل (`lettres.json`). **Au comité**, comme au niveau 2.
- **Écriture** (décision du 15 décembre) : la banque écrit « ayn » comme `lettres.json`. L'histoire écrit « 'ayn » et « 'inab » : proposé au Scénario « (ayn) » et « (inab) » comme `lettres.json` et `mots.json` (ou garder l'apostrophe partout : au porteur du projet).

## Répartition

vrai-faux 7 (26 % ; 4 vrais, 3 faux), quoi 5, qui 5, situation 4, sens 2, lis 2, pourquoi 1, complete 1. Difficultés 9 / 10 / 8.
- `lis` : فِيل (« fil ») et فِ فُ فَ de droite à gauche. Que le son f, que la voix française dit bien. Les mauvais choix ne sont que des mots ou des syllabes aux sons sûrs (tin, bab, samak, chams, tamr).
- `pourquoi` (b20) : la raison se voit (deux points, ف n'en a qu'un).
- Choix de lettres : seulement les 21 lettres vues ; ح et خ jamais en mauvaise réponse quand l'énoncé parle de la gorge (elles en viennent aussi : ce serait à moitié vrai).

## Ce qui n'est pas écrit, et pourquoi

- Fabriqué en atelier a08 : points, place du point, nom, devinette, jumelles ف / ق et ع / غ, intruse.
- Vrai-faux « Le son de ع vient du fond de la gorge » : retiré, trop proche de arabe-lettres-jim-ha-kha b23 (ح, même réponse).
- Réécrites au calcul des répétitions : b20 (« pourquoi », trop proche du lot ص ض ط ظ), b27 (liaison).
- Mots du Coran (قَمَر, فِيل → al-Fil) : seulement dans le conseil aux parents, jamais questionnés ici.

## Questions existantes

`#q`, `#r1`, `#r2` : conformes, rien à réécrire. `#r2` décrit le son, il ne le fait pas entendre.

## Pour l'Architecte

- `ateliers.json`, `sens_revises` : ajouter عِنَب et غَيْمَة (b03 et b11). قَمَر y est déjà.
- `lettres.json`, `forme` de ف : « une petite tête ronde » ; la leçon dit « une petite boucle ».

## Voix arabe (en attente, non écrites)

- ع, غ, ق : aucun son juste avec la voix française (ع → « a », ق → « k », غ → « g »). En attente : écoute ع / ء, غ / خ, ق / ك ; lire عِنَب, غَيْمَة, قَمَر ; lire les syllabes de ع, غ, ق.
- Énoncés et retours qui écrivent « ghayn », « qaf », « ayn » (b24) et `#r2` : à réenregistrer avec la voix arabe pour les noms.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
