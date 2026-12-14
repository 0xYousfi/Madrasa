# Lot de révision : « Les lettres ج ح خ » (`arabe-lettres-jim-ha-kha`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 2, 7e étape : lettres connues ا ب ت ث ج ح خ, fatha, kasra, damma. 15 faits, 29 questions (b01 à b29). `#q` (quoi, fait 04), `#r1` (sens, fait 06), `#r2` (vrai-faux, fait 14) rattachées.*

## Vérifications

- Formes et points : comme `lettres.json` (famille « crochet » ; ج 1 point, ح 0, خ 1 dessus). Le point de ج est dit « dans son ventre », jamais « dessus » ni « dessous » (règle de l'atelier).
- Sons décrits : ح souffle fort de la gorge serrée (pharyngale sourde), خ qui frotte dans la gorge : justes. On ne questionne que la **description**, jamais l'écoute.
- جَمَل, حَلِيب, خُبْز : voyelles relues (soukoun de خُبْز jamais questionné, niveau 4).
- **Transcriptions** : la banque écrit comme l'appli (`mots.json`) : djim, djamal, khoubz. **À harmoniser dans la leçon (Scénario)** : « jim » → « djim », « jamal » → « djamal » (histoire, `#q`, `#r1`), « khubz » → « khoubz » (histoire). La voix française lit « jim » et « khubz » de travers.

## Répartition

vrai-faux 11 (37 % ; 7 vrais, 4 faux), quoi 5, situation 5, qui 2, sens 2, complete 2, pourquoi 1, ou-quand 1. Difficultés 10 / 10 / 9.
- Le vrai-faux dépasse 25 %, comme dans les lots arabes du niveau 1 validés : c'est la forme la plus sûre sur les points et les sons décrits.
- `pourquoi` (b02) : leçon de lecture (décision du 14 décembre) ; la raison est dite mot pour mot (« Une seule forme, et le point change de place »).
- `ou-quand` (b05, « Où est le point de ج ? ») : la place du point ; à retyper `quoi` si l'administrateur préfère.
- Les choix de lettres ne prennent que les 7 lettres déjà vues (`assets/path.json`).

## Ce qui n'est pas écrit, et pourquoi

- Fabriqué ou déjà en atelier a04 : combien de points, jumelles, nom de la lettre, « ج ح خ ont la même forme. Laquelle ? » (a04-16), « J'enlève le point de خ » (a04-20), « Je mets le point de خ dans son ventre » (a04-21).
- **Retirée au calcul des répétitions** : « Quelle lettre a un point dans son ventre ? » (même énoncé et même réponse ج que a04-21). Réécrites pour la même raison : b10 (proche de arabe-voyelles b04), b22.
- Pas d'intruse : la famille n'a que 3 lettres, il faudrait 5 mauvaises réponses.
- Les questions « Par quelle lettre commence ce mot ? » montrent le mot sans le lire (pas de transcription dans l'énoncé).

## Voix arabe (en attente, non écrites)

- Écoute et touche : ج, ح ou خ ; « Écoute : ha ou kha ? » ; la syllabe entendue (جَ حِ خُ).
- **Lis** : جَمَل, حَلِيب, خُبْز et les syllabes جَ جِ جُ, حَ…, خَ… (« dja », « ha », « kha » seraient lus « ja », « a », « ka »). Le type `lis` est donc absent de ce lot.
- Dans les énoncés et les retours écrits, la voix française lit mal halib (« alib »), khoubz (« koubz »), kha et ha : à réenregistrer avec la voix arabe, comme `#r2`.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
