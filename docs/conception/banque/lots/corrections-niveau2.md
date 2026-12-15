# Corrections du niveau 2 après la relecture de l'administrateur

*Rôles Scénario, Sources, Pédagogue et Enseignant d'arabe, 15 décembre 2026. L'administrateur a accepté toutes les réécritures proposées dans les `notes.md` des lots du niveau 2. Elles sont appliquées dans les leçons (`assets/lessons/`), avec le texte des notes. Une seule a été ajustée, à cause d'une règle (Ibrahim `#r1`, voir plus bas). `coran-souleymane-fourmi` et `sira-04-al-amin` ne sont pas touchées.*

## 1. Questions réécrites, leçon par leçon

| Leçon | Champ | Avant | Après | `rattacher` (lot) |
| --- | --- | --- | --- | --- |
| `coran-ibrahim-pere` | `question` (`#q`) | « Le père d'Ibrahim se fâche très fort. Que lui répond Ibrahim ? » ; mauvaises réponses « Bismillah », « Al-hamdu lillah » (paroles prêtées à Ibrahim) | « Quelqu'un se fâche très fort contre toi. Que peux-tu répondre, comme Ibrahim à son père ? » ; « « Tu es méchant ! » », « « Paix sur toi » » (bonne), « « Laisse-moi tranquille ! » » ; retours des notes | faits 07, 09 `parole` → **11, 07 `situation`** |
| `coran-ibrahim-pere` | `revision[0]` (`#r1`) | Choix « Comment Ibrahim appelait-il son père, avec douceur ? » (« Ô mon ami », « Ô mon peuple ») | Vrai/faux VRAI : « Ibrahim appelait son père : « Ô mon cher père ! » » ; retour « C'est vrai : il le lui a dit plusieurs fois, avec douceur. » | 03 `parole` → **03 `vrai-faux`** |
| `coran-an-nas` | `revision[1]` (`#r2`) | « Dans le Coran, la petite voix qui pousse à mal faire s'appelle le chuchoteur. » | « La sourate an-Nas parle du chuchoteur, qui souffle de mauvaises idées dans les cœurs. » (vrai) ; retour « C'est vrai ! Et quand on se souvient d'Allah, il recule. » | 05 `vrai-faux` (clé inchangée) ; fait 06 ajouté en second, comme le proposent les notes |
| `coran-al-falaq` | `revision[0]` (`#r1`) | Choix « Dans al-Falaq, contre quoi… ? » (« la grosse chaleur de l'été », « le grand froid de l'hiver » : à moitié vraies) | Vrai/faux VRAI : « La nuit devient très noire. Avec al-Falaq, on demande à Allah de nous protéger de son mal. » | 05 `quoi` → **05 `vrai-faux`** |
| `sira-jeune-berger` | `revision[1]` (`#r2`) | Vrai/faux FAUX « Selon le Prophète ﷺ, aucun autre prophète n'a gardé de moutons. » | Vrai/faux VRAI : « Le Prophète ﷺ a dit que tous les prophètes envoyés par Allah ont gardé des moutons. » | 03 `vrai-faux` (inchangé) |
| `bon-caractere-aider-maison` | `revision[0]` (`#r1`) | Choix « D'après 'Aïcha, qu'est-ce que le Prophète ﷺ réparait lui-même ? » (« Sa maison en pierre »…) | Vrai/faux VRAI : « 'Aïcha a raconté que le Prophète ﷺ réparait lui-même ses sandales. » | 04 `quoi` → **04 `vrai-faux`** |
| `bon-caractere-aider-maison` | `question` (`#q`), 2e choix | Retour « … Le Prophète ﷺ, lui, aidait sa famille. Et toi ? » | « C'est bien d'aider quand on te le demande ! Et si tu aidais sans attendre ? » | inchangé |
| `bon-caractere-respecter-parents` | `revision[0]` (`#r1`) | « Combien de fois le Prophète ﷺ a-t-il dit « ta mère » ? » (« Une fois », « Dix fois ») | « Dans la phrase à retenir de « Respecter ses parents », combien de fois dit-on « ta mère » ? » ; « Trois fois » (bonne), « Une fois », « Deux fois » | 02, 01 `combien` (inchangé) |
| `creation-eau-vie` | `revision[1]` (`#r2`), retour | « C'est vrai : à peu près ce que tiennent deux mains jointes ! » | « C'est vrai : le Prophète ﷺ prenait très peu d'eau pour ses ablutions. » | inchangé |
| `arabe-lettres-dal-dhal` | `revision[0]` (`#r1`) | Retours « … avec la voix : dha. » et « … on ne peut pas dire dha. … » | « Oui ! Comme ث, mais avec la voix. » et « Les lèvres fermées ? Pour ذ, où va la langue ? » | 09, 08 `situation` (inchangé) |

