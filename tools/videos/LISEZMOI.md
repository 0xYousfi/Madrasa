# Les vidéos des leçons

Chaque vidéo est **dessinée par du code**, en style BD animée vectorielle, d'après le storyboard de l'agent Réalisateur (`docs/storyboards/<id>.md`). Rien n'est généré au hasard : chaque plan, chaque décor et chaque texte est écrit dans le fichier de la leçon.

- `kit.py` : le petit moteur de dessin (décors, texte, enfants d'aujourd'hui, rendu avec ffmpeg).
- `film.py` : l'outil commun aux nouvelles vidéos (plans, sous-titres, voix, assemblage, son).
- `decors.py` : les décors partagés (cuisine, salon, La Mecque, carte-question, refrain…).
- `orphelin.py` : « L'orphelin de La Mecque ». `python3 orphelin.py render` écrit `/tmp/vid/sira-01-orphelin.mp4` (voix et mixage par `film.py`).
- `v_croire_allah_createur.py`, `v_pratique_bismillah.py`, `v_bon_caractere_salam.py`, `v_coran_al_fatiha.py`, `v_sira_naissance.py` : les 5 vidéos suivantes du niveau La graine.
- `v_croire_allah_unique.py`, `v_coran_al_ikhlas.py`, `v_bon_caractere_merci.py`, `v_pratique_proprete.py` : la série suivante.
- `v_lettres.py` : les leçons de lettres (ا ب ت ث), en petit cours : voir la lettre, la tracer, la répéter (« À toi ! », avec un silence pour l'enfant), la retrouver dans des mots. `python3 v_lettres.py <id de la leçon> render`.
- `v_pousse_1.py` : niveau 2, série 1 : Allah voit et entend tout, An-Nas, Les anges, Chez Halima. `python3 v_pousse_1.py <id de la leçon> frames|render`. Les lettres ج ح خ sont dans `v_lettres.py` (le point est pris dans la police : la lettre moins le crochet ح).
- `v_pousse_2.py` : niveau 2, séries 2 et 3 (Aider à la maison, Les invocations du coucher et du réveil, Nouh et l'arche, Al-Falaq, Respecter ses parents, Le jeune berger, Les 5 piliers, Ibrahim et son père, L'eau qui donne la vie). Les lettres د ذ sont dans `v_lettres.py`.
- `v_jeune_arbre_3.py` : niveau 3, séries 3 et 4 et la Pierre noire (Al-'Asr, Les 5 prières, Ne pas se moquer, Le rêve de Youssouf, La grotte de Hira, L'invocation de la maison, Al-Kafirun, La fourmi et l'abeille). Les lettres ص ض ط ظ et les voyelles sont dans `v_lettres_2.py`.
- `v_jeune_arbre_2.py` : niveau 3, série 2 (Les gestes de la prière, Les prophètes et les messagers, Ibrahim et Ismaïl bâtissent la Kaaba, Être juste). Les lettres ر ز س ش sont dans `v_lettres_2.py`.
- `v_jeune_arbre_1.py` : niveau 3, série 1 (Les livres révélés, L'adhan, Al-Kawthar, Garder ce qu'on nous confie, Le mariage avec Khadija). `python3 v_jeune_arbre_1.py <id de la leçon> frames|render`.
- `v_graine_fin.py` : Adam, l'invocation du repas, Partager, Le soleil et la lune. `python3 v_graine_fin.py <id de la leçon> render`.
- `v_famille.py` : le pilote « la famille de l'enfant » (docs/histoire/famille.md). Il refait `croire-allah-createur`, `coran-adam` et `pratique-invocation-repas` sans personnage dessiné, en reprenant les autres plans. `python3 v_famille.py <id> frames|render`.
- `v_famille_auto.py` : refait une vidéo existante « en famille » : mêmes plans, plus aucun personnage dessiné, nouvelles questions. `python3 v_famille_auto.py <script> <id> frames|render` (par exemple `v_lettres arabe-lettre-ta`).
- `v_arabe_compter.py` : les 4 leçons d'arabe ajoutées le 9 décembre 2026 (Je compte de 1 à 5, de 6 à 10, Les lettres se donnent la main, Les voyelles longues), sans aucun personnage : dattes, oranges, la théière de Mamie, les clés de Papa, le fauteuil de Papi. Les sous-titres arabes y sont façonnés (HarfBuzz). `python3 v_arabe_compter.py <id de la leçon> frames|render`.
- `v_rattrapage.py` : les vidéos ajoutées le 9 décembre 2026 aux leçons qui n'en avaient pas (Dire la vérité, Pourquoi faire les ablutions ?, Al-Amin), sans aucun personnage. `python3 v_rattrapage.py <id de la leçon> frames|render`.
- `v_grand_arbre_1.py` : niveau 6, série 1 (Le bien ne se perd jamais, Sourate ad-Duha récitée verset par verset, Isra : le voyage de nuit, Houd rappelle les cadeaux d'Allah), sans aucun personnage, ni Bouraq, ni Dôme du Rocher (al-Aqsa : un bâtiment de pierre à toit plat) ; pour Houd, seulement les bienfaits et le salut des croyants. `python3 v_grand_arbre_1.py <id de la leçon> frames|render`.
- `v_grand_arbre_2.py` : niveau 6, série 1 (Tenir sa promesse, Rendre visite à un malade, La graine qui s'ouvre, ال : les lettres lunaires), sans aucun personnage. La hamza de l'alif (أَسَد, أُمّ) et إِ sont ajoutées dans `v_lettres.py` (`assad_hamza`) et `v_lettres_2.py` (`kasra_hamza`), rendues avec `v_famille_auto.py`. `python3 v_grand_arbre_2.py <id de la leçon> frames|render`.
- `v_grand_arbre_3.py` : niveau 6, série 2 (Mi'raj : le cadeau des prières, Ayat al-Kursi, Sourate ach-Charh, Salih et le partage de l'eau), sans aucun personnage, ni ange, ni Bouraq : sept portes de lumière avec un nom par porte et le refrain du salut ; pour Salih, la chamelle seulement de loin, paisible, et rien de la fin du peuple. `python3 v_grand_arbre_3.py <id de la leçon> frames|render`.
- `v_grand_arbre_4.py` : niveau 6, série 2 (Dis du bien ou tais-toi, ال : les lettres solaires, Le tanwin, Je lis al-Ikhlas sans aide), sans aucun personnage : l'oiseau s'envole d'un nichoir, un anneau doré (jamais un doigt) montre les mots du mushaf. Le texte du mushaf vient de `assets/quran/112.json`, `113.json`, `114.json` (Amiri Quran) ; les couleurs (ل qui se tait en pointillés, lettre solaire, tanwin, soukoun du mushaf) sont des calques posés au rendu. 4 s de silence entre les deux récitations de 112:3. `python3 v_grand_arbre_4.py <id de la leçon> frames|render`.

**Règle absolue :** aucun visage, aucune silhouette, aucune main d'un prophète, d'un compagnon ou d'une personne pieuse. On montre les lieux et les objets. Seuls les enfants d'aujourd'hui (Adam, Sami, Nour…) sont dessinés.

**Fichiers publiés :** `web/videos/<id>.mp4` (vidéo) et `web/videos/<id>.jpg` (image de couverture). Ils sont publiés avec le site, et l'appli ne télécharge la vidéo que lorsque l'enfant touche ▶. Une leçon les utilise avec `"video": "<id>"`.

**Refaire une vidéo :** il faut Python 3 avec `skia-python` et `numpy`, ffmpeg, et les polices Baloo Bhaijaan 2, Nunito et Amiri en `.ttf` (chemin à régler en haut de `kit.py`). Pour l'arabe : `uharfbuzz` et la police Amiri Quran. Puis `python3 <script>.py frames` (images clés à vérifier) et `python3 <script>.py render`. Les versets récités viennent de `assets/audio/quran/` (licence du Complexe du Roi Fahd).

**La voix :** le texte à dire est dans `tools/voix/<id>.json` (« ecrit » = texte affiché, « dit » = même texte écrit pour être bien prononcé). GitHub Actions fabrique une voix **provisoire** avec Piper (voix française libre `fr_FR-siwis-medium`) dans `tools/voix/sortie/<id>/`. L'animation se cale sur la durée de chaque réplique. Pour une voix humaine : enregistrer chaque réplique sous le même nom (`01.wav`, `02.wav`…), les mettre à la place, et refaire le rendu.

**Le son :** la voix, et un léger vent sur les scènes de La Mecque. Pas d'instruments de musique.
