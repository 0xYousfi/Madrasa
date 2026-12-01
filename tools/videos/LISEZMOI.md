# Les vidéos des leçons

Chaque vidéo est **dessinée par du code**, en style BD animée vectorielle, d'après le storyboard de l'agent Réalisateur (`docs/storyboards/<id>.md`). Rien n'est généré au hasard : chaque plan, chaque décor et chaque texte est écrit dans le fichier de la leçon.

- `kit.py` : le petit moteur de dessin (décors, texte, enfants d'aujourd'hui, rendu avec ffmpeg).
- `orphelin.py` : la vidéo de « L'orphelin de La Mecque ».

**Règle absolue :** aucun visage, aucune silhouette, aucune main d'un prophète, d'un compagnon ou d'une personne pieuse. On montre les lieux et les objets. Seuls les enfants d'aujourd'hui (Adam, Sami, Nour…) sont dessinés.

**Fichiers publiés :** `web/videos/<id>.mp4` (vidéo) et `web/videos/<id>.jpg` (image de couverture). Ils sont publiés avec le site, et l'appli ne télécharge la vidéo que lorsque l'enfant touche ▶. Une leçon les utilise avec `"video": "<id>"`.

**Refaire une vidéo :** il faut Python 3 avec `skia-python` et `numpy`, ffmpeg, et les polices Baloo Bhaijaan 2, Nunito et Amiri en `.ttf` (chemin à régler en haut de `kit.py`). Puis `python3 orphelin.py frames` (images clés à vérifier) et `python3 orphelin.py render` (un fichier par plan, à assembler avec ffmpeg).

**La voix :** le texte à dire est dans `tools/voix/<id>.json` (« ecrit » = texte affiché, « dit » = même texte écrit pour être bien prononcé). GitHub Actions fabrique une voix **provisoire** avec Piper (voix française libre `fr_FR-siwis-medium`) dans `tools/voix/sortie/<id>/`. L'animation se cale sur la durée de chaque réplique. Pour une voix humaine : enregistrer chaque réplique sous le même nom (`01.wav`, `02.wav`…), les mettre à la place, et refaire le rendu.

**Le son :** la voix, et un léger vent sur les scènes de La Mecque. Pas d'instruments de musique.
