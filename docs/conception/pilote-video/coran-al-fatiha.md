# Vidéo de récit : al-Fatiha (`coran-al-fatiha`)

*Agents Réalisateur, Sources et Pédagogue, 28 décembre 2026. Deuxième vidéo de récit, la première dans l'ordre du chemin (La graine, univers « Le Coran et les Prophètes », `order` 1). Modèle : le pilote validé de la Hijra (`hijra.md`, `tools/videos/hijra_pilote.py`, `pause_question` de `sira-hijra.json`). Ce document est un **storyboard à valider** : rien n'est généré, rien n'est payé, aucun fichier de l'appli n'est modifié.*

Fichiers lus : `agents/realisateur.md`, `agents/sources.md`, `agents/pedagogue.md`, `docs/charte-pedagogique.md`, `docs/decisions.md` (10, 14, 21 et 28 décembre), `docs/histoire/famille.md`, `docs/format-lecon.md`, `docs/coran-texte-et-audio.md`, `assets/lessons/coran-al-fatiha.json`, `docs/conception/banque/lots/coran-al-fatiha/` (`notes.md`, `questions.json`), `docs/storyboards/coran-al-fatiha.md` (ancien storyboard), `tools/videos/v_coran_al_fatiha.py` (ancienne vidéo), `assets/quran/1.json`, `assets/quran/traduction_fr/1.json`, `lib/screens/lesson/moments.dart`, `lib/widgets/sourate_verset.dart`, `test/lessons_test.dart`, `tools/fal/commande.json`, `tools/fal/essai.py`, `essais/fal/hijra/controle.md`.

---

## 1. L'idée de la leçon

**Avec al-Fatiha, je parle à Allah.** Valeur : *Du'a*, parler à Allah. L'enfant voit Papa prier et se demande ce qu'il murmure. Il apprend que c'est al-Fatiha, la première sourate, qu'on récite dans chaque prière. Puis le secret : dans la prière, Allah répond à chaque verset (hadith qudsi, Muslim 395a). La vidéo met en scène ce dialogue : **tu dis, Allah répond**. Elle finit sur l'enfant, de dos, qui se met à côté de Papa pour prier.

**Image forte (plan 10)** : le petit tapis de l'enfant, à côté du grand tapis de Papa, dans le silence ; la voix dit la réponse d'Allah. Rien ne représente Allah : ni lumière, ni ciel, ni halo. On montre seulement la place de l'enfant.

### Ce que l'appli fait déjà de la sourate (pas de doublon)

Après la vidéo, l'enfant touche « La sourate » (`moments.dart` : `lesson.surah != null`) : `SourateVerset` montre les **sept versets un par un**, en arabe (`assets/quran/1.json`) avec leur sens (Hamidullah), et la **récitation humaine d'al-Hudhaify** (Complexe du Roi Fahd, `assets/audio/quran/001001.mp3` à `001007.mp3`). Vient ensuite la question fixe de la leçon.

La vidéo **ne récite donc pas la sourate**. Elle fait entendre **un seul verset, le verset 2**, parce que la leçon le dit (« Tu dis : Al-hamdu lillahi rabbi l-'alamin »). C'est le fichier `001002.mp3` d'al-Hudhaify, entier, sans coupe, sans accélération et sans aucun son par-dessus. C'est le même récitant que dans le moment « La sourate » : l'enfant y reconnaîtra le verset. La voix de synthèse ne dit **aucun mot du Coran en arabe**. Elle dit seulement les traductions Hamidullah des versets 2 et 6, mot pour mot, comme pour 9:40 dans la Hijra. Le verset 6 n'est pas récité dans la vidéo : la leçon n'en donne que le sens, et la récitation ferait dépasser 60 s. L'enfant l'entend juste après, dans « La sourate ».

---

## 2. Guide de style

On reprend **sans changement** le guide de `hijra.md` (section 1) : format 16:9, rendu 3D stylisé, lumière, cadrage à hauteur d'enfant, liste commune des interdits, contrôle de chaque image à la réception. Les images sont générées en 1024 × 576 (`landscape_16_9`), avec 3 graines chacune. La vidéo est rendue en 1280 × 720, à 30 i/s, en 4 Mo au plus, comme la Hijra.

### Bloc STYLE (identique à `hijra.md`, collé après chaque prompt)

```
STYLE: stylized 3D animated feature film still, soft rounded simplified shapes, matte velvety materials, warm gentle golden key light with soft bluish shadows, painterly textures, shallow depth of field, clear foreground / midground / background layers for parallax, calm and tender mood for young children, color palette of warm sand #E8C99A, rose ochre #C98B5E, soft terracotta #B9694A, palm green #5E8C4E, honey light #F4B860, pale blue sky #E1EEFF, deep indigo shadows #1F4E8C, no pure black, eye level of a child, 16:9 cinematic composition, empty calm lower third
```

**Tranché le 28 décembre** : les images gardées de la Hijra ont bien été faites avec ce bloc (clé `"style"` des commandes f281adb, 4e440cd et a15124c) ; seules les deux images de comparaison (déménagement, Médine) avaient le `STYLE_DEFAUT`. On garde ce bloc pour toute l'appli, écrit dans chaque commande.

**Couleurs de l'univers Coran** (`universes.dart` : fond `#EFE6FF`, encre `#5B3A9E`) : elles ne vont pas dans le bloc STYLE, qui reste le même partout. On les met seulement dans **nos** ajouts de montage : le texte arabe, les sous-titres des versets, la phrase à retenir. Seule exception : le prompt de la page ornée (plan 4), qui demande des motifs lavande et violets.

### Règles propres à cette vidéo

1. **Aucune écriture générée.** L'IA n'écrit ni le texte du mushaf ni sa couverture. Le mushaf est fermé, avec une couverture unie (plan 3). Pour la page ornée (plan 4), l'IA dessine un cadre vide, et **nos outils** y posent le texte uthmani de `assets/quran/1.json`, sans le retaper (police arabe et HarfBuzz, comme `v_arabe_compter.py`).
2. **Le respect du mushaf.** Il est toujours sur un pupitre (*rahl*) ou une étagère, jamais par terre, rien n'est posé dessus, aucun pied à côté.
3. **La prière de Papa.** Papa est vu de dos, à distance, **les bras devant lui, cachés par son corps**. On évite ainsi la place des mains, qui change selon les écoles. Il se tient face à un **mur uni**, sans cadre, miroir ni écran. Ses vêtements sont amples et couvrants : le pull simple et le pantalon long de Papa dans la Hijra (`demenagement`), pour qu'on le reconnaisse d'une vidéo à l'autre. On ne le voit ni s'incliner ni se prosterner : un geste mal fait par l'IA serait une erreur de prière.
4. **L'enfant est toujours de dos**, visage caché, vêtements neutres (décision du 28 décembre). Une seule personne de la famille : Papa (`famille.md`, un parent à la fois).
5. **Allah n'est représenté par rien** : pas de lumière qui descend (l'ancienne vidéo en avait une, elle est retirée), pas de rayon, pas de halo, pas de ciel « qui répond ». Les réponses d'Allah sont dites par **la même voix**, sans écho, sans réverbération, sans changement de ton, et sans texte à l'écran.
6. **Plans sans personne** : le prompt décrit seulement le lieu ou l'objet. `essai.py` colle le champ `eviter` **dans le prompt** (« Avoid: … »). Pour ces plans, `eviter` ne contient donc **aucun mot de personne** (leçon de `essais/fal/hijra/controle.md`) : seulement l'écriture, les logos et les lumières symboliques.
7. **Son** : la voix, le bruit de la pièce (horloge lointaine, rideau), le vent et les vagues au plan 9. Aucun instrument. Pas de murmure de Papa : on n'entend pas ce qu'il dit, ni en arabe ni en français.

