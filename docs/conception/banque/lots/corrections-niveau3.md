# Corrections du niveau 3 après la relecture de l'administrateur

*Rôles Scénario, Sources, Pédagogue et Enseignant d'arabe, 15 décembre 2026. L'administrateur a accepté toutes les propositions de la relecture du niveau 3. Elles sont appliquées dans les leçons (`assets/lessons/`), avec le texte des `notes.md` des lots. Les ajustements imposés par une règle, et les deux textes écrits ici faute de proposition dans les notes, sont signalés. `coran-souleymane-fourmi` n'est pas touchée.*

## À retirer de la banque (questions b.. du lot)

Chacune a la même clé (fait principal, type) qu'une question de leçon réécrite, et le même texte (ressemblance 1,00, même réponse « vrai »). Elles restent dans les `questions.json` des lots. Au prochain versement, elles doivent passer « refusee ».

| Question | Prise par | Clé |
| --- | --- | --- |
| `croire-les-livres#b04` | `croire-les-livres#q` | fait 04, `vrai-faux` |
| `croire-les-livres#b03` | `croire-les-livres#r1` | fait 02, `vrai-faux` |
| `croire-prophetes-messagers#b04` | `croire-prophetes-messagers#r1` | fait 06, `vrai-faux` |
| `coran-ibrahim-kaaba#b03` | `coran-ibrahim-kaaba#r1` | fait 03, `vrai-faux` |
| `coran-reve-youssouf#b03` | `coran-reve-youssouf#r1` | fait 02, `vrai-faux` |
| `creation-fourmi-abeille#b06` | `creation-fourmi-abeille#r1` | fait 07, `vrai-faux` |

Aucune autre réécriture ne prend la clé d'une question b.

## 1. Questions réécrites, leçon par leçon

« vrai » signifie un vrai/faux dont la réponse est VRAI. `#q` = `question`, `#r1` = `revision[0]`, `#r2` = `revision[1]`.

