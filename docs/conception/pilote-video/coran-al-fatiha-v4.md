# Vidéo de récit : al-Fatiha, version 4 « un petit film vivant » (`coran-al-fatiha`)

*Agents Réalisateur, Designer enfant, Designer fonctionnel, Sources et Pédagogue, 29 décembre 2026. Ce document remplace, pour la mise en scène, la version de `coran-al-fatiha.md` refusée par le propriétaire (« les personnes ne bougent pas, il n'y a pas de vie »). Le fond religieux, les références et le tableau Sources de `coran-al-fatiha.md` (section 5) restent valables. Ce document est un **storyboard à valider** : rien n'est généré, rien n'est payé, aucun autre fichier n'est modifié.*

Fichiers lus : `docs/conception/pilote-video/coran-al-fatiha.md`, `assets/lessons/coran-al-fatiha.json`, `docs/histoire/famille.md`, `agents/realisateur.md`, `agents/designer-enfant.md`, `agents/designer-fonctionnel.md`, `agents/pedagogue.md`, `agents/sources.md`, `docs/charte-pedagogique.md`, `essais/fal/fatiha/controle.md`, `essais/fal/catalogue.md`, `tools/fal/fal.py`, `tools/fal/registre.csv`, `tools/videos/fatiha_mushaf.py`, les images `essais/fal/fatiha/images/p01-k1.jpg` et `p13-k1.jpg`, les clips de `essais/fal/fatiha/clips/` (Kling = 1920 × 1080), et les durées de `assets/audio/quran/001001.mp3` à `001007.mp3`.

---

## 1. L'idée

**Avec al-Fatiha, je parle à Allah.** Valeur : *Du'a*, parler à Allah.

Le film raconte une petite scène vraie, à hauteur d'enfant, en trois temps :

1. **Le jeu, puis l'écoute.** Papa prie debout sur son tapis. Derrière lui, l'enfant joue par terre avec des cubes en bois et un petit chameau en bois. On entend, à voix basse, « Al-hamdu lillahi rabbi l-'alamin » (al-Hudhaify). L'enfant **s'arrête net**, le chameau dans la main, lève la tête et écoute. C'est la réponse à « l'enfant est figé, il ne joue pas ».
2. **Les questions, assis ensemble.** La prière est finie. Papa est assis au bout de son tapis, l'enfant en face de lui, de dos. L'enfant pose ses questions ; **Papa répond lui-même, ses lèvres bougent**. Il raconte al-Fatiha, le secret (Allah répond) et les deux réponses d'Allah.
3. **On y va ensemble.** L'enfant se lève d'un bond : « Moi aussi, je veux parler à Allah ! » Papa le prend par la main. Ils marchent jusqu'aux tapis et **prient ensemble**, debout, mains sur la poitrine. L'enfant dit la phrase à retenir.

**Le fil caché** : le verset que l'enfant entend au début (1:2) est celui que Papa lui explique au milieu. L'enfant le réentend en entier au plan 6 et comprend : « c'est ça que Papa disait ».

**Image forte (plan 8)** : l'enfant immobile, la main de Papa sur son épaule, 2 s de silence, puis Papa rapporte : « Et Allah répond : Mon serviteur M'a loué. » Rien ne représente Allah : pas de lumière, pas de ciel, pas d'effet. On voit seulement un enfant qui écoute.

**Le narrateur disparaît.** Il n'y a que deux voix : Papa (de synthèse, lèvres synchronisées quand on voit son visage) et l'enfant (voix d'enfant de synthèse provisoire, toujours de dos). La voix de synthèse ne récite jamais le Coran : la récitation est toujours celle d'al-Hudhaify, fichiers entiers.

### Ce qui change par rapport à la version refusée

| Avant | Maintenant |
| --- | --- |
| Narrateur qui raconte | Papa qui parle, lèvres synchronisées ; l'enfant qui demande |
| L'enfant assis, figé | L'enfant joue, s'arrête pour écouter, se penche, se redresse, se lève, marche, prie |
| Tapis vides (plans 5, 6, 7, 10) | Supprimés ; le soleil passe maintenant sur Papa qui prie (plan 4) |
| Paysage et allée (plans 9, 11, 12) | Supprimés : Papa montre la fenêtre (plan 7) ; le droit chemin est dit par Papa (plan 9) |
| 6 clips sur 14 plans | 9 clips Kling sur 11 plans ; seuls les 2 plans du mushaf sont dessinés par nos outils |

---

## 2. Règles de mise en scène (communes à tous les plans)

1. **La prière** n'est montrée que **debout, mains sur la poitrine** (main droite sur la gauche). Jamais d'inclinaison, de prosternation ni d'assise de prière. Papa a les **pieds au bout arrière** d'un vrai tapis de prière, dont **le long côté pointe vers le mur** (correction de p01-k1, où le tapis est posé de travers : voir K0).
2. **Personne ne passe devant Papa** quand il prie. Pendant la prière, l'enfant reste **derrière lui**, à environ deux mètres, et ses jouets aussi (cubes et chameau : ils ne roulent pas ; pas de balle ni de petite voiture).
3. **L'enfant est toujours de dos** : nuque, cheveux, dos, épaules, mains. Jamais de joue, de profil ni de visage. Sa tête ne tourne pas de plus d'un quart de tour. Il est toujours **au premier plan ou de dos à la caméra**.
4. **Papa** est clairement adulte : barbe courte, carrure d'homme, **pull beige** et pantalon kaki (le même que dans la Hijra et dans p01-k1), pieds nus sur le tapis. Il est une personne ordinaire : on voit son visage de trois quarts quand il parle (plans 2, 5, 7, 8, 9), jamais en très gros plan.
5. **Le salon est le même partout** : mur crème uni, fenêtre à droite avec rideau, commode bleue à gauche, plante, parquet clair. Il n'y a ni cadre, ni miroir, ni écran, ni écriture.
6. **Rien ne représente Allah** : pas de rayon, de halo, de lumière qui descend, de ciel « qui répond ». Les réponses d'Allah sont rapportées par Papa, d'une voix calme, sans écho ni changement de ton.
7. **Le Coran** : le mushaf est seulement celui de `tools/videos/fatiha_mushaf.py` (couverture « القرآن الكريم » en or, page aux sept versets tirée de `assets/quran/1.json`). L'IA ne dessine aucun livre ouvert, aucune écriture. Dans les clips, le mushaf n'apparaît pas.
8. **Son** : la pièce (horloge lointaine, rideau, parquet), les pas pieds nus, le petit « toc » des cubes **avant** la récitation seulement. **Pendant la récitation, aucun autre son que le silence de la pièce** ; jamais de voix par-dessus. Aucun instrument.
9. **Rien qui fait peur** : pas de sursaut, de bruit fort ni de chute de cubes.

### La place de l'enfant dans la prière finale : à la droite de Papa

**Choix : sur son petit tapis vert, à la droite de Papa, presque à la même hauteur** (vu de dos, l'enfant est à droite de l'image, comme dans p13-k1).

- **Le plus juste** : quand deux personnes prient ensemble, celui qui suit se met à la droite de celui qui dirige. C'est ce que le Prophète ﷺ a fait avec Ibn 'Abbas, qui était un garçon : il l'a fait passer de sa gauche à sa droite (Sahih al-Bukhari, chapitre « Quand ils ne sont que deux, le suiveur se tient à la droite de l'imam » ; **numéro à vérifier par le comité**, rien n'est écrit dans la vidéo).
- **Le plus sûr à animer** : vus de dos, côte à côte, les deux restent visibles sans que l'un cache l'autre ; la caméra n'a pas à se placer de côté (ce qui montrerait le profil de l'enfant) ; personne ne passe devant personne ; l'enfant peut copier le geste de Papa (mains sur la poitrine), ce qui se voit bien.
- **Derrière Papa** serait la place d'une fille (hadith d'Anas sur la prière avec l'orphelin et la vieille dame, al-Bukhari ; numéro à vérifier). Mais en vue de dos, Papa cacherait l'enfant ; il faudrait un angle de côté, donc un profil d'enfant. **Point à trancher** : l'enfant des images a les cheveux courts et se lit comme un garçon. Si le propriétaire veut un enfant neutre, on garde la droite pour l'animation et on le note au comité.

---

## 3. Les images de départ : retouches FLUX Kontext de p01-k1

Toutes les images de départ viennent de **p01-k1** (le salon, Papa de dos, mains sur la poitrine, l'enfant sur une petite chaise). On fait d'abord **une retouche de base, K0**, qui corrige deux défauts de p01-k1. Toutes les autres images sont des retouches de K0, donc **de p01-k1 au deuxième passage** : c'est ce qui garde exactement la même pièce, le même tapis et le même Papa d'une image à l'autre.

Phrase ajoutée à la fin de chaque instruction (notée **[GARDE]**) :
`Keep exactly the same room, the same father (short beard, beige sweater, khaki trousers, barefoot), the same lighting, colors and stylized 3D animation style. The child is only ever seen from behind: no face, no cheek, no profile. No text, no writing, no frames, no mirror, no screen, no light rays or halo.`

| Image | Pour | Instruction Kontext (anglais), retouche de… |
| --- | --- | --- |
| **K0** · base | plan 4, et base de toutes les autres | *de p01-k1* : `Rotate the orange prayer rug so that its long side points straight toward the cream wall, its far end touching the wall; the father stands on the near end of the rug, both feet at the back edge, facing the wall, right hand over left hand on his chest. Remove the child and the small chair. Lay a small green child-size prayer rug rolled up near the blue chest of drawers on the left.` + [GARDE] |
| **K1** · le jeu | plan 1 | *de K0* : `Add a 7-year-old child sitting cross-legged on the wooden floor about two meters behind the father, seen from behind, back to the camera, in the lower right foreground, playing with a few wooden blocks and a small wooden camel toy on the floor in front of him, away from the prayer rug. The father keeps praying standing, hands on his chest.` + [GARDE] |
| **K2** · assis ensemble | plans 2, 5, 7, 9 | *de K0* : `Medium shot, camera closer and lower at a child's eye level. The prayer is over: the father now sits cross-legged on the near end of his prayer rug, turned toward the camera in a gentle three-quarter view, smiling softly, his face clearly visible. In the left foreground, close to the camera, the 7-year-old child kneels facing him, seen only from behind: back of the head, shoulders and back, no face. Unroll the small green rug beside the big rug.` + [GARDE] |
| **K3** · la main sur l'épaule | plan 8 ★ | *de K2* : `The father gently rests his right hand on the child's shoulder and looks at the child with a calm, tender expression. The child stays still, seen only from behind.` + [GARDE] |
| **K4** · on y va | plan 10 | *de K0* : `The father no longer prays: he stands near the sofa side of the room, holding the hand of the 7-year-old child; both are seen from behind, back to the camera, a few steps behind the rugs, about to walk toward them. The big orange prayer rug points toward the wall; the small green child-size rug is now unrolled just to the right of it, at the same level.` + [GARDE] |
| **K5** · prier ensemble | plan 11 | *de K0* : `The 7-year-old child, seen only from behind, now stands on the small green prayer rug just to the right of the father, nearly at the same level, facing the wall like him, right hand over left on the chest, copying him. Both are barefoot. Two small slippers rest on the floor behind the green rug.` + [GARDE] |

On commande **une retouche par image**, puis une seconde seulement si l'image est refusée au contrôle (budget : 6 + 4 de secours). Si Kontext ne sait pas rapprocher la caméra pour K2, on recadre et on agrandit la partie centrale de K2 avec nos outils, sans rien payer.

**Contrôle à la réception de chaque image** (Sources) : tapis orienté vers le mur, pieds au bout arrière, mains sur la poitrine, aucune joue ni profil d'enfant, aucun objet devant Papa, aucune écriture, même pièce et même Papa que p01-k1.

---

## 4. Les plans (11, environ 59,5 s)

**Interdits Kling**, collés dans le `negative_prompt` de chaque clip (noté **[NEG]**) :
`bowing, prostration, kneeling in prayer, sitting in prayer, child's face visible, child turning around, child's profile, cheek, someone walking in front of the praying father, toy rolling toward the father, text, letters, writing, book, mirror, screen, picture frames, light rays, halo, glowing light, extra person, second child, shoes on the rug, fast motion, scary`

Et à la fin de chaque prompt (noté **[FIN]**) : `Calm, gentle, stylized 3D animation, warm late-afternoon light. The child's face is never visible. No bowing, no prostration. No one walks in front of the praying father.`

Voix : **Papa** = MiniMax speech-02-hd, voix d'homme grave et douce (Deep_Voice_Man, comme l'ancien narrateur, ou une autre à choisir à l'écoute), vitesse 1,0, `language_boost` French, mots arabes en écriture arabe. **Enfant** = voix d'enfant MiniMax provisoire, à choisir à l'écoute, vitesse 1,0. Le prénom n'est jamais dit.

**Lèvres** : Kling LipSync audio-to-video (`fal-ai/kling-video/lipsync/audio-to-video`). La piste envoyée ne contient **que la voix de Papa**, avec du silence là où l'enfant parle, pour que Papa ne bouge pas les lèvres sur la voix de l'enfant. La voix de l'enfant est mixée au montage.

### Partie 1 (jusqu'à la question, environ 16,7 s)

**Plan 1 · 0 → 8,1 s · Clip K1 (10 s, coupé à 8,1 s) · le jeu, puis l'écoute**
- Ce qui bouge : l'enfant, de dos, empile deux cubes, fait avancer son petit chameau sur le parquet (1,0 s de « toc » de cubes, puis silence). Dès que la récitation commence, son geste ralentit. Vers 5 s, il s'arrête net, le chameau dans la main, se redresse et lève la tête vers Papa. Il ne bouge plus. Papa prie debout, immobile, mains sur la poitrine. Le rideau bouge un peu. Au montage, une très lente avancée vers le dos de l'enfant à partir de l'arrêt.
- Image de départ : **K1**.
- Prompt Kling (10 s) : `Static camera. In the foreground a 7-year-old child, seen only from behind, sits on the floor and plays quietly: stacks two wooden blocks and slides a small wooden camel toy on the floor. After a few seconds the child slowly stops, keeps the camel in one hand, straightens the back and lifts the head toward the father, then stays still, listening. In the background the father stands still on his prayer rug facing the wall, right hand over left on his chest, only breathing gently. The curtain moves softly.` + [FIN] · negative : [NEG]
- Qui parle : personne. Son : à 1,0 s, **`001002.mp3` (6,6 s)** d'al-Hudhaify, entier, à voix basse (environ −14 dB sous la voix de Papa des plans suivants), sans coupe ni fondu dans un mot. Il finit à 7,6 s, puis 0,5 s de silence.
- Lèvres : non (Papa de dos ; la récitation n'est jamais mise sur ses lèvres).

**Plan 2 · 8,1 → 13,1 s · Clip K2-a (5 s) · « Qu'est-ce que tu disais ? »**
- Ce qui bouge : l'enfant, de dos, se penche vers Papa en parlant ; Papa sourit, hoche la tête et répond en parlant doucement, une main ouverte.
- Image de départ : **K2**.
- Prompt Kling (5 s) : `Medium shot at a child's eye level. The father sits cross-legged on the near end of his prayer rug, three-quarter view toward the camera, and talks gently to the child with a warm smile, nodding, one open hand. In the left foreground the child, seen only from behind, leans a little toward him as if asking a question, then listens.` + [FIN] · negative : [NEG]
- Répliques : **Enfant** (de dos) : « Papa, qu'est-ce que tu disais ? » · **Papa** : « Je disais الفاتحة, celle qui ouvre. »
- Lèvres : **oui**, sur la réplique de Papa (≈ 2,5 s).

**Plan 3 · 13,1 → 16,7 s · Mushaf (nos outils) · ⏸ la question**
- Ce qui bouge : couverture « القرآن الكريم » (1,2 s, `couverture()`), puis la page aux sept versets (`page()`), qui s'éclairent l'un après l'autre sur « sept versets ». Avancée lente.
- Image de départ : aucune (dessinée par `fatiha_mushaf.py`, rien n'est payé).
- Répliques : **Papa**, voix hors champ : « C'est la première sourate du Coran. » puis « Elle a sept versets… » (fichier à part, la voix s'arrête net), **0,5 s** de silence, l'image se fige sur les sept lignes éclairées : **⏸ la question** (section 5).
- Lèvres : non (Papa hors champ).

### Partie 2 (après la question, environ 42,8 s)

**Plan 4 · 16,7 → 20,2 s · Clip K0 (5 s, 3,5 s gardées) · la réponse : à chaque prière**
- Ce qui bouge : Papa prie debout, de dos, mains sur la poitrine ; la tache de soleil de la fenêtre glisse sur le parquet et sur le tapis, comme si la journée passait, du matin au soir. C'est l'image que promettent les retours de la question (« Regarde le soleil passer sur le tapis… »), mais avec Papa : plus de tapis vide.
- Image de départ : **K0**.
- Prompt Kling (5 s) : `Static camera, time-lapse feeling. The father stands perfectly still on his prayer rug, seen from behind, facing the wall, right hand over left on his chest. The patch of sunlight from the window slowly slides across the floor and over the rug, as if the day passes from morning to evening; the light gets warmer. The father does not move at all.` + [FIN] · negative : [NEG], `flicker, father moving, father turning`
- Réplique : **Papa**, hors champ : « … et on la récite dans chaque prière. »
- Lèvres : non (de dos).

**Plan 5 · 20,2 → 26,2 s · Clip K2-b (10 s, secondes 0 à 6) · le secret**
- Ce qui bouge : Papa se penche un peu vers l'enfant, comme pour un secret, et parle. L'enfant **se redresse d'un coup** (surprise), puis demande. Papa sourit.
- Image de départ : **K2**.
- Prompt Kling (10 s) : `Medium shot at a child's eye level. The father, three-quarter view, leans slightly toward the child as if telling a secret and talks softly, with a warm smile. In the foreground the child, seen only from behind, suddenly sits up straight, surprised and delighted, then tilts the head a little. Near the end, the father talks again and opens his right arm in a wide, slow gesture toward the bright window on the right, as if showing the whole world outside; the child keeps looking at the father.` + [FIN] · negative : [NEG]
- Répliques : **Papa** : « Et voici un secret : quand tu la récites dans la prière, الله te répond ! » · **Enfant** (de dos) : « Il me répond ? »
- Lèvres : **oui**, sur la réplique de Papa (≈ 4,5 s).

**Plan 6 · 26,2 → 34,0 s · Mushaf (nos outils), cadré sur le verset 2**
- Ce qui bouge : la ligne du verset 2 en grand (`page(surligne=2)`), un trait doré la souligne et suit la récitation de droite à gauche. Dérive très lente.
- Réplique : **Papa**, hors champ : « Tu dis : » puis **`001002.mp3` (6,6 s)**, entier, seul, sans aucun son par-dessus. L'enfant reconnaît ce qu'il a entendu au plan 1.
- Lèvres : non.

**Plan 7 · 34,0 → 38,0 s · Clip K2-b (secondes 6 à 10) · le sens**
- Ce qui bouge : la fin du même clip : Papa ouvre le bras vers la fenêtre (le jardin, le ciel), l'enfant le regarde. En sous-titre, mot pour mot, copié de `traduction_fr/1.json` : **« Louange à Allah, Seigneur de l’Univers. »** puis, plus petit, **(Coran, 1:2)**, affiché **après** la récitation (règle gardée).
- Réplique : **Papa** : « Cela veut dire : Louange à الله, Seigneur de l’Univers. »
- Lèvres : **oui** (≈ 3,5 s). La piste de lèvres de K2-b est d'un seul tenant : réplique du plan 5, silence (voix de l'enfant), réplique du plan 7.

**Plan 8 ★ · 38,0 → 43,0 s · Clip K3 (5 s) · Allah répond**
- Ce qui bouge : presque rien, exprès. Papa pose la main sur l'épaule de l'enfant ; l'enfant reste immobile, la tête un peu levée vers lui. Après 2 s de silence, Papa parle doucement.
- Image de départ : **K3**.
- Prompt Kling (5 s) : `Medium shot at a child's eye level, very calm. The father keeps his right hand gently on the child's shoulder, looks at the child with tenderness, stays silent for two seconds, then speaks a short sentence softly. The child, seen only from behind, stays completely still, listening. Only the curtain moves slightly.` + [FIN] · negative : [NEG]
- **2 s de silence** (la pièce seule), puis **Papa** : « Et الله répond : Mon serviteur M'a loué. »
- Lèvres : **oui** (≈ 2,8 s ; la piste commence par 2 s de silence).

**Plan 9 · 43,0 → 50,5 s · Clip K2-c (10 s, 7,5 s gardées) · le droit chemin**
- Ce qui bouge : Papa parle en montrant devant lui, du plat de la main, une ligne droite ; l'enfant pose sa question en levant une main ; Papa hoche la tête et sourit. En sous-titre, mot pour mot : **« Guide-nous dans le droit chemin, »** puis **(Coran, 1:6)** (la virgule est celle de Hamidullah).
- Image de départ : **K2**.
- Prompt Kling (10 s) : `Medium shot at a child's eye level. The father, three-quarter view, talks calmly and traces a straight line forward in the air with his flat hand. The child, seen only from behind, raises one hand a little as if asking a question. The father nods, smiles and answers softly.` + [FIN] · negative : [NEG]
- Répliques : **Papa** : « À la fin, tu demandes : Guide-nous dans le droit chemin… » · **Enfant** (de dos) : « Et الله répond encore ? » · **Papa** : « Oui : il aura ce qu'il a demandé. »
- Lèvres : **oui**, sur les deux répliques de Papa (≈ 5,7 s).

**Plan 10 · 50,5 → 54,5 s · Clip K4 (5 s, 4 s gardées) · on y va**
- Ce qui bouge : l'enfant, de dos, tire la main de Papa ; tous les deux font trois pas vers les tapis. Les pas pieds nus sur le parquet.
- Image de départ : **K4**.
- Prompt Kling (5 s) : `Both seen from behind, back to the camera: the child holds the father's hand and gently pulls him; together they take three slow steps toward the two prayer rugs by the cream wall, the big orange rug and the small green rug to its right. Nobody prays yet. Steady camera following slightly behind them.` + [FIN] · negative : [NEG], `running, falling, legs sliding`
- Répliques : **Enfant** (de dos) : « Moi aussi, je veux parler à الله ! » · **Papa**, de dos : « Viens, on prie ensemble. »
- Lèvres : non (tous deux de dos).

**Plan 11 · 54,5 → 59,5 s · Clip K5 (5 s) · prier ensemble**
- Ce qui bouge : debout, de dos, Papa sur son grand tapis, l'enfant sur le petit tapis vert, à sa droite. L'enfant regarde un instant les mains de Papa et pose les siennes sur sa poitrine comme lui. Puis tout est calme. La caméra recule très lentement.
- Image de départ : **K5**.
- Prompt Kling (5 s) : `Static camera slowly pulling back. Seen from behind, the father stands on the big prayer rug facing the cream wall, right hand over left on his chest; just to his right, on the small green rug, the child, seen only from behind, glances at the father's hands and places the hands on the chest the same way, then both stand still in prayer. Soft warm light, the curtain moves gently.` + [FIN] · negative : [NEG]
- Réplique : **Enfant** (de dos) : « Avec الفاتحة, je parle à الله. » La phrase à retenir s'écrit en grand, avec nos polices, sur un bandeau violet `#5B3A9E` : **Avec al-Fatiha, je parle à Allah.** Puis 1,5 s de silence (la pièce seule).
- Lèvres : non.

**Total ≈ 59,5 s.** 11 plans, 9 clips de vraie animation (dont 2 réutilisés deux fois), 2 plans de mushaf dessinés par nos outils. Durées tirées des voix MiniMax de la v2 (≈ 2,8 mots/s) : à remesurer. **Si on dépasse 60 s**, on coupe dans cet ordre : silence final 1,5 → 1 s ; la réplique « Il me répond ? » (plan 5, ≈ 1,2 s) ; le « toc » des cubes avant la récitation (1,0 → 0,5 s). Le silence de 2 s du plan 8 reste.

### Qui parle : le compte

| Voix | Répliques | Durée parlée |
| --- | --- | --- |
| Papa, à l'écran, **lèvres synchronisées** | plans 2, 5, 7, 8, 9 (6 répliques) | **≈ 19 s** |
| Papa, hors champ ou de dos | plans 3, 4, 6, 10 (5 répliques) | ≈ 7 s |
| Enfant, de dos | plans 2, 5, 9, 10, 11 (5 répliques) | ≈ 8 s |
| al-Hudhaify (1:2), deux fois | plans 1 et 6 | 13,2 s |
| Narrateur | aucune | 0 s |

---

## 5. La pause (inchangée sur le fond)

- **Place** : fin du plan 3, au milieu de la phrase « Elle a sept versets… / … et on la récite dans chaque prière. », vers **16,7 s** (`t` = durée mesurée de `partie1.mp4`, aujourd'hui 16,64 s).
- **Question** : banque `coran-al-fatiha#b06`, telle quelle : « Al-Fatiha, on la récite quand ? » → « Dans chaque prière » (bonne) / « Seulement le vendredi ».
- **Réponse dans le film** : dès la reprise, plan 4 : Papa dit « … et on la récite dans chaque prière » et l'image montre **le soleil qui passe sur le tapis où Papa prie**. Les deux retours de la banque (« Regarde : du matin au soir, à chaque prière. » / « Regarde le soleil passer sur le tapis… ») restent donc vrais **sans changer un mot**.
- **Image de la pause** : la page aux sept versets éclairés (dernière image du plan 3), comme aujourd'hui.
- **Proposition (designer fonctionnel)** : enregistrer les 5 voix de la pause (`p-q`, `p-c1`, `p-c2`, `p-r1`, `p-r2`) **avec la voix de Papa**, pour que le narrateur disparaisse tout à fait : c'est Papa qui demande à l'enfant. Même texte, rien d'autre ne change.
- La question de l'étape 2 (« Réciter al-Fatiha dans la prière, c'est comme… » → « Une conversation avec Allah ») n'est ni reprise ni révélée : le film ne dit plus « c'est une conversation avec Allah » (phrase de l'ancien plan 13, retirée faute de temps), et la question du milieu porte sur « quand ».

---

## 6. Contrôle Sources (phrases nouvelles et choix nouveaux)

**Verdict : conforme**, avec des points pour le comité (fin de section). Les phrases de fond reprises mot pour mot de la v2 gardent leurs références (`coran-al-fatiha.md`, section 5). 17 phrases dans le film : 9 fond sourcé, 8 cadre, 0 sans source.

| Plan | Qui | Phrase | Case | Source ou justification |
| --- | --- | --- | --- | --- |
| 1 | — | [récitation de 1:2, à voix basse] | F | Coran 1:2, al-Hudhaify (Complexe du Roi Fahd), fichier entier, non modifié. Mise en scène « comme Papa qui prie » : **cadre sonore**, voir point 1 ci-dessous. |
| 2 | Enfant | Papa, qu'est-ce que tu disais ? | C | Situation de la leçon (texte de `situation`). |
| 2 | Papa | Je disais al-Fatiha, celle qui ouvre. | F | Nom *Fatihat al-Kitab* : al-Bukhari 756 ; sens du mot, fait 01 du lot. Partiel mais vrai : dans la prière, on récite al-Fatiha (et d'autres versets, non dits). |
| 3 | Papa | C'est la première sourate du Coran. | F | Ordre du mushaf (`1.json`) ; fait 02. |
| 3 | Papa | Elle a sept versets… | F | Mushaf ; al-Bukhari 4474. |
| 4 | Papa | … et on la récite dans chaque prière. | F | Al-Bukhari 756 ; Muslim 394a. |
| 5 | Papa | Et voici un secret : quand tu la récites dans la prière, Allah te répond ! | F | Muslim 395a. Même phrase que la leçon ; « secret » est une image (cadre). |
| 5 | Enfant | Il me répond ? | C | Question de l'enfant ; n'affirme rien. |
| 6 | Papa | Tu dis : [récitation de 1:2] | F | Coran 1:2, al-Hudhaify, entier, seul. |
| 7 | Papa | Cela veut dire : Louange à Allah, Seigneur de l’Univers. | F | Coran 1:2, Hamidullah mot pour mot (`traduction_fr/1.json`). Le geste vers la fenêtre illustre العالمين (la création, as-Sa'di) sans rien ajouter. |
| 8 | Papa | Et Allah répond : Mon serviteur M'a loué. | F | Muslim 395a (« حَمِدَنِي عَبْدِي »). Rapporté par Papa, sans guillemets. |
| 9 | Papa | À la fin, tu demandes : Guide-nous dans le droit chemin… | F | Coran 1:6, Hamidullah mot pour mot, avec sa virgule. |
| 9 | Enfant | Et Allah répond encore ? | C | Question de l'enfant ; « encore » renvoie au plan 8, rien de plus. |
| 9 | Papa | Oui : il aura ce qu'il a demandé. | F | Muslim 395a (« وَلِعَبْدِي مَا سَأَلَ »). « Oui » ne fait que répondre à l'enfant ; « هَذَا لِعَبْدِي » est omis (omission permise). |
| 10 | Enfant | Moi aussi, je veux parler à Allah ! | C | Souhait de l'enfant ; prépare la phrase à retenir, sans affirmer de fait. |
| 10 | Papa | Viens, on prie ensemble. | C | Situation. |
| 11 | Enfant | Avec al-Fatiha, je parle à Allah. | C | Phrase à retenir de la leçon, dite par l'enfant à la première personne. |

**Qui dit les réponses d'Allah ? Avis de Sources : Papa, qui rapporte.** « Et Allah répond : … » est du **discours rapporté**, comme un père ou un maître qui transmet un hadith : c'est la forme même de la leçon (« Allah répond : Mon serviteur M'a loué »). Conditions :
- **la même voix calme que Papa**, sans écho, sans voix grave ajoutée, sans pause théâtrale entre « Allah répond » et la parole ; jamais une autre voix (ni l'enfant, ni une « voix d'en haut ») ;
- **aucun texte à l'écran** pour ces paroles, aucune lumière, aucun regard de Papa vers le ciel (il regarde l'enfant) ;
- le texte rapporté reste celui du hadith, sans ajout.

Variante plus explicite, si le temps le permet (+ 2,5 s environ) : au plan 5, « Le Prophète ﷺ nous a appris un secret. » avant « Quand tu la récites… ». Elle dit d'où vient le secret (hadith qudsi rapporté par le Prophète ﷺ) ; la voix dit la formule en entier. Sources la juge **meilleure sur le fond**, mais pas obligatoire : la leçon ne la dit pas, et la source est dans la leçon. Elle ferait passer le film à ≈ 62 s, donc il faudrait retirer « Il me répond ? » et 0,5 s de silence final. **À trancher par le propriétaire.**

**Points pour le comité** (nouveaux) :
1. **La récitation d'al-Hudhaify « comme Papa qui prie ».** L'enfant peut croire que c'est la voix de Papa. C'est acceptable comme décor sonore, à condition que : on ne la mette jamais sur des lèvres (Papa est de dos) ; le fichier soit entier, sans coupe dans un mot ; aucun son ne passe par-dessus ; le récitant soit nommé dans « Pour les parents ». La mise en scène (l'enfant arrête de jouer pour écouter) est en accord avec Coran 7:204 (écouter attentivement quand le Coran est récité, as-Sa'di) ; ce verset n'est **pas** dit dans le film.
2. **Les mains sur la poitrine** : c'est la position voulue par le propriétaire. Les écoles diffèrent sur la place des mains (sous la poitrine, sur la poitrine, sous le nombril, bras le long du corps chez beaucoup de malikites). On montre un père ordinaire qui prie ainsi, sans dire que c'est la seule façon. Le hadith de Wa'il ibn Hujr (main droite sur la gauche, sur la poitrine) est dans Sahih Ibn Khuzayma : **numéro et jugement à vérifier par le comité**.
3. **La place de l'enfant dans la prière finale** : à droite (section 2) ; le cas d'une fille (derrière) reste ouvert.
4. **Papa montré de face, de trois quarts, qui parle** : personne ordinaire (décision 5), mais c'est nouveau par rapport à la v2 (Papa de dos ou de profil lointain).
5. Points déjà ouverts : traductions de sens de 395a, 756 et 4474 ; la virgule du verset 6 ; le sens de *Du'a*.

**Relecture contradictoire** : on a cherché et écarté une voix de synthèse qui réciterait (aucune), une récitation coupée ou couverte (aucune), une inclinaison ou une prosternation (interdites dans chaque prompt), un enfant qui passe devant Papa en prière (il reste derrière ; au plan 10, personne ne prie encore), une lumière ou un regard vers le ciel au moment des paroles d'Allah (aucun), une écriture générée sur le Coran (le mushaf n'apparaît que dessiné par nos outils), un ajout au hadith (aucun : « Oui » et « encore » sont du cadre).

---

## 7. Avis des designers

### Designer enfant : « des détails qui comptent pour un enfant de 6 ans »

Retenu dans le storyboard :
- **Le petit chameau en bois** : un jouet que l'enfant reconnaît, qu'il garde dans la main quand il s'arrête pour écouter. C'est le geste qui raconte tout, sans mot.
- **Son propre petit tapis vert**, roulé près de la commode au début (K0), déroulé au plan 2, où il monte à la fin : « ma place, à côté de Papa ».
- **Il copie les mains de Papa** au plan 11 : un enfant de 6 ans apprend en imitant ; c'est le geste que l'enfant refera devant l'écran.
- **La main de Papa sur l'épaule** au plan 8, et **la main tenue** au plan 10 : la tendresse se voit.
- **Les petits chaussons laissés derrière le tapis** (K5) : un détail vrai de la maison.
- **Le corps qui parle** à la place du visage : se pencher (question), se redresser d'un coup (surprise), lever la main (encore une question), se lever d'un bond (envie).
- **Le son** : le « toc » des cubes au tout début, puis le silence du jeu quand la récitation commence : on entend l'enfant s'arrêter.

Proposé, non retenu (à voir avec le propriétaire) : l'enfant laisse le chameau sur l'étagère avant d'aller prier (joli, mais un plan de plus) ; un petit rire de Papa au plan 5 (risque de lèvres qui bougent hors réplique).

### Designer fonctionnel

- Les voix de la pause dites par **Papa** (section 5) : le narrateur disparaît vraiment.
- La pause reste au même endroit (≈ 16,7 s) et sur la même image : rien ne change dans `pause_question` sauf `t` remesuré et `video`.
- Aucun texte à l'écran pour les répliques : seulement les deux sous-titres de versets et la phrase à retenir. Un enfant de 6 ans ne lit pas des bulles.
- Niveau sonore : voix de Papa et de l'enfant au même niveau ; récitation du plan 1 nettement plus basse ; récitation du plan 6 au niveau des voix.
- Vidéo 1280 × 720, 30 i/s, 4 Mo au plus, comme la Hijra. Pas de lecture automatique de la suite.

---

## 8. Avis du Pédagogue

**Objectif** : comprendre qu'en récitant al-Fatiha dans la prière, on parle à Allah, et qu'Allah répond.

**Note : 19 / 20, prête pour le comité** (sous réserve du montage réel ≤ 60 s).

| # | Critère | Note | Pourquoi |
| --- | --- | --- | --- |
| 1 | Objectif unique | 2 | Tout mène à « je parle à Allah » ; la fin le fait vivre (ils prient ensemble). |
| 2 | Actif | 1 | La question du milieu est réelle, mais elle porte sur « quand », un fait d'appui, et tombe à 28 % du film. Même limite qu'en v2 (règle : ne pas doubler l'étape 2). |
| 3 | Sans distraction | 2 | Chaque mouvement sert l'écoute : l'enfant qui s'arrête, le soleil qui dit « chaque prière », la fenêtre qui dit « l'Univers ». Pas de musique, pas d'effet. |
| 4 | Porteur de sens | 2 | Beaucoup plus fort qu'en v2 : jouer pendant que Papa prie, s'arrêter, demander, puis prier avec lui, c'est la vie réelle d'un enfant de 6 ans. |
| 5 | Geste concret | 2 | Le film montre la mission (prier, réciter avec Papa) ; mission inchangée. |
| 6 | Social | 2 | Le film est un modèle de dialogue parent-enfant ; conseil aux parents inchangé. |
| 7 | Adapté à l'âge | 2 | Phrase la plus longue : 14 mots (« Et voici un secret… ») ; questions de l'enfant de 3 à 7 mots. |
| 8 | Douceur | 2 | Retours de la pause inchangés, et l'image qu'ils promettent est bien là. |
| 9 | Pas à pas | 2 | Première leçon de Coran ; le verset entendu au début est expliqué ensuite. |
| 10 | Cohérence islamique | 2 | Récitation humaine seulement, hadiths de Bukhari et Muslim, rien ne représente Allah, prière montrée debout seulement. |

Aucun critère éliminatoire : aucune phrase sans source, aucun visage de personne pieuse, rien qui fait peur, aucune phrase de plus de 15 mots, question non évidente sans avoir écouté, aucun accord pour l'enfant (« Moi aussi, je veux… », « Il me répond ? »), un seul parent.

**Ce que le Pédagogue aime le plus** : l'enfant spectateur **devient acteur** de la scène qu'il regarde ; et la phrase à retenir est dite par l'enfant du film, à la première personne : l'enfant réel la répète naturellement.

**Remarques, sans correction** :
- La phrase « Al-Fatiha, c'est une conversation avec Allah » a disparu du film : c'est bien, elle frôlait la réponse de l'étape 2.
- La voix d'enfant de synthèse doit sonner comme un enfant de 6-7 ans, ni bébé ni dessin animé criard : à valider à l'écoute avant le montage.
- « Mon serviteur » et « il aura ce qu'il a demandé » restent au masculin (mots du hadith), comme en v2.

---

## 9. Risques d'animation et parades

| Risque | Parade |
| --- | --- |
| Kling fait s'incliner ou se prosterner Papa (plans 1, 4) | Interdits dans le prompt et le `negative_prompt` ; Papa « perfectly still » ; clips courts ; contrôle image par image ; on garde seulement la partie juste du clip ou on refait (marge). |
| L'enfant tourne la tête et montre sa joue | Enfant toujours au premier plan, de dos ; « child stays facing away » ; on coupe avant la rotation ; plan 7 : l'enfant ne tourne pas la tête vers la fenêtre, seul Papa montre. |
| Un jouet roule devant Papa (plan 1) | Cubes et chameau seulement, pas de balle ni de voiture ; enfant à deux mètres derrière ; interdit dans [NEG]. |
| La synchronisation des lèvres échoue sur un visage 3D stylisé, de trois quarts, barbu | **Test d'abord sur le plan 2** (le moins cher : 0,07 $). Si raté : sync-lipsync v2 (≈ 0,05 $/s) ou LatentSync (0,20 $ la demande) sur le même clip. Si tout échoue : la réplique passe hors champ sur un plan où Papa est de dos (on perd les lèvres, pas le film). |
| Kling fait parler Papa n'importe comment avant la synchronisation | Le prompt dit « talks gently » : la bouche bouge déjà, la synchronisation la recale ; la piste ne contient que la voix de Papa. |
| Kontext ne rapproche pas la caméra pour K2 (visage trop petit pour les lèvres) | Recadrage et agrandissement de K2 par nos outils avant Kling (gratuit) ; Kling sort du 1920 × 1080, assez pour un visage recadré. |
| Le « temps qui passe » fait clignoter Papa (plan 4) | « The father does not move at all », `flicker` dans [NEG] ; à défaut, Hailuo 02 (bon sur la lumière qui glisse en v2) ; à défaut, nos retours de pause sont modifiés (point à trancher). |
| Pieds qui glissent pendant la marche (plan 10) | Trois pas seulement, tapis proches, caméra derrière ; on garde 4 s sur 5. |
| Le tapis se remet de travers, Papa change de pull d'un plan à l'autre | Toutes les images viennent de K0 (même tapis, même Papa) ; contrôle à la réception ; une retouche de secours par image. |
| Le film dépasse 60 s | Ordre de coupe de la section 4 ; jamais dans la récitation ni dans le silence du plan 8. |

---

## 10. Coût détaillé (rien n'est commandé)

Prix : Kontext d'après `registre.csv` ; Kling 2.5 Turbo Pro d'après `catalogue.md` ; **lèvres d'après les pages fal.ai relevées le 29 décembre** (Kling LipSync audio-to-video : 0,014 $ par seconde de vidéo, **arrondi aux 5 s supérieures**, vidéo de 2 à 10 s en 720p ou 1080p ; sync-lipsync v2 : 3 $/min ; LatentSync : 0,20 $ jusqu'à 40 s). **À revérifier par la grille de prix (`prix()` de `fal.py`) juste avant de payer.**

| Poste | Détail | Coût |
| --- | --- | --- |
| Retouches FLUX Kontext | K0 à K5 : 6, plus 4 de secours = 10 × 0,04 $ | 0,40 $ |
| Clips Kling 2.5 Turbo Pro | 10 s : K1, K2-b, K2-c (3 × 0,70 $) ; 5 s : K2-a, K0, K3, K4, K5 (5 × 0,35 $) | 3,85 $ |
| Lèvres, Kling LipSync | K2-a 5 s (0,07) ; K2-b 10 s (0,14) ; K3 5 s (0,07) ; K2-c 10 s (0,14) | 0,42 $ |
| Voix MiniMax speech-02-hd | Papa ≈ 380 car., enfant ≈ 110 car., pause par Papa ≈ 170 car. ≈ 660 car. × 0,10 $/1000 | 0,07 $ |
| Mushaf, récitation, sous-titres, montage | nos outils | 0 $ |
| **Total prévu** | | **≈ 4,74 $** |
| Si un clip de 5 s est à refaire | on prend d'abord sur les 4 retouches de secours non utilisées | ≈ 5,09 $ au pire |

**Ordre de commande conseillé** (pour ne jamais payer un clip sur une image refusée) :
1. K0 seule (0,04 $), contrôle ;
2. K1 à K5 (0,20 $), contrôle Sources ;
3. **test de lèvres** : clip K2-a (0,35 $) + voix de Papa du plan 2 + Kling LipSync (0,07 $) ; si les lèvres sont bonnes, on continue ;
4. les 7 autres clips (3,50 $), contrôle image par image ;
5. les 3 autres synchronisations (0,35 $) et le reste des voix.

Chaque dépense va dans `tools/fal/registre.csv`.

---

## 11. Illustrations et clips à créer

| Nom | Description (accessibilité) |
| --- | --- |
| `K0` | Le salon : Papa prie debout, de dos, mains sur la poitrine, au bout de son tapis orienté vers le mur. |
| `K1` | Derrière Papa qui prie, l'enfant, de dos, joue par terre avec des cubes et un petit chameau en bois. |
| `K2` | Après la prière, Papa assis au bout de son tapis parle à l'enfant, de dos, au premier plan. |
| `K3` | Papa pose la main sur l'épaule de l'enfant, qui écoute sans bouger. |
| `K4` | Papa et l'enfant, de dos, main dans la main, vont vers les deux tapis. |
| `K5` | Papa et l'enfant prient debout, de dos, l'enfant sur son petit tapis vert à la droite de Papa. |
| mushaf | Couverture « القرآن الكريم » et page aux sept versets (nos outils, `fatiha_mushaf.py`). |

## 12. À trancher par le propriétaire

1. **La place de l'enfant à la fin** : à la droite de Papa (recommandé : le plus juste pour un garçon, le plus sûr à animer), ou derrière lui (place d'une fille, mais profil d'enfant presque inévitable).
2. **Les réponses d'Allah** : Papa qui rapporte « Allah répond : … » (recommandé) ; ajouter ou non « Le Prophète ﷺ nous a appris un secret » (meilleur sur le fond, + 2,5 s, oblige à couper « Il me répond ? »).
3. **La récitation d'al-Hudhaify mise « dans la bouche » de Papa au plan 1** (de dos, à voix basse) : d'accord, avec le récitant nommé dans « Pour les parents » ?
4. **Le verset 2 entendu deux fois** (plan 1 à voix basse, plan 6 en entier) : c'est le fil du film, mais 13,2 s sur 60.
5. **Les voix de la pause dites par Papa** au lieu du narrateur.
6. **La voix d'enfant provisoire** : à choisir à l'écoute ; plus tard, une vraie voix d'enfant ?
7. **Le budget** : ≈ 4,74 $ (≈ 5,09 $ au pire), à prendre sur ce qui reste sur fal.ai, avec le test de lèvres avant tout le reste.
8. **Le petit chameau en bois** comme jouet de l'enfant (ou des cubes seulement).

## Points à vérifier

- [ ] K0 : tapis orienté vers le mur, pieds de Papa au bout arrière, mains sur la poitrine, pas d'enfant.
- [ ] Chaque image et chaque clip : aucune joue ni profil d'enfant, personne devant Papa en prière, aucune inclinaison ni prosternation, aucune écriture, même Papa (barbe courte, pull beige).
- [ ] Lèvres : test sur le plan 2 avant toute autre commande ; la piste de lèvres ne contient que la voix de Papa.
- [ ] `001002.mp3` joué entier, à vitesse 1,0, sans aucun son par-dessus, aux plans 1 et 6.
- [ ] Sous-titres des versets copiés de `traduction_fr/1.json` par le script, affichés après la récitation.
- [ ] Montage réel ≤ 60 s ; `t` de la pause remesuré.
- [ ] Prix de Kling LipSync et de Kontext revérifiés par la grille avant de payer.

## Version retenue : narrateur seul (30 décembre 2026)

Le propriétaire a choisi le narrateur seul (voix n° 10) : ni Papa ni l'enfant ne parlent. Les clips vivants restent.
Texte retravaillé pour lier les scènes (`essais/fal/fatiha-v4/voix-narrateur-2`), voix à ×1,07, montage par
`tools/videos/coran_al_fatiha_narrateur.py`. Papa est figé pendant la prière (au début : zone figée sur la première
image ; à la fin : dernière image tenue), car on ne bouge pas pendant la prière. Durée 65 s, acceptée par le propriétaire.
Question du milieu : `coran-al-fatiha#b06`, à 26,23 s, voix du narrateur.
