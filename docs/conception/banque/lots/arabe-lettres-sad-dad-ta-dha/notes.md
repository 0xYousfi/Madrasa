# Lot de révision : « Les lettres ص ض ط ظ » (`arabe-lettres-sad-dad-ta-dha`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 3 (jeune arbre), 7e étape : lettres connues ا ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ (17), fatha, kasra, damma. 17 faits, 33 questions (b01 à b33). `#q` (sens, fait 08), `#r1` (sens, fait 12), `#r2` (vrai-faux, faits 02 et 01) rattachées.*

## Vérifications

- Formes : ص une petite boucle et une dent ; ض la même avec un point **au-dessus** ; ط une boucle et un bâton ; ظ la même avec un point au-dessus. Comme `lettres.json` (points, place, familles « boucle-dent » et « boucle-bâton »).
- صُنْدُوق (la boîte), ضِفْدَع (la grenouille ; on dit aussi ḍifdiʿ), طَبْل (le tambour), ظَرْف (l'enveloppe) : voyelles relues, sens sûrs, comme `mots.json`. Soukoun jamais questionné (niveau 4).
- Noms écrits comme `lettres.json` (décision du 15 décembre) : sad, dad, ta, dha. **Attention** : `lettres.json` nomme ط « ta », comme ت, et la voix française les dit pareil. Aucune question ne demande le nom de ط. Au comité : écrire « ṭa » ou « ta lourd » ?
- **Fait 17** (ص ض ط ظ se lient à la lettre suivante) : pas dit dans l'histoire, mais visible dans les quatre mots montrés (`lettres.json` : `lie: true`). Une seule question (b33, vrai). **Au comité**, comme les faits de lecture du niveau 2.
- **« La bouche bien ronde »** (histoire et retour de `#r2`) : arrondir les lèvres sur les lettres lourdes est une faute connue en tajwid (le son devient « ou »). La lourdeur vient de l'arrière de la langue qui monte. Ce n'est jamais questionné (fait 02, `ne_dit_pas`). **Au comité et au Scénario** : dire plutôt « la bouche bien pleine » ou « une voix grave ».

## Répartition

quoi 9 (27 %), vrai-faux 9 (27 % ; 7 vrais, 2 faux), qui 5, situation 5, complete 2, sens 2, pourquoi 1. Difficultés 11 / 12 / 10.
- Plus de 25 % pour quoi et vrai-faux, comme les lots arabes validés du niveau 2. Le lot est entièrement **à l'œil** (formes, points, familles, mots) : aucune question ne demande d'entendre ou de lire à voix haute une lettre lourde.
- `pourquoi` (b07) : la raison se voit sur la lettre (pas de point → ص).
- Choix de lettres : seulement les 17 lettres vues (`assets/path.json`, vérifié par le script). Les mauvais mots viennent des leçons d'arabe déjà faites (سَمَك, شَمْس, تَمْر, تِين, دُبّ, ذَهَب, بَاب, بَيْت, جَمَل).

## Ce qui n'est pas écrit, et pourquoi

- Fabriqué en atelier a07 : combien de points, où est le point, nom de la lettre, devinette, jumelles, intruse, ordre. Pas de « ص n'a aucun point » en vrai-faux : c'est mot pour mot le vrai-faux fabriqué de l'atelier.
- Pas d'intruse écrite : la famille « lourde » n'a que 4 lettres, il faudrait 5 mauvaises réponses.
- Les paires légère / lourde (س ص, د ض, ت ط, ذ ظ) : seulement dans le conseil aux parents, et ce sont des paires **de son**. À écrire quand la voix arabe sera là.
- Réécrite au calcul des répétitions : b05 (« À quoi ressemble ص ? », trop proche de a03-17 sur la damma). La « pourquoi » (b07) et le vrai-faux de liaison (b33) ont fait réécrire leurs voisins du lot ع غ ف ق.

## Question existante à reprendre (proposition, non modifiée)

`#r2` : le retour reprend « la bouche ronde » (voir plus haut). Proposé :
```json
{"type": "vrai_faux", "difficulte": 3, "prompt": "On dit les lettres ص ض ط ظ avec une petite voix fine.", "vrai": false,
 "feedback": "C'est faux : ces lettres sont lourdes. On les dit avec une grosse voix."}
```
Rattachement inchangé (faits 02 et 01, `vrai-faux`).

## Pour l'Architecte (fichiers que ce lot ne touche pas)

- `assets/arabe/ateliers.json`, `sens_revises` : ajouter صُنْدُوق et ظَرْف (leur sens est maintenant demandé en révision, b10 et b26). طَبْل y est déjà.
- `lettres.json`, champ `forme` de ص : « une boucle couchée », alors que la leçon dit « une petite boucle et une dent ». La devinette de l'atelier utilisera l'autre image.

## Voix arabe (en attente, non écrites)

- La voix française dit ص comme س, ض comme د, ط comme ت, ظ comme ذ (`lettres.json`, oreille) : **toute** écoute (« Écoute : س ou ص ? », « ت ou ط ? »), la lecture de صُنْدُوق, ضِفْدَع, طَبْل, ظَرْف et des syllabes صَ ضِ طُ ظَ… Le type `lis` est donc absent de ce lot.
- Les énoncés ne donnent pas de transcription des mots (la voix lirait « difda », « tabl » à la française). `#q`, `#r1` (« tabl ») et `#r2` : à réenregistrer avec la voix arabe pour les mots arabes.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
