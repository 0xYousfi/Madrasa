# Deux par deux (`arche`) — le moment de jeu de la leçon de Nouh

*Concepteur de jeux, Pédagogue et Designer enfant, 30 décembre 2026. Décisions du propriétaire : quelques récits
gardent leur place dans leur univers, mais leur leçon montre un **jeu qui aide à comprendre la vidéo** ; la qualité
doit être celle des vidéos (« si on doit payer, on paye ») ; la première version dessinée dans le code a été jugée
trop simple.*

**Où** : DANS la vidéo de la leçon `coran-nouh-arche` (champ `"pause_jeu": {"t": 38.34, "jeu": "arche"}`), à la place
de la question du milieu. La vidéo ne s'arrête pas : un passage de 5,2 s (le décor du jeu sous la même pluie, `boucle` dans `pause_jeu`) tourne en boucle sous le jeu, plus doucement, et le jeu ne dessine que les animaux par-dessus ; sur
téléphone, le cadre passe en 0,6 s du 16:9 à un carré centré sur l'arche (la vidéo est recadrée, jamais déformée).
À la fin, le cadre revient et la vidéo repart après la boucle. Pas d'autre écran, pas de temps mort : les planches
sont chargées dès le début de la vidéo. Le jeu n'est pas dans la salle de jeux.

**Sources** (revérifiées le 30 décembre) : Coran 11:40, Hamidullah mot pour mot, affiché à l'accueil du jeu :
« Charge [dans l’arche] un couple de chaque espèce… » ; as-Sa'di : de chaque espèce de créatures, un mâle et une
femelle (`fait-coran-nouh-arche-10`, vérifié par l'agent Sources). **Aucune source ne donne de liste d'animaux** :
le jeu n'en donne pas, ni de nombre, ni d'ordre de montée. Les récits non authentiques (animaux apparus dans
l'arche, etc.) sont écartés. Le second animal du couple est un peu plus petit (un mâle et une femelle).

**Ce que l'enfant fait** : les animaux entrent dans le pré par les côtés. L'enfant touche un animal : il marche
jusqu'au pied de la rampe et attend, une bulle « ? » au-dessus de lui ; il touche son pareil : le couple saute de
joie (carillon, grains dorés), puis monte la rampe (sabots) et la porte s'illumine. Un mauvais animal secoue la tête
(petit « toc ») ; après deux erreurs, le pareil sautille et brille. Le décor répond aussi au toucher (herbe, porte).
Nombre de couples selon l'âge : 2 (3-5 ans), 3 (6-7 ans), 4 (8-10 ans), espèces tirées au hasard parmi 6.

**Le temps** est invisible et généreux (90 s pour les 3-5 ans, 60 s sinon). Une aide parlée vient après 8 s sans
toucher. Quand le temps est écoulé, le narrateur le dit doucement et les couples qui restent montent tout seuls ;
la vidéo continue. Aucun échec possible.

**À l'écran** (style de la pause-question) : le verset 11:40 en haut pendant 3,5 s ; une pastille avec une case par
couple, qui se remplit de la petite image de l'espèce ; un haut-parleur pour réentendre la consigne ; un bouton
discret ⏭ pour passer. La pluie fine de la vidéo continue, de petites flaques brillent ; l'eau ne monte pas.

**Les images** (rendu des vidéos) : chaque animal est généré par IA sur fond vert, animé par IA en 3 clips
(marche, attente, joie : Kling), puis détouré image par image chez nous, gratuitement (`tools/jeux/sprites_arche.py`,
rembg) et rangé en planches WebP embarquées (`assets/jeux/arche/`, ≈ 0,8 Mo par animal). Le décor : une grande arche
en bois sur une colline, sans personne, sans eau ni pluie (`decor-arche-23`). Coût : ≈ 1,10 $ par animal, ≈ 7 $ en
tout. Si les planches ne se chargent pas, le jeu se joue avec des animaux dessinés (secours).

**Règles** : Nouh n'est jamais montré ; pluie douce, pas d'eau qui monte ; pas de vies ni de chronomètre visible ; toucher
seulement (grandes cibles) ; écran large (projection) : tout le décor ; téléphone : un cadre carré sur l'arche.
**Dans la vraie vie** : la mission de la leçon (ramasser des papiers dehors avec Papa ou Maman).

**Voix du narrateur** (voix n° 10, `medias/audio/jeux/arche/`) : l'entrée, « Où est l'autre … ? » pour chaque
espèce, trois réponses douces à une erreur, trois bravos variés (jamais deux fois le même de suite), « encore un »,
deux aides, « tous montent », la fin et la reprise de l'histoire. Petits sons fabriqués chez nous
(`assets/jeux/arche/sons/`).

**Code** : `lib/widgets/jeu_arche/` ; tests : `test/jeu_arche_test.dart`.
