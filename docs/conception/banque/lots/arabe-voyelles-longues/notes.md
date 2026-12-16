# Lot de révision : « Les voyelles longues » (`arabe-voyelles-longues`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 5 (arbre en fruits), première leçon d'arabe du niveau : les 28 lettres, fatha, kasra, damma, les formes liées, le soukoun et la chadda ; **ا و ي qui allongent arrivent ici**. 20 faits, 33 questions (b01 à b33). `#q` (quoi, fait 09), `#r1` (lis, fait 02), `#r2` (vrai-faux, fait 08) rattachées.*

## Vérifications

- La règle est juste pour l'enfant : fatha + ا, kasra + ي, damma + و donnent un son long (madd naturel). Rien sur les 2, 4 ou 6 temps.
- **Faits 11 à 20 : la règle appliquée à des mots déjà vus** (`mots.json`), découpés lettre par lettre : تِين, حُوت, كِتَاب, دِيك, سُوق, دَار, ثُوم, حَلِيب, سَلَام (un seul son long chacun, la lettre qui allonge sans voyelle, juste après la bonne voyelle) ; قَلَم (aucun son long).
- **Jamais de diphtongue** : بَيْت, لَيْمُون, زَيْتُون, عَيْن, ثَوْب (ي ou و avec un soukoun après une fatha : « ay », « aw », pas un son long) ne sont ni affichés ni proposés. Pas de mot qui commence par أ / إ (l'alif y porte la hamza, il n'allonge rien). Pas de ة, de tanwin, de ال ni de petit alif.
- Les choix « lis » suivent l'écriture de `mots.json` (« tine », « hout », « kitab »…). Les mauvais choix changent une voyelle, lisent à l'envers, ajoutent une voyelle à la dernière lettre, ou donnent une voyelle à la lettre qui allonge (« tayna », « hawata »). **Aucun choix ne diffère seulement par la longueur** (« tine » / « tin ») : la voix française les dirait pareil.
- Les mauvais choix des questions « quoi » et « intrus » ont été vérifiés un par un : aucun n'a le son long demandé. b26 piège exprès avec قَلَم et جَمَل (des fatha, mais pas de ا).

## Répartition

lis 9 (27 %), quoi 6, vrai-faux 5 (3 vrais, 2 faux sur des détails de lecture), qui 3, situation 3, pourquoi 3, combien 1, complete 1, sens 1, intrus 1. Difficultés 11 / 13 / 9.
- `lis` dépasse 25 % : accepté (décision du 14 décembre : « lis » dans les leçons où lire est le sujet). `pourquoi` (b16, b30, b31) : la raison est la règle de la leçon, vue sur un mot.

## Ce qui n'est pas écrit, et pourquoi

- « Dans ce mot, quelle lettre allonge le son ? », « Touche la syllabe avec une voyelle longue / courte » : modèles fabriqués de l'atelier a14 (`qui-allonge`, `longue`). b24 à b26 font l'inverse (choisir le mot parmi six) : **au Pédagogue**, à garder ou à laisser à l'atelier.
- Lire une syllabe courte (بَ → « ba ») : modèle 5 de l'atelier (« Lis la syllabe »).
- Lire فِيل, « Que veut dire بَاب / فِيل ? » : déjà dans arabe-lettres-ayn-ghayn-fa-qaf (b15 à b17) et arabe-02-lettre-ba (b05, b08).
- تَاج : `mots.json` écrit « taj », alors que la décision du 15 décembre écrit ج « dj » (« djim », « djamal ») ; laissé de côté. **À corriger dans `mots.json`** : تَاج « tadj », تَاجِر « tadjir ».
- ثُوم, حُوت, حَلِيب, سُوق : lus des yeux seulement (voir « Voix arabe »).

## Questions existantes

`#q`, `#r1`, `#r2` : conformes (`#r1` n'a que deux mauvaises réponses, comme le format des leçons). Rien à réécrire.
- Au Scénario (pas une question) : la source dit « À faire vérifier par l'enseignant » ; c'est vérifié, la note peut devenir « Vérifié par l'Enseignant d'arabe (15 décembre 2026) ».

## Pour l'Architecte

- `sens_revises` (`ateliers.json`) : ajouter **نُور** (b15 demande son sens), pour que l'atelier ne le tire plus en « sens ».

## Voix arabe (en attente, non écrites)

- **La voix française ne fait pas durer les voyelles** : « ba » et « baa », « bi » et « bii » se disent pareil. En attente : toute écoute « long ou court ? », « Écoute : quelle syllabe ? » (بَ / بَا), la dictée d'une syllabe longue, « Écoute : quel mot ? » entre un mot à son long et un mot à son court.
- Dans les questions écrites ici, aucun énoncé ne fait entendre « baa » : la syllabe est affichée (b10) ou décrite (« pour que le « i » dure », b13). Les choix de b04, b05 et `#r1` disent « long » ou « court » en toutes lettres : ils restent distincts à l'oreille.
- حُوت, حَلِيب (ح dit « a »), ثُوم (ث dit « t »), سُوق (ق dit « k ») : à ne jamais mettre dans une écoute avant les enregistrements.
- L'histoire (« Écoute : ba, puis baa. Tu entends la différence ? ») et la vidéo : **à enregistrer avec la voix arabe**, sinon l'enfant n'entend aucune différence.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix, chacune avec son retour ; faits cités existants, `verifie`, niveau 5 ; aucun tanwin, ة ni petit alif ; mots arabes tous dans `mots.json` (sauf la syllabe تَا, dans deux retours) ; ressemblance calculée par PostgreSQL (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 et réponse ≥ 0,5) contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` **et les autres questions du lot** : aucune répétition. Deux répétitions trouvées en route et réécrites (b27 ~ `#r2`, b20 ~ atelier a18-04). Paire proche gardée : b15 ~ coran-ad-duha `#r1` (énoncé 0,44, autre mot, autre fait). Versement essayé hors du dépôt (`verser_lot.py`, puis chargé dans une base de test avec 0001 à 0003 et `0001_existant.sql`) : sans erreur, 33 questions « à valider ».
