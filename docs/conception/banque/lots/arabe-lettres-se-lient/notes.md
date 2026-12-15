# Lot de révision : « Les lettres se donnent la main » (`arabe-lettres-se-lient`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 4 (arbre en fleurs), première leçon d'arabe du niveau : les 28 lettres, fatha, kasra, damma ; soukoun et chadda **pas encore vus**. 22 faits, 22 questions (b01 à b22). `#q` (quoi, fait 09), `#r1` (quoi, fait 08), `#r2` (vrai-faux, fait 06) rattachées.*

## Vérifications

- La règle est juste : ا د ذ ر ز و ne se lient jamais à la lettre suivante ; les 22 autres lettres se lient (`lettres.json`, champ `lie`). Les formes بـ ـبـ ـب et le point toujours dessous : exacts.
- **Faits 13 à 22 : la règle appliquée à des mots déjà vus** (`mots.json`), regardés et non lus. Chaque mot a été découpé lettre par lettre : كِتَاب (seul ا lâche), دِيك (د), ذَهَب (ذ), رِيح (ر), زَبِيب (ز), حُوت (و), جَمَل (aucune), دَار (toutes), تُرَاب (ر et ا), ذِرَاع (ذ, ر, ا). Les questions « combien » ne prennent que des mots dont la dernière lettre donne la main (sinon, « la dernière د lâche-t-elle la main ? » serait discutable). Les lettres six-lettres placées **à la fin** d'un mot ne sont jamais proposées en choix.
- Aucun mot affiché n'a de soukoun, de chadda, de tanwin ni de ة ; aucun ne contient la ligature لا (هِلَال, سَلَام écartés). Les voyelles longues (دِيك, حُوت) sont seulement regardées.
- b07 : dans ذَهَب, عِنَب, زَبِيب, حَلِيب, خَشَب, la lettre avant le ب final donne la main ; seul بَاب laisse le dernier ب seul. تُرَاب, سَحَاب, كِتَاب (même cas que بَاب) ne sont pas proposés.

## Répartition

quoi 8 (36 %), qui 4, combien 3, pourquoi 2, complete 2, vrai-faux 2 (1 vrai, 1 faux), intrus 1. Difficultés 6 / 10 / 6.
- quoi dépasse 25 %, comme les lots arabes validés (« dans quel mot… », « quelle lettre… »).
- `pourquoi` (b02, b05) : les deux raisons sont dites mot pour mot par l'histoire (« Pour se tenir… », « C'est lui qui t'aide à la reconnaître »).
- Six questions (b12 à b17) ont la même idée, une par lettre qui lâche la main, chacune sur un autre mot et un autre fait ; énoncés variés exprès.

## Ce qui n'est pas écrit, et pourquoi

- **Faits 03 à 05 (بـ ـبـ ـب) : aucune question écrite.** C'est le modèle fabriqué de l'atelier a11 (« forme », « forme-lettre » : « Au début d'un mot, comment s'écrit ب ? », « Quelle lettre se cache dans cette forme ? »). « Combien de formes a ب dans un mot ? » refusée : « quatre » (avec la forme seule) serait à moitié vrai.
- Vrai-faux « ر / ز / و / ط donne la main à la suivante » : écartés. Avec a06 (« ر et ز donnent la main… »), ha-waw-ya et ص ض ط ظ, ce modèle a déjà donné des répétitions (énoncé presque pareil, même réponse « vrai » ou « faux »). Ici, une seule question par lettre, en choix, avec une réponse différente à chaque fois.
- Fait « le premier ب tient la main de l'alif » (retour de `#q`) : un vrai-faux aurait répété b06 (même mot, même forme) ; retiré.
- « Que veut dire بَاب ? » : déjà dans arabe-02-lettre-ba.
- Rien sur بَيْت (la situation de la leçon) : il porte un soukoun, pas encore appris.

## Questions existantes

`#q`, `#r1`, `#r2` : conformes, rien à réécrire. `#r1` n'a que deux mauvaises réponses (format des leçons).
- Au Scénario (pas une question) : la situation affiche **بَيْت**, avec un soukoun, deux leçons avant le soukoun. Proposé : « {enfant}, Papa écrit جَبَل sur une feuille. Tu connais ب… mais elle n'a pas la même forme ! » (جَبَل, la montagne, `mots.json` : ب au milieu, ـبـ). Même remarque pour le conseil aux parents (« Écrivez بَيْت en grand » → « Écrivez جَبَل en grand »).

## Voix arabe

Aucune question de ce lot ne s'écoute : elles se regardent. Rien en attente. (L'écoute de la forme d'une lettre n'existe pas.)

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix, chacune avec son retour ; faits cités existants, `verifie`, niveau 4 ; aucun soukoun, chadda, tanwin ni ة ; tous les mots arabes affichés sont dans `mots.json` ; ressemblance calculée **par PostgreSQL** (pg_trgm, même `normaliser` que `0001_banque.sql`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots (ceux du niveau 4 en cours compris), le pilote, toutes les `#q`/`#r` des leçons et `assets/arabe/questions.json` : aucune répétition, aucune paire proche (≥ 0,38). Versement essayé hors du dépôt (`verser_lot.py`, copie dans un dossier de travail) : sans erreur.
