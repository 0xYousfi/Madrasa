# Deux par deux (`arche`) — le moment de jeu de la leçon de Nouh

*Concepteur de jeux, Pédagogue et Designer enfant, 30 décembre 2026. Décisions du propriétaire : quelques récits
gardent leur place dans leur univers, mais leur leçon montre un **jeu qui aide à comprendre la vidéo** ; la qualité
doit être celle des vidéos (« si on doit payer, on paye ») ; la première version dessinée dans le code a été jugée
trop simple.*

**Où** : dans la leçon `coran-nouh-arche`, champ `"jeu": "arche"` : la vidéo, puis « À toi de jouer », puis la
question, puis la mission. Rien d'autre ne change dans l'appli (pas dans la salle de jeux).

**Sources** (revérifiées le 30 décembre) : Coran 11:40, Hamidullah mot pour mot, affiché à l'accueil du jeu :
« Charge [dans l’arche] un couple de chaque espèce… » ; as-Sa'di : de chaque espèce de créatures, un mâle et une
femelle (`fait-coran-nouh-arche-10`, vérifié par l'agent Sources). **Aucune source ne donne de liste d'animaux** :
le jeu n'en donne pas, ni de nombre, ni d'ordre de montée. Les récits non authentiques (animaux apparus dans
l'arche, etc.) sont écartés. Le second animal du couple est un peu plus petit (un mâle et une femelle).

**Ce que l'enfant fait** : il touche un animal du pré : l'animal marche jusqu'au pied de la rampe et attend ; il
touche son pareil : l'animal le rejoint, le couple saute de joie, puis monte la rampe et entre dans l'arche. Un
mauvais animal secoue la tête et reste à sa place (« Pas celui-là ! »). Compteur des couples en chiffres arabes.
Nombre de couples selon l'âge : 2 (3-5 ans), 3 (6-7 ans), 4 (8-10 ans), espèces tirées au hasard parmi 6.

**Les images** (rendu des vidéos) : chaque animal est généré par IA sur fond vert, animé par IA en 3 clips
(marche, attente, joie : Kling), puis détouré image par image chez nous, gratuitement (`tools/jeux/sprites_arche.py`,
rembg) et rangé en planches WebP embarquées (`assets/jeux/arche/`, ≈ 0,8 Mo par animal). Le décor : une grande arche
en bois sur une colline, sans personne, sans eau ni pluie (`decor-arche-23`). Coût : ≈ 1,10 $ par animal, ≈ 7 $ en
tout. Si les planches ne se chargent pas, le jeu se joue avec des animaux dessinés (secours).

**Règles** : Nouh n'est jamais montré ; ni pluie, ni eau qui monte ; pas de vies ni de chronomètre ; toucher
seulement (grandes cibles) ; écran large (projection) : tout le décor ; téléphone : un cadre carré sur l'arche.
**Dans la vraie vie** (écran de fin) : « range tes jouets deux par deux, avec Papa ou Maman ».

**Voix du narrateur** (voix n° 10, `medias/audio/jeux/arche/`) : la consigne, « Où est l'autre … ? » pour chaque
espèce, « Pas celui-là ! », « Bravo ! », la fin.

**Code** : `lib/widgets/jeu_arche/` ; tests : `test/jeu_arche_test.dart`.