| Leçon | Champ | Avant | Après | `rattacher` (lot) |
| --- | --- | --- | --- | --- |
| `croire-les-livres` | `#q` | « Quel livre le Prophète Muhammad ﷺ a-t-il reçu ? » (« La Tawrat », « L'Injil » en mauvaises réponses) | « Allah a donné le Coran au Prophète Muhammad ﷺ. Est-ce vrai ? » ; deux choix, « C'est vrai » (bonne) et « C'est faux » ; retours des notes | 04 `quoi` → **04 `vrai-faux`** |
| `croire-les-livres` | `#r1` | Choix « Quel prophète a reçu le Zabour ? » | Vrai/faux, vrai : « Allah a donné le Zabour à Dawoud. » | 02 `qui` → **02 `vrai-faux`** |
| `croire-prophetes-messagers` | `#r1` | Choix « D'après le Prophète ﷺ, que sont les prophètes les uns pour les autres ? » | Vrai/faux, vrai : « Tous les prophètes sont des frères, a enseigné le Prophète ﷺ. » | 06 `quoi` → **06 `vrai-faux`** |
| `coran-ibrahim-kaaba` | `#q` | « Que demandaient Ibrahim et Ismaïl en bâtissant la Kaaba ? » (« de la pluie », « les pierres légères » : invocations prêtées) | « Tu as fini d'aider Papa. Que peux-tu demander à Allah, comme Ibrahim et Ismaïl ? » ; « Qu'Il accepte mon travail » (bonne), « Que tout le monde me dise bravo », « Qu'on me donne un cadeau » | 08, 06 `quoi` → **12, 08 `situation`** |
| `coran-ibrahim-kaaba` | `#r1` | Choix « que faisait Ismaïl ? » (« Il posait les pierres » : à moitié vrai) | Vrai/faux, vrai : « Pendant la construction de la Kaaba, Ismaïl apportait les pierres. » | 03 `quoi` → **03 `vrai-faux`** |
| `coran-reve-youssouf` | `#q` | « D'après le Prophète ﷺ, à qui raconte-t-on un beau rêve ? » | « Ce matin, tu te souviens d'un beau rêve. À qui le racontes-tu ? » ; « À quelqu'un que j'aime » (bonne), « À un inconnu dans la rue », « À n'importe qui » | 10 `quoi` → **13, 10 `situation`** |
| `coran-reve-youssouf` | `#r1` | Choix « Lesquelles ? » (arbres, animaux : vision changée) | Vrai/faux, vrai : « Youssouf a rêvé : onze étoiles, le soleil et la lune se prosternaient devant lui. » | 02, 03 `quoi` → **02, 03 `vrai-faux`** |
| `coran-reve-youssouf` | `#r2` | Vrai/faux **faux** « Ya'qoub a dit à Youssouf de raconter son rêve à ses frères. » | Vrai/faux, vrai : « Ya'qoub a dit à son fils : « ne raconte pas ta vision à tes frères ». » (Hamidullah 12:5) | 05 `vrai-faux` (inchangé) |
| `creation-fourmi-abeille` | `#r1` | Choix « D'après le Coran, où l'abeille fait-elle sa maison ? » (« Au fond des rivières ») | Vrai/faux, vrai : « Allah a appris à l'abeille où faire sa maison : montagnes et arbres. » | 07 `ou-quand` → **07 `vrai-faux`** |
| `coran-al-kawthar` | `#r1` | Choix « que demande Allah au Prophète ﷺ… ? » (jeûne, biens : demandes prêtées à Allah) | Vrai/faux, vrai : « Dans la sourate al-Kawthar, Allah demande au Prophète ﷺ de prier pour son Seigneur. » | 03, 04 `quoi` → **03, 04 `vrai-faux`** |
| `coran-al-kafirun` | `#r2` | Vrai/faux **faux** « La sourate al-Kafirun dit : j'adore ce que vous adorez. » | Vrai/faux, vrai : « La sourate al-Kafirun dit : « Je n’adore pas ce que vous adorez. » » (109:2 mot pour mot) | 01 `vrai-faux` (inchangé) |
| `coran-al-kafirun` | `#r1`, 3e choix | « Au nom d'Allah, ar-Rahman, ar-Rahim » | « Au nom d’Allah, le Tout Miséricordieux, le Très Miséricordieux » (retour inchangé) | inchangé |
| `sira-grotte-hira` | `#q` | « …quel est le premier mot que Jibril a dit au Prophète ﷺ ? » (« Prie ! », « Écoute ! » : mots faux prêtés à l'ange) | « Dans la grotte, le premier mot de Jibril au Prophète ﷺ a été : « Lis ! » Est-ce vrai ? » ; « C'est vrai » (bonne, retour « Oui ! Puis Jibril a récité : Lis, au nom de ton Seigneur qui a créé. »), « C'est faux » (« Souviens-toi de sa réponse : je ne sais pas lire. Quel mot avait-il entendu ? ») | 07, 10 `parole` → **07, 10 `vrai-faux`** |
| `sira-grotte-hira` | `#r1`, retour du choix « Vingt-cinq ans » | « Ça, c'est son mariage avec Khadija ! Et Hira ? » | « Il était plus grand. Quel âge avait-il, dans la grotte de Hira ? » | 04 `combien` (déjà corrigé dans le lot) |
| `sira-grotte-hira` | `#r2` | « Khadija a **rassuré** le Prophète ﷺ : … » | « Khadija **a dit au** Prophète ﷺ : tu aides les faibles, Allah ne t'humiliera jamais. » ; retour inchangé | 12, 14 `vrai-faux` (inchangé) |
| `sira-khadija` | `#r2`, retour | « C'est vrai : à La Mecque, tous savaient qu'il disait la vérité. » | « C'est vrai : les gens de La Mecque ne trouvaient chez lui que la vérité. » | inchangé |
| `bon-caractere-garder-secret` | `#r1` | Choix « Qu'a-t-il répondu ? » (paroles prêtées à Anas) | Vrai/faux, vrai : « La maman d'Anas lui a demandé quelle course il avait faite. Il a répondu : c'est un secret. » | 06 `parole` → **06 `vrai-faux`** |
| `bon-caractere-etre-juste` | `#r1` | Choix « Qu'a demandé le Prophète ﷺ… ? » (questions inventées prêtées au Prophète ﷺ) | Vrai/faux, vrai : « Le papa d'an-Nou'mane est venu avec son cadeau. Le Prophète ﷺ lui a demandé : as-tu donné la même chose à tous tes enfants ? » | 04 `parole` → **04 `vrai-faux`** |
| `bon-caractere-ne-pas-se-moquer` | `#r1` | Choix « …plus lourd que quoi ? » (« le plus gros rocher », « un grand palmier » : parole fausse prêtée) | Vrai/faux, vrai : « Des gens ont ri de 'Abdallah ibn Mas'oud. Le Prophète ﷺ a dit : auprès d'Allah, ses jambes pèsent plus lourd qu'Ouhoud. » | 05, 06 `quoi` → **05, 06 `vrai-faux`** |
| `arabe-lettres-sad-dad-ta-dha` | `#r2`, retour | « … On les dit avec une grosse voix, la bouche ronde. » | « … On les dit avec une grosse voix. » | inchangé |
| `pratique-invocation-maison` | `#r1` | Choix « Que se passe-t-il alors ? » (« On retrouve vite ses affaires perdues », « Les voisins viennent nous dire bonjour » : bienfaits inventés) | Vrai/faux, vrai : « En entrant, on dit le nom d'Allah. Alors le Chaytane ne trouve pas de place pour la nuit. » ; retour « C'est vrai : le Prophète ﷺ l'a dit. Alors, Bismillah en passant la porte ! » | 02, 01 `quoi` → **02, 01 `vrai-faux`** |

### Ajustements et textes écrits ici

- **`sira-khadija#r2`** (règle des 15 mots) : le retour proposé, « …n'avaient trouvé chez lui que la vérité », fait 16 mots si l'on compte les élisions pour deux. « ne trouvaient » le ramène à 15, sans changer le sens (al-Bukhari 4770).
- **`sira-grotte-hira#r2`** : la consigne parlait du « retour » de `#r2`. La proposition des notes change en fait l'**énoncé** (« rassuré » supposait la peur) et garde le même retour. C'est elle qui est appliquée.
- **`sira-grotte-hira#q`** : les notes ne proposaient pas de texte. J'ai écrit un vrai/faux à deux choix, sur le modèle de `croire-les-livres#q` (accepté), pour qu'aucun mot faux ne soit prêté à l'ange. Le fait est le 07 (« L'ange lui a dit : lis ! »), appuyé par le 10. La clé (07, `vrai-faux`) est libre. On a vérifié la ressemblance avec b03 (« Quand l'ange a dit « Lis ! »… ») : elle reste sous 0,40. Le Pédagogue avait fait une réserve pour les livres : la question devient facile.
- **`pratique-invocation-maison#r1`** a été écrite ici, en vrai/faux VRAI. Elle reprend la phrase de l'histoire (« Alors, a-t-il dit, le Chaytane ne trouve pas de place pour la nuit chez nous ! », Muslim 2018a). La clé (02, `vrai-faux`) est libre. Ressemblance avec b02 (« dire le nom d'Allah en entrant ») : 0,29. Un premier jet en une seule phrase faisait 17 mots : il a été coupé en deux.
- **al-Kafirun `#r1`** : la Basmala est copiée de `assets/quran/traduction_fr/1.json` (1:1), apostrophe typographique comprise, sans le point final ni l'appel de note [1]. Les autres choix n'ont pas de point non plus. `#r2` cite 109:2 tel quel (« Je n’adore pas ce que vous adorez. »).

## 2. L'histoire de `sira-khadija` (« On raconte que… »)

Le premier élément qui vient d'Ibn Ishaq sans chaîne complète est « femme respectée et riche » (Ibn Hicham : « femme d'honneur et de biens » ; `recits-sira.md` n° 7 ; faits 05 à 10 du lot, `a_verifier`). La phrase est coupée pour que la formule commence là, sans mettre en doute ce qui est sûr (Khadija vivait à La Mecque).