---

## 3. Les plans (14, environ 57 s)

Légende : **Clip K** = Kling 2.5 Turbo Pro (la famille bouge), **Clip H** = Hailuo 02 (lieu, mouvement de la nature), **Fixe** = image animée par nos mouvements de caméra (`plan_fixe` de `hijra_pilote.py`). La durée de chaque plan vaut la voix plus 0,55 s, plus les silences prévus ; le montage l'allonge si la voix est plus longue (`preparer()`).

La colonne « Voix » donne le texte **exact** envoyé à MiniMax : Deep_Voice_Man, vitesse 1,0, `language_boost` French, mots arabes en écriture arabe. Le texte dit est celui de la leçon, sans le prénom. Il y a **deux changements de forme seulement** : la phrase « Elle a sept versets, et on la récite dans chaque prière. » est coupée à sa virgule (avant et après la pause), et la translittération du verset 2 est remplacée par sa récitation humaine.

### Partie 1 (jusqu'à la question, environ 16,5 s)

**Plan 1 · 3,9 s · Clip K · `p01-salon-priere`**
- On voit : le salon de la famille en fin d'après-midi. Au fond, Papa debout sur son tapis, de dos, face au mur uni. Au premier plan, l'enfant de dos, assis sur le canapé, le regarde. Sur une étagère près de la fenêtre, un livre fermé sur un pupitre.
- Prompt image : `A cozy modern family living room in soft late-afternoon light, a plain cream wall without any frames, a prayer rug laid on the floor facing that wall. A father in a simple sweater and long trousers stands still on the prayer rug, seen only from behind at a distance, head slightly bowed, his arms in front of him hidden by his body. In the foreground, a 7-year-old child seen only from behind, back to the camera, face not visible, sits on a sofa and watches him quietly. A low wooden shelf near the window holds a closed book with a plain green cover on a carved wooden book stand.` + STYLE
- `eviter` : `face, close-up face, text, letters, calligraphy, picture frames, mirror, television, second child, shoes on the rug`
- Prompt clip (5 s) : `The father stays standing still in prayer, only breathing gently; the child, seen from behind, tilts the head a little while watching; the curtain moves softly in warm light; calm, stylized 3D animation. Faces stay hidden. No one bows, no one walks.`
- Voix `01` : « Tu regardes Papa prier. Debout, il murmure des mots. »
- Son : horloge lointaine, silence de la pièce.

**Plan 2 · 4,5 s · Clip K · `p02-apres-priere`**
- On voit : la prière est finie. Papa est assis en tailleur sur son tapis, de profil et de loin, visage peu détaillé. L'enfant, de dos, s'est mis à genoux au bord du tapis et se penche vers lui.
- Prompt image : `Same cozy living room with the plain cream wall, the prayer is over: a father in a simple sweater sits cross-legged on the prayer rug, seen from the side at a distance, face not detailed, turning gently toward the child; a 7-year-old child seen only from behind, back to the camera, kneels at the edge of the rug beside him, as if asking a question; warm late-afternoon light.` + STYLE
- `eviter` : `close-up face, text, letters, calligraphy, picture frames, second child`
- Prompt clip (5 s) : `The child, seen from behind, leans a little toward the father as if asking a question; the father turns his head gently toward the child and nods; warm light, calm, stylized 3D animation. Faces stay hidden.`
- Voix `02` : « Après la prière, tu lui demandes : qu'est-ce que tu disais, Papa ? »