**Ajustement (règle des répétitions)** : Ibrahim `#r1` proposé « Ibrahim appelait son père **avec douceur** : « Ô mon cher père ! » » répétait `coran-ibrahim-pere#b06` (« Ibrahim a parlé à son père avec douceur. », vrai) : énoncé 0,56, même réponse. « avec douceur » est retiré de l'énoncé et reste dans le retour (b06 : 0,33).

**À faire dans la base (accepté avec les réécritures, non fait ici)** : les notes disaient « si elle est acceptée, retirer b08 » et « retirer b02 ». `coran-ibrahim-pere#b08` a la même clé que le nouveau `#q` (fait 11, `situation`) et `#b02` la même clé que le nouveau `#r1` (fait 03, `vrai-faux`), avec une ressemblance de 0,54 et la même réponse « vrai ». Elles restent dans `questions.json` (comme le pilote b10 et sira-naissance b07) et doivent passer « refusee » dans le prochain versement.

## 2. L'histoire d'an-Nas (traduction Hamidullah)

Vérifié dans `assets/quran/traduction_fr/114.json` et `assets/quran/cites/traduction_fr.json` (« Sourate an-Nas (114), versets 1-6 ») : verset 4 « contre le mal du mauvais conseiller, furtif, ».

| Avant | Après |
| --- | --- |
| « Cette petite voix qui pousse à mal faire, le Coran l'appelle le chuchoteur. » | « Cette petite voix pousse à mal faire. Le Coran l'appelle le « mauvais conseiller, furtif ». En arabe, son nom est al-waswas : le chuchoteur. » |
| « Contre quoi ? Contre le chuchoteur, qui souffle de mauvaises idées dans les cœurs. » | « Contre quoi ? Contre le mal de ce conseiller, qui souffle de mauvaises idées dans les cœurs. » |

- Entre guillemets : seulement les mots de Hamidullah (« mauvais conseiller, furtif »). L'article « le » reste dehors parce que le verset dit « du ».
- « Chuchoteur » reste, mais comme **sens du mot arabe** al-waswas, comme le proposaient les notes, et plus comme le mot du Coran. Sans lui, le nouveau `#r2`, le retour de `#q` (« le chuchoteur recule ») et les questions b du lot n'auraient plus d'appui dans l'histoire.
- La première phrase a été coupée en deux : sinon, elle faisait 16 mots en comptant « l'appelle » pour deux. Toutes les phrases font 15 mots au plus. L'histoire fait 109 mots (130 au plus).
- Non touchée : la note de la source 114:1-6 (« contre le mal du chuchoteur (al-waswas al-khannas) »). Le comité peut la mettre en traduction Hamidullah.

## 3. Écriture de l'arabe (niveau 2)