| Avant | Après |
| --- | --- |
| « À La Mecque vivait une femme respectée et riche : **Khadija**. » | « À La Mecque vivait **Khadija**. On raconte que c'était une femme respectée et riche. » |

Rien d'autre n'est changé : le second « On raconte qu'elle lui a confié ses marchandises… » reste, ainsi que l'âge de vingt-cinq ans (toujours au comité). L'histoire fait maintenant 107 mots (130 au plus), et la nouvelle phrase 9 mots.

## 3. Autres textes

| Leçon | Changement |
| --- | --- |
| `creation-fourmi-abeille` | Histoire : « De son ventre sort le miel, de toutes les couleurs. » → « …, **aux couleurs variées**. » C'est vérifié dans `assets/quran/cites/traduction_fr.json` (16:69 : « De leur ventre, sort une liqueur, aux couleurs variées, dans laquelle il y a une guérison pour les gens. »). Dans le lot, le `ne_dit_pas` du fait qui en parlait est mis à jour. |
| `arabe-lettres-ayn-ghayn-fa-qaf` | « 'ayn » → **« ayn »** et « 'inab » → **« inab »**, comme `assets/arabe/lettres.json` (`nom` : « ayn ») et `mots.json` (`dit` : « inab »). Changé dans l'histoire, le texte de l'image, la note de la source et le retour d'un choix de `#q` (« عِنَب (inab), c'est le raisin… »). Les trois `passage` du lot qui citaient l'histoire sont mis à jour (`faits.json`). |