**Plan 3 · 2,9 s · Fixe · `p03-livre-pupitre`**
- On voit : le livre de l'étagère, de près. Un mushaf fermé, à la couverture verte unie, sur son pupitre de bois sculpté ; un rideau léger, une lumière chaude.
- Prompt image : `A closed book with a plain deep green cloth cover without any marking, resting on a carved wooden folding book stand on a low wooden shelf by a window with a light curtain, soft warm late-afternoon light, quiet and respectful still life.` + STYLE
- `eviter` : `text, letters, calligraphy, writing, title, emblem, logo, watermark`
- Caméra : avancée lente (zoom 1,0 → 1,10).
- Voix `03` : « Papa disait الفاتحة, celle qui ouvre. »

**Plan 4 · 5 s · Fixe et texte posé par nous · `p04-page-ornee`** (image de la pause)
- On voit : le mushaf ouvert, vu d'en haut ; sur la page de droite, un cadre doré à motifs floraux lavande et violets. **Nos outils** y écrivent les sept versets d'al-Fatiha, tirés de `assets/quran/1.json`, en violet `#5B3A9E`. A : la page entière. B : sur « sept versets », les sept lignes s'éclairent l'une après l'autre (fond `#F5E7B8`, comme l'ancienne vidéo).
- Prompt image : `Top-down close view of an open old book resting on a carved wooden book stand, the right-hand page decorated with an ornate illuminated border of gold and soft floral patterns in lavender and deep violet, framing a large blank cream rectangle, the facing page softly out of focus, warm gentle light.` + STYLE
- `eviter` : `text, letters, calligraphy, writing, script, numbers, logo, watermark`
- Voix `04` : « C'est la première sourate du Coran. » Puis voix `05` : « Elle a sept versets… » (fichier à part, pour que la voix s'arrête net avant la pause). Puis **0,5 s** de silence, et l'image se fige sur les sept lignes éclairées : **⏸ la question** (section 4).
- Si une image garde des lettres inventées dans le cadre, malgré 3 graines : on la jette, et on dessine la page avec nos outils (`mushaf_page` de l'ancienne vidéo), sans rien payer de plus.

### Partie 2 (après la question, environ 40,5 s)

**Plan 5 · 2,9 s · Clip H · `p05-tapis-journee`** (la réponse à la question)
- On voit : le tapis de prière seul, dans le salon. La tache de soleil de la fenêtre glisse sur le sol, du matin au soir : toutes les prières de la journée. Le plan dit la réponse avec la voix **et** avec l'image.
- Prompt image : `An empty prayer rug laid on the wooden floor of a calm living room, facing a plain cream wall, a side window casting a warm patch of sunlight onto the floor near the rug, light curtain, peaceful still atmosphere.` + STYLE
- `eviter` : `text, letters, calligraphy, picture frames, logo, watermark`
- Prompt clip (6 s, passé à double vitesse au montage) : `Camera static. The patch of sunlight from the window slowly slides across the floor and the prayer rug, as if the day passes from morning to evening; the curtain moves softly. Nothing else moves.`
- Voix `06` : « … et on la récite dans chaque prière. »

**Plan 6 · 3,3 s · Fixe A · `p06-deux-tapis`**
- On voit : deux tapis côte à côte, celui de Papa et un petit tapis à la taille de l'enfant, tous deux face au mur, vus de derrière à hauteur d'enfant. Personne.
- Prompt image : `Two prayer rugs laid side by side on a wooden floor, a large one and a small child-size one, both facing a plain cream wall, seen from behind at the height of a child, warm soft light from a side window, calm and tender.` + STYLE
- `eviter` : `text, letters, calligraphy, picture frames, logo, watermark, glowing light, halo`
- Caméra : avancée très lente vers le petit tapis.
- Voix `07`, du début jusqu'à la virgule (coupure dans le silence, `COUPURES` de `hijra_pilote.py`) : « Et voici un secret : quand tu la récites dans la prière, »

**Plan 7 · 1,9 s · Fixe B (`p06-deux-tapis`, cadré sur le petit tapis)**
- Voix : la fin de `07` : « … الله te répond ! » Le fichier entier envoyé à MiniMax : « Et voici un secret : quand tu la récites dans la prière, الله te répond ! »

**Plan 8 · 8,2 s · Fixe C (`p04-page-ornee`, cadré sur le verset 2)**
- On voit : la ligne du verset 2 en grand (texte de `1.json`). Un trait doré la souligne et suit la récitation **de droite à gauche**, comme dans l'ancienne vidéo. A : la ligne. B : une dérive très lente.
- Voix `08` : « Tu dis : » puis **la récitation humaine `assets/audio/quran/001002.mp3` (6,6 s)**, entière, seule, sans bruit de fond.
- C'est le seul plan de plus de 4 s : pendant la récitation, l'image reste calme. On garde quand même deux cadrages.

**Plan 9 · 3,9 s · Clip H · `p09-univers`**
- On voit : la création, large et paisible. La mer, des collines vertes, une forêt, des montagnes au loin, un grand ciel clair. En sous-titre, mot pour mot : **« Louange à Allah, Seigneur de l’Univers. »** puis, plus petit, **(Coran, 1:2)**.
- Prompt image : `Vast peaceful landscape in warm soft daylight: a calm sea, green hills, a forest, far mountains and a wide clear sky with a few soft clouds, everything in harmony, wide 16:9 view.` + STYLE
- `eviter` : `text, letters, logo, watermark, sun rays, light beams, halo, glowing light, boats, buildings`
- Prompt clip (6 s) : `Slow gentle pan from left to right over the landscape; small waves on the sea, grass and leaves sway softly, clouds drift slowly. Nothing else moves.`
- Voix `09` : « Cela veut dire : Louange à الله, Seigneur de l’Univers. »
- Son : vent doux, petites vagues.

**Plan 10 ★ · 4,9 s · Fixe C (`p06-deux-tapis`, très lente avancée vers le petit tapis)**
- **2 s de silence** (seulement le bruit de la pièce), puis la voix `10` : « الله répond : Mon serviteur M'a loué. »
- Aucun texte, aucune lumière, aucun effet : on voit la place de l'enfant, et l'on entend la réponse.

**Plan 11 · 4,2 s · Clip H · `p11-allee-droite`**
- On voit : une allée de jardin bien droite, en pierre claire, entre deux rangées d'arbres, vue depuis son début. En sous-titre, mot pour mot : **« Guide-nous dans le droit chemin, »** puis **(Coran, 1:6)**. La virgule est celle de Hamidullah, comme dans la leçon (« … »).
- Prompt image : `A short straight garden alley of pale stone between two neat rows of green trees and flower beds, seen from its start at child height, ending in a soft green garden, peaceful warm morning light.` + STYLE
- `eviter` : `text, letters, logo, watermark, gate, arch, stairs, glowing light, halo, sun rays`
- Prompt clip (6 s) : `Slow dolly forward along the straight alley; leaves and flowers sway gently in a light breeze. Nothing else moves.`
- Voix `11` : « À la fin, tu demandes : Guide-nous dans le droit chemin… »

**Plan 12 · 3,9 s · Fixe (dernière image du clip 11)**
- Caméra : zoom très lent dans l'allée.
- Voix `12` : « Et الله répond : il aura ce qu'il a demandé. »

**Plan 13 · 2,9 s · Clip K · `p13-cote-a-cote`**
- On voit : retour au salon. Papa est debout sur son grand tapis, de dos ; l'enfant, de dos, monte sur le petit tapis et se met à côté de lui pour prier.
- Prompt image : `Same cozy living room with the plain cream wall in warm late-afternoon light: a father in a simple sweater stands on a large prayer rug, seen only from behind, his arms in front of him hidden by his body; beside him a 7-year-old child seen only from behind, back to the camera, face not visible, is stepping onto a small child-size prayer rug.` + STYLE
- `eviter` : `face, close-up face, text, letters, calligraphy, picture frames, mirror, television, second child`
- Prompt clip (5 s) : `The child, seen from behind, steps onto the small prayer rug and stands still beside the father, ready to pray; the curtain moves softly; warm light, calm, stylized 3D animation. Faces stay hidden. No one bows, no one walks away.`
- Voix `13` : « الفاتحة, c'est une conversation avec الله. »

**Plan 14 · 4,4 s · suite du clip 13 (dernière image tenue)**
- La phrase à retenir s'écrit en grand, avec nos polices, sur un bandeau violet `#5B3A9E` : **Avec al-Fatiha, je parle à Allah.**
- Voix `14` : « Avec الفاتحة, je parle à الله. » Puis **1,5 s** de silence.

**Total estimé : 16,5 s + 40,5 s ≈ 57 s** (la voix de la Hijra lit environ 3 mots par seconde ; le pilote prévu à 55 s a fini à 59 s). Il y a 14 plans et 18 cadrages, un nouveau toutes les 3,2 s en moyenne : un peu plus lent que la Hijra, à cause de la récitation et des deux silences. **Si le montage dépasse 60 s**, on raccourcit d'abord le silence final (1,5 → 1 s), puis le silence avant la pause, au plan 4 (0,5 → 0 s). Le silence de 2 s du plan 10 reste (`realisateur.md`, règle 5).

**Montage** : un script `tools/videos/coran_al_fatiha_pilote.py` copié sur `hijra_pilote.py` (PARTIE1 = plans 1 à 4, PARTIE2 = plans 5 à 14, `COUPURES` pour la voix `07`). Il ajoute trois choses : la piste de récitation du plan 8, le texte arabe posé (plans 4 et 8) et la double vitesse du clip 5. Il est à écrire **après** la validation. Sorties : `coran-al-fatiha-v2.mp4`, `coran-al-fatiha-v2.jpg`, `coran-al-fatiha-v2-pause.jpg`.

---

## 4. La question au milieu (`pause_question`)

*Refaite le 28 décembre 2026, après la validation du propriétaire. La question de l'étape 2, qui vient juste après la vidéo, reste telle quelle : « Réciter al-Fatiha dans la prière, c'est comme… » → « Une conversation avec Allah ». La question du milieu ne doit ni la reprendre ni en donner la réponse. La première version (« Dans la prière, qui te répond ? » → الله) et sa question de secours (« Papa murmurait. À qui parlait-il ? ») le faisaient toutes les deux : elles sont retirées.*

**Place** : à la fin du plan 4, au milieu de la phrase « Elle a sept versets, … et on la récite dans chaque prière. », vers 16,5 s. `t` = la durée mesurée de `partie1.mp4`. La réponse vient **dès la reprise**, au plan 5 : la voix dit « … et on la récite dans chaque prière », et l'image montre la lumière du soleil qui passe sur le tapis, du matin au soir. Puis le plan 6 relance : « quand tu la récites dans la prière… ». C'est la prière où l'on parle à Allah, mais c'est l'étape 2 qui le fera dire à l'enfant.

**Pourquoi cette question** :
- Elle est **dans la leçon**, et sa réponse vient de la suite immédiate de la vidéo, par la voix et par l'image.
- Elle **prépare l'idée sans la révéler**. Al-Fatiha n'est pas un texte qu'on lit une fois : on la récite chaque jour, à chaque prière. Le secret qui suit s'applique donc à chaque prière. La question ne parle ni de réponse, ni de conversation, ni de « parler à Allah ».
- Ce n'est **pas un détail sans importance**. On ne demande pas le nombre de versets (#r1) ni le rang de la sourate (b02). On demande la place d'al-Fatiha dans la vie de l'enfant, qui voit ses parents prier plusieurs fois par jour.
- **Aucune mauvaise réponse ne dit une chose fausse** sur Allah, le Prophète ﷺ, un prophète, un compagnon ou le Coran : « Seulement le vendredi » parle d'une habitude, pas du sens d'un verset. Pas de « D'après… ».
- Le retour de la mauvaise réponse **renvoie à l'image** qui va suivre (le soleil qui passe sur le tapis).

**Banque** : la question reprend le fait 04 du lot. Elle a le même énoncé et la même bonne réponse que **b06** (« Dans quelles prières récite-t-on al-Fatiha ? » → « Dans chaque prière ») : c'est une répétition, donc **b06 est à retirer** de la révision, comme b07 (section 9). **b05** (vrai-faux « On récite al-Fatiha dans chaque prière. ») porte sur le même fait, sous une autre forme. Elle peut rester, comme les ressemblances « autre forme » gardées le 14 décembre, mais c'est au propriétaire de trancher. Rien dans `revision` (#r1 : versets, #r2 : droit chemin) ni dans les autres lots.

```json
"pause_question": {
  "t": 16.5,
  "image": "coran-al-fatiha-v2-pause.jpg",
  "contexte": "Al-Fatiha, la première sourate du Coran…",
  "prompt": "Al-Fatiha, on la récite quand ?",
  "dit": "Al-Fatiha, la première sourate du Coran : on la récite quand ?",
  "choices": [
    {
      "text": "Dans chaque prière",
      "correct": true,
      "feedback": "Oui ! Regarde : du matin au soir, à chaque prière."
    },
    {
      "text": "Seulement le vendredi",
      "correct": false,
      "feedback": "Pas seulement le vendredi ! Regarde le soleil passer sur le tapis…"
    }
  ]
}
```

`t` est provisoire. La question fait 6 mots, avec 2 choix et une seule bonne réponse. Aucune réponse n'est en arabe, donc il n'y a pas de `lecture`. L'image de la pause est la page des sept versets éclairés (dernière image du plan 4).

**Voix de la pause** (dossier `voix-pause`, même réglage) :

| id | Texte envoyé |
| --- | --- |
| `p-q` | الفاتحة, la première sourate du Coran : on la récite quand ? |
| `p-c1` | Dans chaque prière |
| `p-c2` | Seulement le vendredi |
| `p-r1` | Oui ! Regarde : du matin au soir, à chaque prière. |
| `p-r2` | Pas seulement le vendredi ! Regarde le soleil passer sur le tapis… |

**Question de secours (B)** :
- Place : à la fin du plan 2, après « qu'est-ce que tu disais, Papa ? » (vers 8,5 s).
- `prompt` : « Que disait Papa dans sa prière ? ».
- Choix : « الفاتحة » (`lecture` « al-Fatiha », bonne réponse ; retour : « Oui ! Écoute ce que c'est… ») et « Une histoire » (retour : « Papa priait, il ne racontait pas d'histoire. Écoute… »).
- La réponse vient au plan 3. Elle ne double ni l'étape 2 ni la banque : b02 a la même réponse, mais pas le même énoncé (« la première sourate »).
- Elle est plus faible : trop tôt dans la vidéo, avec une réponse qui arrive en une seconde, et elle sert le nom plus que l'idée.

**Écartées** : « Que veut dire al-Fatiha ? » (b03) ; « Quelle est la première sourate ? » (b02) ; « Que veut dire Al-hamdu lillah ? » (b08, et un faux sens en mauvaise réponse) ; « Que demandes-tu à la fin ? » (b10, et une fausse demande prêtée au Coran) ; « Que répond Allah ? » (des paroles prêtées à Allah) ; « Qui te répond ? » et « À qui parle Papa ? » (elles doublent l'étape 2).

## 5. Contrôle Sources (agent Sources)

**Verdict : conforme**, avec trois points déjà au comité. Le texte de la vidéo et de sa pause compte 20 phrases : 11 fond sourcé, 9 cadre, 0 sans source (revu le 28 décembre avec la nouvelle question).

### Phrase par phrase

| Plan | Phrase dite | Case | Source ou justification |
| --- | --- | --- | --- |
| 1 | Tu regardes Papa prier. | C | Situation d'aujourd'hui. |
| 1 | Debout, il murmure des mots. | C | Situation ; « murmure » ne dit pas quelle prière. |
| 2 | Après la prière, tu lui demandes : qu'est-ce que tu disais, Papa ? | C | Situation (la question de l'enfant). |
| 3 | Papa disait al-Fatiha, celle qui ouvre. | F | Le nom *Fatihat al-Kitab* : al-Bukhari 756 (« بِفَاتِحَةِ الْكِتَابِ ») ; sens du mot, fait 01 du lot (`verifie`). |
| 4 | C'est la première sourate du Coran. | F | Ordre du mushaf (`assets/quran/1.json`) ; fait 02. |
| 4 | Elle a sept versets… (pause) | F | Mushaf ; al-Bukhari 4474 (« هِيَ السَّبْعُ الْمَثَانِي »). |
| 5 | et on la récite dans chaque prière. | F | Al-Bukhari 756 ; Muslim 394a (« لاَ صَلاَةَ لِمَنْ لَمْ يَقْرَأْ بِفَاتِحَةِ الْكِتَابِ »). |
| 6 | Et voici un secret : quand tu la récites dans la prière, | C | Annonce du narrateur (« secret » est une image). |
| 7 | Allah te répond ! | F | Muslim 395a (« قَسَمْتُ الصَّلاَةَ بَيْنِي وَبَيْنَ عَبْدِي نِصْفَيْنِ… »). |
| 8 | Tu dis : [récitation de 1:2] | F | Coran 1:2, récitation d'al-Hudhaify (Complexe du Roi Fahd), fichier non modifié (`docs/coran-sources.json`). |
| 9 | Cela veut dire : « Louange à Allah, Seigneur de l’Univers. » | F | Coran 1:2, Hamidullah **mot pour mot** (`traduction_fr/1.json`). L'écran suit l'apostrophe typographique de Hamidullah (`l’Univers`) ; la leçon a une apostrophe droite, ce qui ne change que la forme. |
| 10 | Allah répond : Mon serviteur M'a loué. | F | Muslim 395a (« حَمِدَنِي عَبْدِي »). Paroles d'un hadith qudsi, sans guillemets ; traduction de sens déjà au comité. |
| 11 | À la fin, tu demandes : « Guide-nous dans le droit chemin, … » | F | Coran 1:6, Hamidullah mot pour mot, avec sa virgule. La voix dit « … » pour garder la phrase ouverte. |
| 12 | Et Allah répond : il aura ce qu'il a demandé. | F | Muslim 395a (« وَلِعَبْدِي مَا سَأَلَ ») ; « هَذَا لِعَبْدِي » est omis, et une omission est permise. |
| 13 | Al-Fatiha, c'est une conversation avec Allah. | C | Image du narrateur, appuyée sur 395a (la prière partagée entre Allah et Son serviteur). |
| 14 | Avec al-Fatiha, je parle à Allah. | C | Phrase à retenir de la leçon. |
| pause | Al-Fatiha, la première sourate du Coran : on la récite quand ? | C | Question du narrateur. Elle reprend deux faits déjà sourcés (plans 4 et 5) et n'ajoute rien. |
| pause | Dans chaque prière (bonne réponse) | F | Al-Bukhari 756 ; Muslim 394a. La suite de la vidéo le dit mot pour mot (plan 5). |
| pause | Seulement le vendredi (mauvaise réponse) | C | Une habitude fausse, présentée comme un choix de l'enfant. Elle ne prête rien à Allah, au Prophète ﷺ, à un prophète, à un compagnon ni au Coran ; pas de « D'après… ». La même idée était déjà dans b06, validée le 14 décembre. |
| pause | Retours : « Oui ! Regarde : du matin au soir, à chaque prière. » / « Pas seulement le vendredi ! Regarde le soleil passer sur le tapis… » | C | Ils renvoient à l'image du plan 5. « Du matin au soir » décrit la lumière de l'image, pas les heures de prière ; aucun nombre de prières n'est dit. |

### Images : contrôle plan par plan

| Plan | Contrôle | Statut |
| --- | --- | --- |
| 1, 2, 13 | La famille ordinaire (décision du 28 décembre) : l'enfant de dos, Papa de dos ou de profil lointain, visage peu détaillé. Prière : debout seulement, bras cachés (pas de choix d'école sur les mains), face à un mur uni sans image, tenue couvrante, pas de chaussures sur le tapis. À la réception, on refuse : un geste de prière faux, une direction absurde, une image accrochée devant lui, un deuxième enfant. | ✅ (point Papa au comité) |
| 3 | Mushaf fermé, couverture **unie** (aucune calligraphie générée), sur un pupitre en hauteur, rien posé dessus. | ✅ |
| 4, 8 | Le cadre vide est généré, et le texte vient de `1.json`, posé par nos outils : pas une lettre tapée ou inventée. On refuse tout cadre qui contient de fausses lettres. Les sept versets se comptent avec la basmala (lecture de Hafs, comme `1.json`). | ✅ |
| 5 | Tapis vide, lumière qui passe : le temps de la journée, sans heure de prière précise. C'est l'image-réponse de la question du milieu : rien n'y montre un vendredi ni une mosquée. | ✅ |
| 6, 7, 10 | Deux tapis vides. Pas de lumière sur le petit tapis : rien ne « répond » à l'image. | ✅ |
| 9 | Paysage = la création (العالمين : tout ce qui n'est pas Allah, as-Sa'di). Pas de rayon, de trouée de lumière ni de forme dans les nuages : un tel symbole pourrait être lu comme une représentation d'Allah. | ✅ |
| 11, 12 | L'allée droite **illustre l'image** du chemin, elle n'explique pas le verset : pas de porte lumineuse, d'escalier vers le ciel ni de jardin « du Paradis » (as-Sa'di ne l'appuie pas, et la leçon ne le dit pas). C'est un décor de cadre. Allée courte, pour ne pas appeler un marcheur (`controle.md`). | ✅ |
| 14 | La phrase à retenir est écrite par nos outils. | ✅ |

**Relecture contradictoire.** On a cherché les erreurs suivantes et on les a écartées :
- la lumière qui descend de l'ancienne vidéo : retirée, elle représentait Allah ;
- le murmure audible de Papa : retiré, ce serait une récitation qu'on entend sans savoir qui récite ;
- une récitation de synthèse : aucune ;
- le verset 7 : ni montré ni dit ;
- les réponses d'Allah aux versets 3 à 5 : absentes, comme dans la leçon ;
- « la plus grande sourate » (4474) : absente ;
- la récitation derrière l'imam (divergence de fiqh) : absente ;
- les anges qui disent *amin* : absents.

Aucun ajout.

**Points au comité** (déjà ouverts dans `notes.md`, rien de nouveau sur le fond) :
- les traductions de sens de 395a, 756 et 4474 ;
- la virgule du verset 6 ;
- le sens de *Du'a* (fait 11) ;
- **nouveau, sur l'image** : Papa montré en prière, de dos (l'ancien storyboard avait déjà ce point) ;
- les réponses d'Allah, dites par la voix sans texte à l'écran (point de l'ancien storyboard : on propose « seulement les dire »).

---

## 6. Avis du Pédagogue

**Objectif :** comprendre qu'en récitant al-Fatiha dans la prière, on parle à Allah, et qu'Allah répond.

**Relecture du 28 décembre 2026, avec la nouvelle question du milieu.** La question de l'étape 2 reste telle quelle : « Réciter al-Fatiha dans la prière, c'est comme… » → « Une conversation avec Allah ». La question du milieu ne doit ni la reprendre ni en donner la réponse. La première version (« Dans la prière, qui te répond ? ») la révélait : si l'enfant répond « Allah » au milieu de la vidéo, l'étape 2 n'est plus qu'une redite. Elle est remplacée.

**Première lecture de la nouvelle version : 18 / 20.** Corrections appliquées, sans toucher au texte de la leçon :
1. **Douceur et sens** : la mauvaise réponse « Seulement le soir » était envisagée. Elle est remplacée par « Seulement le vendredi », parce que « le soir » aurait brouillé la mission (« Ce soir, récite al-Fatiha… »). Les deux retours renvoient à l'image qui suit (le soleil qui passe sur le tapis), sans reproche.
2. **Actif** : la voix `05` (« Elle a sept versets… ») est un fichier à part. La phrase s'arrête net, en suspens, et la question tombe là où l'enfant attend la suite. La ligne `contexte` ne redit pas les sept versets, pour ne pas faire de ce détail une réponse.
3. **Sans distraction** (correction gardée de la première relecture) : la traduction du verset 2 s'affiche **après** la récitation, pas pendant.
4. **Porteur de sens** (correction gardée) : la fin revient à l'enfant, qui se met à côté de Papa sur son petit tapis (plan 13, principe 5).

**Note finale : 19 / 20, prête pour le comité.**

| # | Critère | Note | Pourquoi |
| --- | --- | --- | --- |
| 1 | Objectif unique | 2 | Tout sert « je parle à Allah, Il me répond ». La question du milieu prépare le secret : il vaut pour chaque prière. |
| 2 | Actif | 1 | Une vraie question, que l'enfant ne devine pas sans écouter, et dont la réponse arrive par la voix et par l'image. Mais elle porte sur un fait d'appui (« quand »), pas sur l'idée centrale, et elle tombe tôt (vers 16,5 s sur 57). C'est le prix de la règle « ne pas doubler l'étape 2 ». |
| 3 | Sans distraction | 2 | Pas de musique, pas d'effet. Récitation seule, textes posés au bon moment. |
| 4 | Porteur de sens | 2 | L'enfant voit ses parents prier plusieurs fois par jour ; retour à l'enfant à la fin. |
| 5 | Geste concret | 2 | La mission est inchangée, datée (« ce soir ») et observable. |
| 6 | Social | 2 | Le conseil aux parents est inchangé. |
| 7 | Adapté à l'âge | 2 | 14 mots au plus par phrase ; question de 6 mots ; deux choix courts, en français. |
| 8 | Douceur | 2 | Les deux retours renvoient à la vidéo, sans reproche. |
| 9 | Pas à pas | 2 | Première leçon de Coran. La question du milieu (quand ?) et celle de l'étape 2 (c'est comme quoi ?) se suivent sans se répéter. |
| 10 | Cohérence islamique | 2 | Rien de faux en mauvaise réponse, hadiths de Bukhari et Muslim, rien ne représente Allah, récitation humaine. |