On a cherché dans les 21 leçons du niveau 2 (champs affichés : histoire, situation, texte de l'image, question, révision, notes des sources ; pas les `id` ni les noms de vidéo). Seules deux leçons étaient concernées.

| Leçon | Changement | Forme gardée |
| --- | --- | --- |
| `arabe-lettres-jim-ha-kha` | jim → **djim**, jamal → **djamal**, khubz → **khoubz** (histoire, texte de l'image, note, retour de `#q`, `#r1`, retour de `#r2`) | celle qu'a acceptée l'administrateur, comme `mots.json` et les lots. **Attention** : `lettres.json` (champ `nom`), `ateliers.json` et `assets/arabe/questions.json` écrivent encore « jim » (à l'Architecte, si on veut tout harmoniser). |
| `arabe-lettres-ra-zay-sin-shin` | sine → **sin**, chine → **chin** (histoire), shin → **chin** (texte de l'image, note) | **celle de `assets/arabe/lettres.json`** (`nom` : « sin », « chin »), différente de « sine/chine » ; c'est aussi la forme des ateliers. La voix garde « sine » et « chine » (seulement le champ `dit`) : `tools/voix/questions.py` apprend « sin » → « sine » de ce script. |

## 4. Voix et vidéos à refaire

| Fichier | Changement | À refaire |
| --- | --- | --- |
| `tools/voix/coran-an-nas.json` | répliques 02 et 05 : `ecrit` **et** `dit` (histoire). Dans `dit`, al-waswas est écrit « al-wasswass » pour la voix française, sans guillemets. | **Voix 02 et 05 à réenregistrer** (« al-waswas » : voix arabe ou enregistrement de préférence) ; **vidéo `coran-an-nas`** (`tools/videos/v_pousse_1.py`, `plan_nas`) à refaire : sous-titres et durée du plan 02. |
| `tools/voix/coran-ibrahim-pere.json` | réplique 15 (la question) : `ecrit` et `dit` | **Voix 15 à réenregistrer** ; **vidéo `coran-ibrahim-pere`** à refaire : carte de question mise à jour dans `tools/videos/v_pousse_2.py` (`plan_ibrahim`, plan 07). |
| `tools/voix/arabe-lettres-jim-ha-kha.json` | répliques 03, 04, 05, 11 : `ecrit` seulement (djim, djamal, khoubz) ; `dit` déjà juste | voix : rien ; **vidéo `arabe-lettres-jim-ha-kha`** à refaire (sous-titres ; étiquette « djim » dans `tools/videos/v_lettres.py`, plans 03, 05 et 13). |
| `tools/voix/arabe-lettres-ra-zay-sin-shin.json` | répliques 10, 11, 13, 14 : `ecrit` seulement (sin, chin) ; `dit` inchangé | voix : rien ; **vidéo `arabe-lettres-ra-zay-sin-shin`** à refaire (sous-titres ; étiquettes `NAMES` de `tools/videos/v_lettres_2.py` : « sin », « chin »). |
| Petites voix des questions (`tools/voix/questions.py`) | `#q` et `#r1` d'Ibrahim, `#r2` d'an-Nas, `#r1` d'al-Falaq, `#r2` du berger, `#r1` et retour c2 de `#q` d'« Aider à la maison », `#r1` de « Respecter ses parents », retour de `#r2` de « L'eau », retours de `#r1` de د ذ, `#q`/`#r1`/`#r2` de ج ح خ | relancer `questions.py` (il ne refait que les textes changés). |

Mettre aussi à jour (documents, pas l'appli) : `docs/storyboards/coran-an-nas.md`, `docs/storyboards/arabe-lettres-jim-ha-kha.md`, `docs/storyboards/arabe-lettres-ra-zay-sin-shin.md`, ainsi que les fiches `docs/verification/` des mêmes leçons. Ils citent encore l'ancien texte. Les fiches `docs/relecture/` ont été remises à jour par `python3 tools/fiches.py`.

Base : `tools/banque/verser_existant.py --maj <nom>` pour les questions existantes, puis `verser_lot.py` pour les quatre `rattacher` changés. Les anciens `#q`/`#r` passent « refusee », ainsi que `coran-ibrahim-pere#b02` et `#b08`.

## 5. Contrôles

- JSON valides : toutes les leçons, tous les lots, tous les scripts de voix.
- Phrases : 15 mots au plus dans les histoires, les situations, les énoncés, les choix et les retours des 10 leçons touchées. On a compté de deux façons : comme `test/lessons_test.dart`, et en comptant les élisions pour deux mots. Une seule phrase dépasse, avec le second comptage : al-Falaq, « Le Seigneur de l'aube, c'est Celui… » (16). Elle existait déjà et n'a pas été touchée. Histoires : 130 mots au plus. Toujours un seul choix correct.
- Mauvaises réponses : aucune ne commence par « D'après », « Selon », « Allah », « Le Prophète » ou « Dans le Coran ». Aucun vrai/faux « faux » sur Allah, le Prophète ﷺ ou le Coran (le seul, celui du berger, est devenu « vrai »).
- Répétitions : même calcul que `/tmp/lot2/verifier.py` (trigrammes comme pg_trgm, énoncé ≥ 0,45 **et** réponse ≥ 0,5). On a comparé avec toutes les questions b des lots, le pilote, toutes les `#q`/`#r` des leçons et `assets/arabe/questions.json`. Il n'y a aucune répétition, sauf `coran-ibrahim-pere#r1` ~ `#b02` (0,54), réglée par le retrait de b02 prévu dans les notes. Les plus proches sous le seuil : berger `#r2` ~ b01 (0,44), eau `#r2` ~ `pratique-01-pourquoi-ablutions#b07` (0,43), aider `#r1` ~ b03 (0,39). Les leçons ج ح خ et ر ز س ش, après la nouvelle écriture : aucune répétition.
- Clés (fait principal, type) : uniques dans les lots touchés, sauf Ibrahim `#q`/b08 et `#r1`/b02 (voir plus haut). Tous les faits cités dans `rattacher` existent et sont `verifie`.
- `flutter test` n'a pas été lancé : Flutter n'est pas installé ici.
