# Pilote vidéo : la Hijra (`sira-hijra`)

*Agents Réalisateur, Scénario et Sources, 21 décembre 2026. Suite à la décision du 21 décembre (`docs/decisions.md`) : vidéos de récits refaites en images générées par IA, animées par nous, avec une vraie voix humaine. Ce document est un **storyboard à valider** : rien n'est généré ni commandé.*

> **Mise à jour du 28 décembre 2026 (décisions de l'administrateur)** : la famille est dessinée (variante a), **l'enfant est montré de dos** ; Médine en fête reste **sans personne** (les gens de Médine sont des compagnons) ; vidéo **d'une minute au plus** avec la question au milieu ; vraie vidéo (images IA transformées en clips) au lieu des seuls mouvements de caméra ; voix de synthèse provisoire. Deux plans de comparaison des modèles sont générés d'abord (`tools/fal/commande.json`).

Fichiers lus : `agents/realisateur.md`, `agents/scenario.md`, `agents/sources.md`, `docs/decisions.md`, `docs/histoire/famille.md`, `assets/lessons/sira-hijra.json`, `docs/conception/banque/lots/sira-hijra/notes.md` et `faits.json`, `docs/storyboards/sira-hijra.md` (ancien storyboard), `assets/quran/cites/traduction_fr.json`, `lib/widgets/lesson_video.dart`.

**Ce que ce pilote corrige de l'ancien storyboard :** l'ancien plan 2 montrait « deux petites lumières » pour le Prophète ﷺ et Abou Bakr, et l'ancien plan 3 « des ombres de pas ». Depuis le 10 décembre, une lumière ou une ombre qui joue une personne pieuse est interdite : ces deux idées sont retirées. L'illustration `grotte_thawr` (« sous un ciel étoilé ») attache un décor de nuit à la grotte sans source : elle est remplacée.

---

## 1. Guide de style commun à toute l'appli

Ce guide vaut pour **toutes** les vidéos de récits (Sira, prophètes, sourates) et pour les décors de la famille. Le même bloc de style est collé à la fin de chaque prompt, mot pour mot.

### Format : 16:9 (proposé)

| | 16:9 (retenu) | 9:16 |
| --- | --- | --- |
| Lecteur de l'appli | `lib/widgets/lesson_video.dart` affiche toutes les vidéos en `AspectRatio(16 / 9)` : rien à changer. | Bandes noires dans le lecteur, ou lecteur à refaire. |
| Vidéos existantes | Plus de 100 vidéos en 1920 × 1080 : même cadre, même sous-titres, même outil (`tools/videos/film.py`). | Tout le reste de l'appli resterait en 16:9 : deux formats à tenir. |
| Récit | Les paysages (La Mecque dans sa vallée, la montagne de Thawr, les palmeraies de Médine) respirent en largeur. Le panoramique latéral, le mouvement le plus doux, y est naturel. | Fait « TikTok », mais coupe les paysages et pousse aux gros plans… donc aux personnages. |

**Règle de génération :** chaque image est générée **plus grande que le cadre** (2560 × 1440, ou 21:9 pour les plans en panoramique) pour laisser une marge au zoom et au glissement ; le rendu final est en 1920 × 1080. Un extrait 9:16 pourra être recadré plus tard pour un partage, sans rien générer de nouveau.

### Rendu

Illustration 3D stylisée façon film d'animation : formes arrondies et simplifiées, matières douces (sable poudré, pierre veloutée, tissus mats), petite profondeur de champ, lumière chaude et enveloppante, pas de réalisme photographique, pas de détail inquiétant. Ambiance calme et tendre, à hauteur d'enfant.

On **ne nomme aucun studio** dans les prompts (« Pixar style », « Ghibli style ») : on décrit le rendu. C'est plus sûr pour les droits et plus stable d'un outil à l'autre.

### Palette (univers Sira : `0xFFE1EEFF` fond, `0xFF1F4E8C` encre, `lib/models/universes.dart`)

| Rôle | Couleur | Hex |
| --- | --- | --- |
| Ciel, lointains, ombres douces | Bleu clair de l'univers | `#E1EEFF` |
| Nuit, ombres profondes | Indigo de l'univers | `#1F4E8C` |
| Sable, pierre claire | Sable chaud | `#E8C99A` |
| Roche, montagnes | Ocre rosé | `#C98B5E` |
| Murs de terre, briques | Terracotta douce | `#B9694A` |
| Palmiers, feuillage | Vert palme | `#5E8C4E` |
| Lumière chaude (soleil, lanternes) | Miel | `#F4B860` |
| Maison d'aujourd'hui (famille) | Crème, bois clair, bleu de l'univers | `#FFF6E8`, `#D9B48A` |

Pas de noir pur, pas de rouge vif (le rouge reste aux boutons de l'appli), pas de couleurs saturées criardes.

### Lumière

Une seule source principale, chaude et basse, des ombres douces bleutées. Pour un récit, la lumière est **un style, pas une information** : on ne choisit une heure (nuit, aube) que si le texte dit dit cette heure. Sinon : lumière dorée douce, **ciel hors cadre ou ciel clair sans astre**.

### Cadrage

- Caméra à hauteur d'enfant (1,10 m), objectif moyen, horizon bas pour les paysages.
- Un sujet par image, au tiers ; un tiers du cadre laissé calme pour le sous-titre (bas de l'image).
- Trois plans de profondeur nets (premier plan, sujet, lointain) : c'est ce qui permet l'animation en parallaxe (voir ci-dessous).
- Pas de vue « par les yeux » d'une personne pieuse (voir contrôle Sources, plan 9).

### Animation (faite par nous, avec `tools/videos/film.py`)

- Chaque image est découpée en 3 calques par une carte de profondeur (outil libre, sur l'ordinateur), puis animée : glissement en profondeur, zoom lent (5 à 10 % par plan), panoramique latéral.
- **Un plan nouveau toutes les 2 à 3 s** : les plans de plus de 4 s ont deux cadrages (A puis B) taillés dans la même image : aucune image de plus à générer.
- Effets légers, toujours lents : poussière, sable qui glisse, feuilles de palmier qui bougent, étoiles (seulement plan 5). Pas de clignotement, pas de transition rapide (charte, principe 4) : fondus de 0,3 s.
- Son : la voix, les bruits naturels (vent, pas sur le sable, cailloux, palmes), des voix joyeuses lointaines à Médine. Aucun instrument.

### Interdit dans toute image (liste commune)

1. Un prophète, un ange, un compagnon, une personne pieuse : ni visage, ni silhouette, ni ombre, ni main, ni pied, ni dos, ni trace qui « joue » la personne (lumière, étoile, halo, empreintes de ses pas, monture qui le désigne).
2. Toute personne tant que le comité n'a pas accepté les personnes ordinaires (variante (a)) ; même accepté : jamais de foule autour d'un personnage central.
3. Écriture générée : ni arabe, ni français, ni calligraphie (l'IA déforme les lettres). Tout texte est posé ensuite par nos outils, avec nos polices.
4. Armes, sang, feu, cris, visages en colère, ombres menaçantes, créatures, nuit effrayante.
5. Lune, pluie, nuages d'orage, météo marquée, sauf si le texte de la leçon les dit.
6. Animaux de récits faibles (pour la Hijra : **aucune araignée, aucune toile, aucun oiseau** près de la grotte).
7. Idoles, symboles d'autres religions, la Kaaba en gros plan (son aspect à l'époque n'est pas décrit dans nos sources), le Dôme du Rocher.
8. Instruments de musique joués ; objets modernes dans les scènes anciennes.
9. Logos, filigranes, signatures.

### Bloc de style (collé à la fin de chaque prompt)

```
STYLE: stylized 3D animated feature film still, soft rounded simplified shapes, matte velvety materials, warm gentle golden key light with soft bluish shadows, painterly textures, shallow depth of field, clear foreground / midground / background layers for parallax, calm and tender mood for young children, color palette of warm sand #E8C99A, rose ochre #C98B5E, soft terracotta #B9694A, palm green #5E8C4E, honey light #F4B860, pale blue sky #E1EEFF, deep indigo shadows #1F4E8C, no pure black, eye level of a child, 16:9 cinematic composition, empty calm lower third
```

### Négatifs communs (à ajouter à chaque plan)

```
NEGATIVE (all shots): text, letters, calligraphy, writing, watermark, logo, signature, weapon, sword, spear, blood, fire, angry face, scary, horror, monster, moon, crescent, storm, rain, lightning, spider, spider web, bird, dove, pigeon, idol, statue, cross, halo, glowing orb, god rays shaped like a figure, silhouette, shadow of a person, photorealistic, harsh contrast
```

Pour les plans sans personne (tous en variante (b)), on ajoute : `people, person, human, figure, face, hands, feet, footprints of bare feet, crowd, child, camel, horse, rider`.

**Cohérence :** la première image validée (plan 6, la montagne de Thawr) sert d'**image de référence de style** pour toutes les autres (paramètre « style reference » du générateur, même graine si l'outil le permet).

---

## 2. La scène de la famille : deux variantes

Texte dit (situation de la leçon, sans le prénom, comme le veut `famille.md`) : « Ta famille déménage dans une nouvelle ville. » / « Tout est nouveau, et ça fait un peu peur. » Puis, en écho, plans 12 et 15.

### Variante (b) : sans personne (prête, conforme aux règles actuelles)

| Plan | Ce qu'on voit | Prompt |
| --- | --- | --- |
| F1 | Le couloir de l'ancien appartement : des cartons fermés, les **clés de Papa** posées dessus, le **tablier de Maman** plié sur un carton. | `Interior of a small modern family apartment hallway on moving day, a few closed cardboard moving boxes stacked, a set of house keys on a blue keyring resting on top of a box, a folded cream apron on another box, bare walls with lighter rectangles where frames used to hang, soft afternoon light from a doorway. ` + STYLE |
| F2 | La **chambre de l'enfant, vide**, dans la nouvelle maison : un carton ouvert d'où dépasse une peluche, une **fenêtre nouvelle** sur des toits inconnus. | `An empty child's bedroom in a new home, bare wooden floor, one open cardboard box with a plush toy peeking out, a large new window showing unfamiliar rooftops of a small town, a little uncertain but gentle atmosphere, cool soft light inside and warm light outside. ` + STYLE |
| F3 (plan 12) | La même fenêtre, plus près : la lumière entre, un rideau bouge un peu. | `Close view of the same new bedroom window, a light curtain moving gently, warm light coming in and spreading on the floor, peaceful and reassuring. ` + STYLE |
| F4 (plan 15) | La chambre rangée : le carton vide plié, la peluche sur le lit, la fenêtre et sa lumière. | `The same child's bedroom now unpacked and cozy, a bed with the plush toy on the pillow, a folded empty cardboard box leaning against the wall, the new window glowing with warm light, feeling of home. ` + STYLE |

Négatifs : communs + `people, person, human, figure, face, hands, child, parent, reflection of a person`.

### Variante (a) : la famille montrée (en attente du comité)

Même décor que (b), mêmes plans F1 à F4 ; on ajoute les personnes d'aujourd'hui. **Trois règles en vigueur s'y opposent, à trancher avec le comité et l'administrateur :**

1. **L'enfant n'est jamais dessiné** (`famille.md` : la caméra voit ce qu'il voit). Le montrer, c'est lui donner un sexe, alors que l'appli parle à une fille comme à un garçon sans accord. Proposition : l'enfant **de dos ou de trois quarts dos**, cheveux et vêtements neutres, ou deux versions (fille, garçon) choisies selon le profil (double le nombre d'images de la famille).
2. **Un parent à la fois** (`famille.md`, règle 2) : certains enfants vivent avec un seul parent. Proposition : F1 montre **Papa** qui porte un carton (Maman reste hors champ, son tablier sur un carton) ; F2 montre **Maman** qui ouvre la porte de la chambre.
3. **Maman** : tenue couvrante, foulard, pas de gros plan sur le visage. À confirmer par le comité.

| Plan | Ce qu'on voit | Prompt (ajouté devant celui de (b)) |
| --- | --- | --- |
| F1a | Papa porte un carton vers la porte, vu de trois quarts, visage doux, souriant. | `A kind father in simple modern clothes carrying a cardboard box toward the front door, three-quarter back view, gentle smile barely visible, ` |
| F2a | Maman ouvre la porte de la nouvelle chambre ; l'enfant, de dos, sur le seuil, regarde la fenêtre. | `A mother in modest clothing and a soft headscarf opening the door of the empty room, seen from the side at a distance; a 7-year-old child seen from behind standing in the doorway looking at the window, neutral clothes, ` |
| F3a | L'enfant, de dos, devant la fenêtre. | `The child seen from behind standing at the new window, ` |
| F4a | L'enfant, de dos, assis sur son lit, la peluche dans les bras. | `The child seen from behind sitting on the bed hugging the plush toy, ` |

Négatifs (a) : communs + `close-up face, tight clothing, bare shoulders, crying child, angry adult, second child, siblings`.

**Médine en variante (a)** (plan 14) : des gens ordinaires **de loin seulement**, petits dans le cadre, sans visage lisible, tournés vers le hors-champ, **sans personnage au centre, sans chameau ni cavalier** (rien qui désigne l'arrivée du Prophète ﷺ dans l'image).

---

## 3. La liste des plans (15)

**Durée.** Le texte complet de la leçon (situation 17 mots + histoire 128 mots) dit par une voix vive (environ 2,8 mots par seconde, plus la formule ﷺ dite en entier) fait **environ 55 s**, pas 30 à 40 s. Sans rien couper, la **question au milieu** partage la vidéo en **deux parties de 30 s et 25 s** : c'est elle qui tient l'attention. Si l'administrateur veut 40 s en tout, la seule coupe sans toucher au fond est de **sortir la situation de la vidéo** (plans 1 et 2 affichés comme écran fixe de la leçon, comme aujourd'hui) : environ 48 s. Toute autre coupe du texte est une réécriture : elle repasse par Scénario, Sources et le Pédagogue.

**Texte dit :** exactement celui de la leçon, découpé. Seul changement de forme, pour l'écran : le verset 9:40 est écrit avec l'apostrophe de la traduction Hamidullah (`t’afflige`, apostrophe typographique), comme dans `assets/quran/cites/traduction_fr.json` ; la leçon écrit `t'afflige` (apostrophe droite) : à aligner (voir points à décider).

Légende : **Clip** = court clip vidéo IA de 5 s (2 au maximum). ★ = image forte.

### Partie 1

**Plan 1 · 3 s · la famille (F1)**
- Texte dit : « Ta famille déménage dans une nouvelle ville. »
- Image, prompt et négatifs : variante (b) F1 ou (a) F1a (section 2).
- Caméra : glissement latéral lent le long des cartons, les clés au premier plan. Son : écho d'une pièce vide, scotch qu'on déroule.
- Clip : non.

**Plan 2 · 3,5 s · la famille (F2)**
- Texte dit : « Tout est nouveau, et ça fait un peu peur. »
- Image : F2 ou F2a.
- Caméra : lente avancée vers la fenêtre (A : la chambre entière ; B : la fenêtre). Son : silence de pièce, une voiture au loin.
- Clip : non.

**Plan 3 · 5 s · La Mecque dans sa vallée**
- Texte dit : « À La Mecque, les Qouraych voulaient faire du mal au Prophète ﷺ. »
- Image : la vallée de La Mecque vue des hauteurs, maisons de terre claires serrées entre des montagnes ocre. Personne. Lumière douce de fin de journée, sans soleil visible.
- Prompt : `Wide view from a rocky hillside over an ancient small desert town of flat-roofed earthen houses nestled in a narrow valley between rose ochre mountains, 7th century Arabia, quiet and still, soft late golden light, sun not visible, empty streets, no landmarks, no temple. ` + STYLE
- Négatifs : communs + sans-personne + `Kaaba, black cube, mosque, minaret, dome, crowd, soldiers, tents, smoke`.
- Caméra : A plan large, panoramique de gauche à droite ; B recadrage plus serré sur les ruelles. Effet : un peu de sable qui glisse au premier plan. Son : vent.
- Clip : non.

**Plan 4 · 3 s · la permission**
- Texte dit : « Allah lui a permis de partir à Médine. »
- Image : une porte de bois s'ouvre sur un chemin qui sort de la vallée et file vers des collines lointaines.
- Prompt : `A simple old wooden door of an earthen house standing half open, beyond it a sandy path winding out of the valley toward distant soft hills, calm open horizon, sense of a journey beginning. ` + STYLE
- Négatifs : communs + sans-personne + `hand on door, shadow in doorway, light beam shaped like a figure`.
- Caméra : avancée lente à travers la porte (parallaxe : chambranle au premier plan). Son : vent léger.
- Clip : non.

**Plan 5 · 3,5 s · le départ, la nuit**
- Texte dit : « Il est parti la nuit, avec son ami Abou Bakr. »
- Image : le chemin vide sous un ciel étoilé, sans lune, collines bleu indigo.
- Prompt : `An empty sandy path between dark blue desert hills at night under a calm starry sky, no moon, the path leading away into the distance, peaceful deep indigo tones with a faint warm glow on the sand. ` + STYLE
- Négatifs : communs + sans-personne + `footprints, two lights, lanterns, torch, glowing dots, camels, moon`.
- Caméra : glissement vers l'avant le long du chemin. Effet : étoiles qui scintillent très lentement (pas de clignotement). Son : vent de nuit, grillons discrets.
- Clip : non.

**Plan 6 · 4 s · la grotte de Thawr**
- Texte dit : « Ils se sont cachés dans une grotte, la grotte de Thawr. »
- Image : la montagne de Thawr, rocheuse, et une petite entrée de grotte sombre au milieu des rochers. Ciel hors cadre ou ciel clair sans astre (aucune heure).
- Prompt : `A rugged rocky desert mountain with large rounded boulders, a small dark cave opening tucked among the rocks halfway up, seen from below at a distance, soft warm diffuse light, sky barely visible and plain, timeless and quiet. ` + STYLE
- Négatifs : communs + sans-personne + `stars, night, sunrise, sunset, spider web, nest, bird, tree at the entrance, light coming from inside the cave`.
- Caméra : A plan large, montée lente vers la grotte ; B recadrage sur l'entrée. Son : vent dans les rochers.
- Clip : non. **Image de référence de style** pour toute l'appli.

**Plan 7 · 2,5 s · on les cherche**
- Texte dit : « Les Qouraych les cherchaient partout ! »
- Image : un sol de sable et de cailloux couvert de traces de sandales qui partent dans tous les sens. Rien d'autre.
- Prompt : `Close-to-ground view of sandy pebbly desert ground covered with many sandal prints going in all directions, a little dust in the air, warm soft light, playful rather than threatening. ` + STYLE
- Négatifs : communs + sans-personne + `blood, dark mood, weapons on ground, torches`.
- Caméra : panoramique rapide mais doux (le seul plan un peu vif). Son : pas qui vont et viennent, lointains, sans voix.
- Clip : non.

**Plan 8 ★ · 5 s · juste au-dessus**
- Texte dit : « Ils sont arrivés juste au-dessus de la grotte. » Puis **2 s de silence** (seuls les pas et les cailloux).
- Image : l'entrée de la grotte vue de l'extérieur, en contre-plongée ; sur la corniche de roche juste au-dessus, des traces de sandales fraîches et quelques petits cailloux qui roulent vers le bord.
- Prompt : `Low-angle view of a small dark cave opening in a rocky mountainside; on the rock ledge directly above the opening, fresh sandal prints in the dust and a few tiny pebbles rolling toward the edge, a thin trickle of dust falling past the cave mouth, tense but gentle stillness, soft warm light. ` + STYLE
- Négatifs : communs + sans-personne + `feet, legs, sandals worn by someone, shadow on the ledge, spider web, bird, nest, eyes in the dark, light inside the cave`.
- Caméra : très lente avancée ; les cailloux tombent dans le silence. Son : pas qui s'arrêtent, puis le silence, un caillou.
- **Clip IA n° 1** : les cailloux et la poussière qui tombent de la corniche devant l'entrée, caméra fixe. Prompt clip : `Camera static. Tiny pebbles and a thin stream of dust slowly fall from the rock ledge past the dark cave opening, settling gently. Nothing else moves. No people.`

**Plan 9 · 4,5 s · la parole d'Abou Bakr**
- Texte dit : « Abou Bakr a dit : s'ils regardent sous leurs pieds, ils nous verront ! »
- Image : gros plan sur le bord de la corniche : une trace de sandale tout au bord, et juste dessous, le noir de l'entrée.
- Prompt : `Extreme close-up of the edge of a rock ledge, one sandal print right at the edge in the dust, just below it the deep dark opening of a cave, a single small pebble balanced on the edge, soft warm light, intimate and suspenseful but not scary. ` + STYLE
- Négatifs : communs + sans-personne + `feet, toes, eyes, face in the dark, view from inside the cave`.
- Caméra : A la trace ; B descente lente vers le noir de l'entrée. Son : un souffle de vent, rien d'autre.
- Clip : non.

**⏸ Question au milieu (prédiction)** : voir section 5. La vidéo s'arrête ici (environ 30 s).

### Partie 2

**Plan 10 · 6 s · la réponse**
- Texte dit : « Le Prophète ﷺ a répondu : que penses-tu de deux, quand Allah est le troisième ? »
- Image : la montagne de Thawr en très grand plan, immense et calme ; la grotte, minuscule.
- Prompt : `Very wide calm view of a vast rocky desert mountain range, a tiny cave opening barely visible in the side of one mountain, immense peaceful space, soft warm even light, plain pale sky, deep stillness and serenity. ` + STYLE
- Négatifs : communs + sans-personne + `light rays from the sky onto the cave, glowing cave, stars, sun disk, three of anything symbolic`.
- Caméra : recul très lent qui révèle l'immensité (A), puis repos (B). Son : le vent s'apaise.
- Clip : non.

**Plan 11 · 5,5 s · le verset 9:40**
- Texte dit : « Ne t’afflige pas, car Allah est avec nous. » Puis **2 s de silence**.
- À l'écran : le verset en sous-titre, mot pour mot Hamidullah, suivi de « (Coran, 9:40) ».
- Image : l'entrée de la grotte, apaisée : la poussière est retombée, la corniche est vide.
- Prompt : `The small cave opening in the rocky mountainside, now perfectly calm, dust settled, the ledge above empty and smooth, soft warm light, gentle and reassuring atmosphere. ` + STYLE
- Négatifs : communs + sans-personne + `light from inside the cave, halo, glow, sun rays into the cave, footprints`.
- Caméra : quasi fixe, respiration très lente (zoom 3 %). Son : silence, un souffle doux.
- Clip : non.

**Plan 12 · 2,5 s · ne sois pas triste (retour à l'enfant)**
- Texte dit : « Cela veut dire : ne sois pas triste. »
- Image : F3 (la nouvelle fenêtre, la lumière qui entre), ou F3a.
- Caméra : la lumière s'étend sur le plancher. Son : un oiseau dehors (ville d'aujourd'hui).
- Clip : non.

**Plan 13 · 2,5 s · Médine au loin**
- Texte dit : « Puis ils sont arrivés à Médine. »
- Image : le chemin débouche sur une grande palmeraie et des maisons basses ; personne.
- Prompt : `A sandy path arriving at a lush oasis town, rows of tall date palms and low earthen houses, wide welcoming view, soft warm light, green and gold tones. ` + STYLE
- Négatifs : communs + sans-personne + `camel, rider, caravan, footprints on the path, mosque, minaret, dome`.
- Caméra : glissement vers l'avant entre les palmiers (premier plan de palmes). Effet : palmes qui bougent. Son : vent dans les palmes.
- Clip : non.

**Plan 14 · 4 s · la joie de Médine**
- Texte dit : « Les gens de Médine étaient fous de joie ! »
- Variante (b) : une ruelle de Médine, portes ouvertes, palmes, tissus colorés tendus entre les maisons, des tambourins (daf) **posés** sur un muret, des lanternes accrochées, éteintes.
  - Prompt : `A lively-looking street of an ancient oasis town with low earthen houses, all wooden doors wide open, colorful fabrics hung between the houses and fluttering, palm fronds, two round frame drums resting on a low wall, unlit hanging lanterns, festive and joyful atmosphere without any people, warm bright light. ` + STYLE
  - Négatifs : communs + sans-personne + `musician, hands on drum, camel, rider, crowd`.
- Variante (a) : la même rue, et des gens ordinaires **au loin**, petits, sans visage lisible, qui lèvent les bras, regardent vers le hors-champ.
  - Prompt : `… with small distant groups of ordinary townspeople seen from far away and from behind, raising their arms joyfully toward something outside the frame, faces not visible, no central figure, ` + même suite.
  - Négatifs (a) : communs + `close-up, faces, central figure, man on camel, rider, procession leader, halo, person in white at the center`.
- Caméra : A panoramique dans la rue ; B tissus et palmes. Son : voix joyeuses au loin (sans paroles ni chant).
- **Clip IA n° 2** : les tissus et les palmes qui bougent dans la rue en fête, caméra qui avance doucement. Prompt clip : `Slow dolly forward along the festive street, colorful fabrics and palm fronds flutter joyfully in the breeze. No people appear. No one enters the frame.`

**Plan 15 · 5 s · la phrase à retenir**
- Texte dit : « **Quand Allah est avec moi, je n'ai rien à craindre.** »
- Image : F4 (la chambre rangée, la fenêtre et sa lumière), ou F4a. La phrase s'écrit en grand (nos polices).
- Caméra : recul lent, la phrase apparaît mot à mot. Son : voix seule, puis 1,5 s de silence.
- Clip : non.

**Total :** environ 30 s (partie 1) + 25 s (partie 2) = **55 s** ; 15 plans, 25 cadrages (un nouveau toutes les 2,2 s en moyenne), 2 clips IA.

---

## 4. Contrôles Sources, plan par plan

| Plan | Texte dit : case | Image : contrôle | Statut |
| --- | --- | --- | --- |
| 1, 2, 12, 15 | Cadre (situation, morale du narrateur, phrase à retenir) | Famille : (b) conforme ; (a) en attente du comité (personnes ordinaires, enfant dessiné, deux parents). | (b) ✅ / (a) ⏳ |
| 3 | F, Ibn Hicham, *Ar-Rahiq* (fait 01, `a_verifier`), appui 9:40 « banni » | Aucune personne, aucune violence, rien sur ce que voulaient faire les Qouraych. Pas de Kaaba en gros plan. Lumière de fin de journée = style, pas une heure dite. | ✅ (fait 01 au comité) |
| 4 | F, al-Bukhari 3905 (fait 02) | Une porte ouverte = la permission (symbole d'un **événement**, pas d'une personne). Aucune main, aucune ombre dans l'embrasure. À confirmer par le comité : la porte ne doit pas être lue comme « sa » porte. | ✅ (point léger au comité) |
| 5 | F, 3905 (Abou Bakr) ; « la nuit » : Ibn Hicham, fait 05 `a_verifier` | La nuit est montrée **parce que le texte la dit** ; si le comité retire « la nuit », le ciel étoilé est remplacé par un ciel neutre. **Pas de lune**, pas de deux lumières, pas d'empreintes (ancien storyboard corrigé). | ⏳ (dépend du fait 05) |
| 6 | F, 3905 (« une grotte du mont Thawr »), 9:40 | Aucune heure, aucune araignée, aucune toile, aucun nid, aucun oiseau, aucun arbre devant l'entrée, aucune lumière qui sort de la grotte. | ✅ |
| 7 | F, 3653 et Muslim 2381 (implicite : « cherchaient partout » est un résumé du narrateur ; à garder en cadre-résumé) | Les poursuivants ne sont que des **traces de sandales** : ni corps, ni armes, ni torches. Ton joueur, pas menaçant. | ✅ |
| 8 ★ | F, Muslim 2381 (« les pieds des associateurs au-dessus de nos têtes »), 3653 | **On ne montre pas leurs pieds** (personnes ordinaires, comité) ni l'intérieur de la grotte. Traces fraîches et cailloux : un détail de décor qui illustre « juste au-dessus », sans rien ajouter (pas d'heure, pas de météo). Pas d'yeux dans le noir. | ✅ |
| 9 | F, al-Bukhari 3653, au discours indirect (pas de guillemets) | **Aucune vue de l'intérieur de la grotte** : une caméra placée dedans serait le regard du Prophète ﷺ et d'Abou Bakr, une représentation que la règle réserve au comité. Plan pris dehors, sur la corniche. | ✅ |
| 10 | F, al-Bukhari 3653, discours indirect | Aucune lumière du ciel sur la grotte (ce serait la *sakina* du verset, qui n'est pas dans le texte de la leçon, ou un symbole de présence). Pas de chiffre 3 ni d'objet triple symbolique. | ✅ |
| 11 | F, Coran 9:40, Hamidullah **mot pour mot** : « Ne t’afflige pas, car Allah est avec nous. » (vérifié dans `assets/quran/cites/traduction_fr.json`, relevé du 14 décembre 2026) | Aucune lumière, aucun halo : Allah n'est représenté par rien. Le verset est affiché avec sa référence. | ✅ |
| 12 | C, explication du narrateur | Retour à la chambre : conforme (b). | ✅ |
| 13 | F, Sira (arrivée) ; appui 3925 | Aucun chameau, aucun cavalier, aucune trace sur le chemin : rien ne « joue » l'arrivée du Prophète ﷺ. Pas de mosquée (elle n'existe pas encore). | ✅ |
| 14 | F, al-Bukhari 3925 | (b) : tissus, palmes, daf **posés** (aucun instrument joué), lanternes **éteintes** (allumées, elles diraient « la nuit » sans source). C'est un décor de fête **général**, à noter comme cadre. Pas de chant (le chant « Tala'a al-badru » n'est pas retenu). (a) : gens de loin, de dos, sans personnage central. | (b) ✅ / (a) ⏳ |

**Relecture contradictoire.** Points cherchés et écartés : l'araignée, les colombes, l'arbre devant la grotte (absents) ; les trois nuits dans la grotte (3905, pas dans la leçon : aucune image de nuit dans la grotte) ; Asma et le sac de provisions, les deux montures, le guide (3905, pas dans la leçon : rien montré) ; Souraqa (pas dans la leçon) ; la lune de la Hijra (aucune source relevée : absente). Une omission est permise, aucun ajout n'est fait.

**Dans les prompts, pour l'IA :** les mots « Prophet », « Muhammad », « Abu Bakr », « Hijra », « Mecca », « Medina », « Quraysh » ne sont **jamais** écrits : ils pousseraient le générateur à dessiner des personnages ou des monuments. On décrit seulement des lieux et des objets.

**Contrôle à la réception :** chaque image générée est relue par Sources avant l'animation, avec la liste des interdits (section 1) : visages ou silhouettes cachés dans les rochers, formes humaines dans les nuages, lettres parasites. Une image douteuse est jetée, pas retouchée.

---

## 5. La question au milieu et la fin

### Question de prédiction (après le plan 9, la vidéo est en pause)

Le narrateur (cadre) : « Les Qouraych sont juste au-dessus. Ils sont deux dans la grotte. Mais qui est avec eux ? »

| Choix | Bon ? | Retour |
| --- | --- | --- |
| Allah | ✅ | « Oui ! Écoute ce que le Prophète ﷺ a répondu… » (la vidéo reprend au plan 10) |
| Les Qouraych | ❌ | « Les Qouraych sont au-dessus, pas avec eux. Écoute la réponse du Prophète ﷺ… » (la vidéo reprend aussi) |

Pourquoi ce choix : la réponse est donnée par le hadith lui-même (« deux, quand Allah est le troisième »), l'enfant devine puis découvre. On n'a **pas** retenu « Que va dire le Prophète ﷺ ? » : les mauvaises réponses lui prêteraient des paroles qu'il n'a pas dites (décision du 14 décembre). La mauvaise réponse ne dit rien de faux sur Allah (décision du 10 décembre, point 4). Pas de « Personne », qui le dirait. **Cadre : à faire relire par Sources et le Pédagogue avant le comité.**

### La fin

Plan 15 : la phrase à retenir de la leçon, inchangée : « **Quand Allah est avec moi, je n'ai rien à craindre.** » Elle fait 10 mots (la règle de Scénario en veut 8) : elle était déjà validée ainsi, on ne la change pas dans ce pilote.

Après la vidéo, la question fixe de la leçon reste celle de l'appli (sa réécriture en vrai/faux est proposée par `docs/conception/banque/lots/sira-hijra/notes.md`, au comité).

---

## 6. Coût estimé et ce que l'administrateur doit fournir

### Volume du pilote

| Poste | Nombre | Essais | Générations |
| --- | --- | --- | --- |
| Images des récits (plans 3 à 11, 13, 14b) | 11 | × 3 | 33 |
| Famille variante (b) : F1 à F4 | 4 | × 3 | 12 |
| Famille variante (a) : F1a à F4a + Médine 14a | 5 | × 3 | 15 |
| Images d'essai du style (avant tout) | 3 | × 3 | 9 |
| **Total images** | **23** | | **≈ 70** |
| Clips vidéo IA de 5 s (plans 8 et 14) | 2 | × 3 | 6 clips |

### Coût (ordre de grandeur, à confirmer le jour de l'achat : les prix changent vite)

| Poste | Estimation |
| --- | --- |
| Images : un mois d'abonnement d'un générateur d'images avec usage commercial (≈ 10 à 30 €), ou paiement à l'image par API (≈ 0,03 à 0,08 € l'image, soit 2 à 6 € pour 70) | **5 à 30 €** |
| Clips : 6 essais de 5 s chez un générateur vidéo (≈ 0,5 à 1,5 € l'essai) | **3 à 10 €** |
| Découpage en calques, animation, montage, sous-titres | 0 € (outils libres, sur l'ordinateur) |
| Voix humaine | 0 € si enregistrée par un proche ; sinon une voix professionnelle (devis, souvent 30 à 100 € pour une série) |
| **Total pilote** | **≈ 10 à 40 €** (hors voix professionnelle) |

**Pour toute l'appli (budget visé : 50 à 150 €) :** environ 40 récits × 60 générations, c'est trop si chaque récit repart de zéro. Pour tenir le budget : une **banque de décors réutilisés** (La Mecque, la vallée, Thawr, Médine, la maison de la famille servent dans plusieurs récits), des clips IA seulement pour les récits majeurs, et un abonnement pris **un ou deux mois**, le temps de tout générer d'un bloc après le pilote.

### Ce que l'administrateur doit fournir ou décider

1. **Le générateur d'images** (et son compte payant, avec droit d'usage commercial écrit dans ses conditions) ; le générateur de clips si on garde les 2 clips. Nous préparons les prompts ; nous ne créons aucun compte et ne payons rien.
2. **Le format 16:9** : accord (recommandé).
3. **La durée** : 55 s avec la question au milieu (recommandé), ou 48 s en sortant la situation de la vidéo.
4. **La variante de la famille** : (b) tout de suite, (a) seulement après l'avis du comité ; et, pour (a), les trois points de la section 2 (l'enfant dessiné ou de dos, un ou deux parents, la tenue de Maman).
5. **La voix humaine** : 18 répliques enregistrées (les 15 plans, la question et ses deux retours), une par fichier `01.wav` à `18.wav`, pièce calme, téléphone posé à 20 cm, voix douce et vive ; la formule ﷺ dite en entier. Le nom de l'enfant n'est jamais dit.
6. **Au comité** : la variante (a) ; la porte du plan 4 ; « la nuit » (fait 05) et donc le ciel étoilé du plan 5 ; le complot (fait 01) ; les tambourins posés et les lanternes éteintes du plan 14.
7. **L'apostrophe du verset** : aligner la leçon (`t'afflige`) sur Hamidullah (`t’afflige`), un changement de forme seulement.
8. **Le test à la maison** : montrer le pilote à l'enfant de 7 ans (et si possible à un ou deux autres) avant de refaire les autres vidéos, comme prévu le 21 décembre.

## Points à vérifier

- [ ] Image de référence de style (plan 6) validée avant de générer le reste.
- [ ] Chaque image relue par Sources à la réception (section 4).
- [ ] Les deux clips IA : aucune personne n'entre dans le cadre (relire image par image).
- [ ] Voix : chaque réplique égale au texte de la leçon (`tools/voix/sira-hijra.json`, à refaire selon ce découpage).