## 4. Voix et vidéos à refaire

| Fichier | Changement | À refaire |
| --- | --- | --- |
| `tools/voix/croire-les-livres.json` | réplique 14 (la question) : `ecrit` et `dit` | **voix 14** ; carte de question dans `tools/videos/v_jeune_arbre_1.py` (`plan_livres`, plan 07) → **vidéo** : `python3 v_famille_auto.py v_jeune_arbre_1 croire-les-livres render` |
| `tools/voix/sira-khadija.json` | réplique 02 : `ecrit` et `dit` (« À La Mecque vivait Khadija. On raconte que… ») | **voix 02** ; **vidéo** (sous-titres et durée du plan 02_marche) : `python3 v_famille_auto.py v_jeune_arbre_1 sira-khadija render` |
| `tools/voix/coran-ibrahim-kaaba.json` | réplique 13 (la question) : `ecrit` et `dit` | **voix 13** ; carte dans `v_jeune_arbre_2.py` (`plan_kaaba`, plan 07) → `python3 v_famille_auto.py v_jeune_arbre_2 coran-ibrahim-kaaba render` |
| `tools/voix/coran-reve-youssouf.json` | réplique 15 (la question) : `ecrit` et `dit` | **voix 15** ; carte dans `v_jeune_arbre_3.py` (`plan_youssouf`, plan 08) → `python3 v_famille_auto.py v_jeune_arbre_3 coran-reve-youssouf render` |
| `tools/voix/sira-grotte-hira.json` | réplique 16 (la question) : `ecrit` et `dit` (dans `dit`, « Lis ! » sans guillemets) | **voix 16** ; carte dans `v_jeune_arbre_3.py` (`plan_hira`, plan 07, trois lignes) → `python3 v_famille_auto.py v_jeune_arbre_3 sira-grotte-hira render` |
| `tools/voix/creation-fourmi-abeille.json` | réplique 10 : `ecrit` et `dit` (« aux couleurs variées ») | **voix 10** ; **vidéo** (sous-titres) : `python3 v_famille_auto.py v_jeune_arbre_3 creation-fourmi-abeille render` |
| `tools/voix/arabe-lettres-ayn-ghayn-fa-qaf.json` | répliques 03, 04, 05 : `ecrit` seulement (« ayn », « inab ») ; `dit` inchangé | voix : rien. **Vidéo** : sous-titres, et étiquette de ع dans `tools/videos/v_fleurs_2.py` (`NAMES['ayn']` = « ayn ») → `python3 v_famille_auto.py v_fleurs_2 arabe-lettres-ayn-ghayn-fa-qaf render` |
| Petites voix des questions (`tools/voix/questions.py`) | `#q` des livres, d'Ibrahim-Kaaba, de Youssouf, de Hira et de ع غ ف ق (un retour) ; `#r1` des livres, des prophètes, d'Ibrahim-Kaaba, de Youssouf, de la fourmi, d'al-Kawthar, d'al-Kafirun (un choix), de Hira (un retour), du secret, d'« Être juste », de « Ne pas se moquer », de l'invocation de la maison ; `#r2` de Youssouf, d'al-Kafirun, de Hira, de Khadija (retour), de ص ض ط ظ (retour) | relancer `questions.py` (il ne refait que les textes changés) |

