# Lot de révision : « Les lettres ه و ي » (`arabe-lettres-ha-waw-ya`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 3 (jeune arbre), 26e étape : les 28 lettres, fatha, kasra, damma. 16 faits, 26 questions (b01 à b26). `#q` (combien, fait 08), `#r1` (sens, fait 06), `#r2` (vrai-faux, fait 12) rattachées.*

## Vérifications

- Formes : ه un petit rond, comme un œil (forme seule) ; و une petite boucle et une queue qui descend ; ي un bol qui ondule, deux points en dessous. Comme `lettres.json`.
- Ordre : ه و ي sont bien les trois dernières lettres, ي la dernière (ordre habituel des écoles).
- هِلَال (le croissant de lune), وَرْدَة (la rose), يَمَامَة (la colombe) : voyelles relues, sens sûrs. وَرْدَة et يَمَامَة ne sont pas dans `mots.json` (mots en ة). **Synonyme** : `mots.json` a حَمَامَة, « la colombe » aussi : jamais avec يَمَامَة dans un même choix. « La lune » (قَمَر) n'est jamais une mauvaise réponse pour هِلَال : ce serait à moitié vrai.
- **Fait 14** (syllabes de ي), **fait 15** (و ne se lie jamais, comme د ذ ر ز, visible dans وَرْدَة) et **fait 16** (ن et ي sont deux bols : deux phrases de deux histoires) : **au comité**.
- Son de ه décrit (« un h léger, un souffle »), jamais écouté. Aucune mauvaise réponse ne dit « du fond de la gorge » (c'est en fait le point de sortie de ه en tajwid).

## Répartition

quoi 8 (31 %), qui 5, vrai-faux 5 (19 % ; 3 vrais, 2 faux), situation 3, sens 2, pourquoi 1, complete 1, lis 1. Difficultés 10 / 8 / 8.
- quoi dépasse 25 % (forme, sens du son, fin de l'alphabet), comme les lots arabes validés.
- `lis` : seulement يُ يِ يَ (son y, bien dit par la voix française).
- `pourquoi` (b16) : la raison se voit (les points de ي sont dessous, ceux de ت dessus).

## Ce qui n'est pas écrit, et pourquoi

- Fabriqué en atelier a10 : points, nom, devinette, jumelles, intruse, ordre de l'alphabet (« Qui vient après ? »).
- Vrai-faux « ه و ي sont les trois dernières lettres » : trop proche de `#r2` (« ي est la dernière lettre », même réponse). Écrit en choix (b22).
- Réécrite au calcul des répétitions : b02 (« À quoi ressemble ه ? », trop proche de arabe-soukoun-chadda `#r1`, « À un petit rond »).
- Syllabes de و : `lettres.json` les écrit « oua, oui, ouou » (pour la voix), pas une écriture pour l'enfant ; non écrites.
- « 28 lettres » : seulement dans le conseil aux parents.

## Questions existantes

`#q`, `#r1`, `#r2` : conformes, rien à réécrire. `#q` est le modèle « points » de l'atelier, mais dans la réserve leçon : sans conflit de clé.
- Au Scénario (conseil aux parents, jamais questionné) : « Dans هِلَال, le premier mot du jeûne et de l'Aïd » est obscur. Proposé : « Le هِلَال, le croissant, annonce le début du Ramadan et l'Aïd. »

## Pour l'Architecte

- `ateliers.json`, `sens_revises` : ajouter هِلَال et يَمَامَة (b05 et b17). وَرْدَة y est déjà.

## Voix arabe (en attente, non écrites)

- ه : la voix française ne dit pas le h (`lettres.json` : oreille « a ») ; هَ هِ هُ seraient lus « a, i, ou ». En attente : écoute ه / ح, lire هِلَال et les syllabes de ه.
- وَرْدَة et يَمَامَة : à lire avec la voix arabe (« warda » risque « varda »). `#r1` (« warda ») à réenregistrer.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