Il n'y a aucun critère éliminatoire, et la question n'est pas évidente sans avoir écouté. Phrase la plus longue : 14 mots. Une seule personne nommée : Papa. Aucun accord pour l'enfant. Durée ≤ 60 s.

**Remarques gardées, sans correction** :
- « Mon serviteur » et « il aura ce qu'il a demandé » sont au masculin, parce que ce sont les mots du hadith (عبدي). On ne les change pas. Le conseil aux parents pourra dire qu'ils valent pour une fille comme pour un garçon, à voir avec le comité.
~~**Banque** : il faut retirer **b07** (« Qui te répond ? », qui révèle l'étape 2) et **b06** (même énoncé et même bonne réponse que la nouvelle question du milieu). Pour **b05** (vrai-faux sur le même fait) : la garder ou non, c'est au propriétaire de trancher (section 9).~~ (voir la décision ci-dessous)

---

## 7. Coût estimé (rien n'est commandé)

| Poste | Quantité | Prix | Coût |
| --- | --- | --- | --- |
| Images flux/dev 1024 × 576 | 9 images × 3 graines = 27 | ≈ 0,015 $ | 0,41 $ |
| Clips Kling 2.5 Turbo Pro (plans 1, 2, 13) | 3 × 5 s = 15 s | 0,07 $/s | 1,05 $ |
| Clips Hailuo 02 (plans 5, 9, 11) | 3 × 6 s = 18 s | 0,045 $/s | 0,81 $ |
| Voix MiniMax speech-02-hd (14 répliques et 5 de la pause) | ≈ 730 caractères | 0,10 $/1000 | 0,07 $ |
| **Total prévu** | | | **≈ 2,34 $** |
| Marge : refaire un clip Kling si Sources le refuse | 5 s | | + 0,35 $ → **≈ 2,70 $** |

C'est sous le plafond de 3 $ par vidéo. Les plans 7, 8, 10, 12 et 14 réutilisent des images ou des clips déjà payés. La récitation, le texte arabe, l'animation et le montage ne coûtent rien. Chaque dépense va dans `tools/fal/registre.csv`.

Ordre de commande conseillé, pour ne pas payer de clip sur une image refusée :
1. les 27 images (≈ 0,41 $) ;
2. le contrôle Sources des images ;
3. les 6 clips et les 19 voix (≈ 1,93 $).

---

## 8. Illustrations à créer

| Nom | Description (accessibilité) |
| --- | --- |
| `p01-salon-priere` | Le salon : Papa prie debout, de dos, face au mur ; l'enfant, de dos, le regarde depuis le canapé. |
| `p02-apres-priere` | Après la prière, l'enfant, de dos, se penche vers Papa assis sur son tapis. |
| `p03-livre-pupitre` | Un mushaf fermé, couverture verte unie, sur un pupitre de bois. |
| `p04-page-ornee` | Le mushaf ouvert, une page encadrée d'or et de violet, avec les sept versets d'al-Fatiha. |
| `p05-tapis-journee` | Un tapis de prière vide, où la lumière du soleil passe du matin au soir. |
| `p06-deux-tapis` | Un grand tapis de prière et un petit, côte à côte, face au mur. |
| `p09-univers` | La mer, des collines, une forêt et des montagnes sous un grand ciel clair. |
| `p11-allee-droite` | Une allée de jardin bien droite entre deux rangées d'arbres. |
| `p13-cote-a-cote` | L'enfant, de dos, se met sur le petit tapis à côté de Papa pour prier. |

---

## 9. Ce que le propriétaire a validé, et ce qui reste à trancher

**Validé le 28 décembre 2026** :
- le storyboard ;
- Papa montré de dos ;
- les paroles d'Allah seulement dites, par la même voix, sans texte ni lumière ;
- la récitation humaine du verset 2 (al-Hudhaify) à la place de la translittération lue ;
- les images dans le style des images validées de la Hijra : le `STYLE_DEFAUT` d'`essai.py`, sans clé `"style"` dans la commande. Ce choix remplace le bloc de la section 2 ;
~~**b07 à retirer de la banque** (`docs/conception/banque/lots/coran-al-fatiha/questions.json`) : « Dans la prière, tu récites al-Fatiha. Qui te répond ? » → Allah. Elle donne la réponse de l'étape 2 de la leçon.~~ (voir la décision ci-dessous)

**Exigence du propriétaire, appliquée (section 4)** : la question du milieu ne reprend pas la question de l'étape 2 (« Réciter al-Fatiha dans la prière, c'est comme… » → « Une conversation avec Allah »), qui reste telle quelle.