Les vidéos se rendent depuis `tools/videos/`. Les cartes de question ont été changées directement dans les scripts d'origine : `v_famille_auto.py` les reprend, car aucune de ces leçons n'est dans son `NEW_Q`. Les scripts compilent (`py_compile`), mais aucune vidéo n'a été rendue ici.

Documents à mettre à jour (pas l'appli) : ils citent encore l'ancien texte.
- `docs/verification/sira-khadija.md` (phrase 1), `docs/verification/creation-fourmi-abeille.md` (phrase 9), `docs/verification/arabe-lettres-ayn-ghayn-fa-qaf.md` (phrases 2 et 3) ;
- `docs/storyboards/arabe-lettres-ayn-ghayn-fa-qaf.md` (texte de l'image) ;
- `docs/storyboards/croire-les-livres.md`, `coran-ibrahim-kaaba.md` et `sira-grotte-hira.md` : ils reprennent l'ancienne carte de question.

Les fiches `docs/relecture/` ont été remises à jour par `python3 tools/fiches.py`.

Base : `python3 tools/banque/verser_existant.py --maj <nom>` pour les questions des leçons (les anciens `#q`/`#r` passent « refusee »). Puis `verser_lot.py` pour les 11 lots dont le `rattacher` a changé : croire-les-livres, croire-prophetes-messagers, coran-ibrahim-kaaba, coran-reve-youssouf, creation-fourmi-abeille, coran-al-kawthar, sira-grotte-hira, bon-caractere-garder-secret, bon-caractere-etre-juste, bon-caractere-ne-pas-se-moquer, pratique-invocation-maison. Il faut aussi verser arabe-lettres-ayn-ghayn-fa-qaf, dont les faits ont changé. Les six questions b de la liste en tête passent « refusee ».

## 5. Contrôles

- **JSON** : toutes les leçons, tous les lots et tous les scripts de voix sont valides. Les fichiers gardent leur format (même indentation, aller-retour identique).
- **Phrases** : on a compté de deux façons, comme `test/lessons_test.dart` (ﷺ compte pour un mot) et en comptant les élisions pour deux mots. Toutes les phrases nouvelles ou changées font 15 mots au plus. Trois phrases anciennes, non touchées, font 16 au second comptage : l'histoire de Hira (« Près de La Mecque… »), celle de Khadija (« On raconte qu'elle lui a confié… ») et le retour de `coran-al-kawthar#r2`. Chaque question a toujours un seul choix correct.
- **Répétitions** : même calcul que les lots (trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5). On a comparé avec toutes les questions b des lots, le pilote, toutes les `#q`/`#r` des leçons et `assets/arabe/questions.json`. On n'a trouvé que les six paires de la liste « à retirer ». Les plus proches sous le seuil : prophètes `#r1` ~ `pratique-01-pourquoi-ablutions#b07` (0,41), al-Kafirun `#r2` ~ b01 (0,43), « Ne pas se moquer » `#r1` ~ b10 (0,42).
- **Clés (fait principal, type)** : elles sont uniques, sauf pour les six questions b à retirer. Tous les faits cités dans les `rattacher` changés existent et sont `verifie`.
- **Mauvaises réponses** : aucune ne commence par « D'après » ou « Selon » dans les 15 leçons touchées. Il ne reste aucun vrai/faux « faux » sur Allah, le Prophète ﷺ, un prophète ou le Coran : Youssouf `#r2` et al-Kafirun `#r2` sont devenus « vrai ». Deux choses gardées, comme le prévoyaient les notes : l'**énoncé** vrai « D'après le Coran, le miel soigne les gens. » (fourmi `#r2`) et le vrai/faux « faux » d'« Être juste » `#r2`, qui porte sur un geste d'un compagnon.
- `flutter test` n'a pas été lancé : Flutter n'est pas installé ici.