**À trancher** :
1. **La nouvelle question du milieu** : « Al-Fatiha, on la récite quand ? » → « Dans chaque prière » / « Seulement le vendredi ». Elle est recommandée, avec une pause vers 16,5 s, à la fin du plan 4. La question de secours est « Que disait Papa dans sa prière ? » → « الفاتحة » / « Une histoire », vers 8,5 s.
~~2. **b06 à retirer de la banque** si la question 1 est retenue : « Dans quelles prières récite-t-on al-Fatiha ? » → « Dans chaque prière », c'est le même énoncé et la même réponse. **b05** (vrai-faux, même fait) peut rester comme ressemblance « autre forme », ou être retirée aussi.~~ (voir la décision ci-dessous)

**Décision du propriétaire (28 décembre)** : on ne retire rien de la banque, qui reste la seule source des questions. **b06** devient la question de la pause (table `public.pauses_video`, migration 0004 ; sa réponse 4 est raccourcie en « Seulement le vendredi ») ; **b07** et **b05** restent pour les révisions et les ateliers : la même question peut revenir plus tard, mais pas deux fois dans la même leçon.

3. **La pause tôt** : à 29 % de la vidéo, et non au milieu. C'est la seule question de la leçon qui ne double ni l'étape 2 ni un fait secondaire. Sinon, garder la question de secours, qui tombe encore plus tôt.
4. **Papa en prière** : le point reste au comité, avec les traductions de sens de 395a, 756 et 4474, la virgule du verset 6 et le sens de *Du'a*.
5. **La durée** : environ 57 s, avec 2 s de silence avant la réponse d'Allah. Si on passe 60 s, on raccourcit les silences (section 3).
6. **Le coût** est inchangé : environ 2,34 $, ou 2,70 $ avec la marge, à prendre sur les 6 $ qui restent sur fal.ai. Les voix de la pause ont à peu près la même longueur qu'avant.
7. **Après la validation de la vidéo** (rien n'est fait ici) :
   - dans la leçon, `video` devient `coran-al-fatiha-v2` et la `pause_question` est ajoutée avec `t` mesuré ;
   - on écrit le script de montage ;
   - l'ancienne vidéo (`v_coran_al_fatiha.py`) et l'ancien storyboard sont mis de côté ;
   - b06 est la question de la pause ; b07 et b05 restent.

## Points à vérifier

- [ ] Chaque image relue par Sources avant d'en faire un clip : pas de lettres inventées, pas de visage, pas de personne en trop, un geste de prière juste.
- [ ] Les trois clips Kling : Papa ne s'incline pas et ne se prosterne pas ; les visages restent cachés (relire image par image).
- [ ] Les clips Hailuo : personne n'entre dans le cadre, ni bateau ni oiseau inventé au plan 9.
- [ ] La récitation `001002.mp3` est jouée entière, à vitesse 1,0, seule.
- [ ] Les sous-titres des versets sont copiés de `traduction_fr/1.json` par le script, pas retapés.
- [ ] Les voix : chaque réplique est égale au texte de la leçon (section 3) ; les mots arabes sont en écriture arabe ; Deep_Voice_Man, vitesse 1,0.


## 10. Le mushaf (décision du 28 décembre)

Le propriétaire veut que le mushaf soit reconnu comme le Coran, et non comme un simple livre. Plan 3 : l'image gardée (p03, graine 77), avec « القرآن الكريم » en or dans un médaillon et un double cadre doré, ajoutés par nos outils. Plan 4 (et plan 8) : la page d'al-Fatiha entièrement dessinée par nos outils, texte exact de `assets/quran/1.json`. L'image p04 de l'IA est écartée : ses fleurs en relief semblaient posées sur les pages, et ses pages étaient vides. Script : `tools/videos/fatiha_mushaf.py`. Règle pour tous les plans qui montrent le Coran : sur un pupitre ou une étagère, jamais par terre, rien dessus, aucun pied à côté, aucune écriture générée par l'IA, rien d'inconvenant autour.
