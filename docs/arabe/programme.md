# Le programme d'arabe (validé par le porteur du projet le 9 décembre 2026)

Tenu par l'agent Enseignant d'arabe (`agents/enseignant-arabe.md`). Décidé avec le porteur du projet : **on garde toutes les leçons**, on les **déplace** plus tôt sur le chemin, on ajoute des **ateliers**, une **révision lettre par lettre**, et deux nouveaux niveaux (6 et 7) avec plus d'arabe, de Coran et de Sunna.

## Le but, niveau par niveau

| Niveau | À la fin, l'enfant… |
| --- | --- |
| 1 · La graine | connaît ا ب ت ث et les trois voyelles ; lit بَ بِ بُ, تَ تِ تُ |
| 2 · La pousse | connaît 11 lettres ; lit toutes leurs syllabes |
| 3 · Le jeune arbre | **connaît tout l'alphabet** (avant : niveau 4) |
| 4 · L'arbre en fleurs | lit des syllabes collées, le soukoun et la chadda ; connaît les formes des lettres |
| 5 · L'arbre à fruits | lit les voyelles longues et des mots du Coran ; dit ses premières phrases |
| 6 · Je lis (nouveau) | lit seul une courte sourate voyellée (tanwin, ال, ة, ء) |
| 7 · Je comprends (nouveau) | comprend les mots fréquents du Coran et de la prière ; fait de petites phrases |

## Niveaux 1 à 5 : ce qui bouge

Les leçons ne changent pas de texte. Les ateliers (★) sont nouveaux, placés juste après la leçon qu'ils font pratiquer.

| Niveau | Arabe sur le chemin, dans l'ordre |
| --- | --- |
| 1 | ا · ب · ★ ا ب · **je compte de 1 à 5** (nouvelle) · ت · ث · ★ la famille de la barque · **les voyelles** (venues du niveau 3) · ★ je lis بَ بِ بُ |
| 2 | ج ح خ · ★ · **je compte de 6 à 10** (nouvelle) · د ذ · ★ · **ر ز س ش** (venue du niveau 3) · ★ · **mes premières phrases** (venue du niveau 5) |
| 3 | ص ض ط ظ · ★ · **ع غ ف ق** · ★ · **ك ل م ن** · ★ · **ه و ي** (venues du niveau 4) · ★ tout l'alphabet |
| 4 | **Les lettres se donnent la main** (nouvelle leçon : début, milieu, fin) · ★ · **les syllabes** (venue du niveau 5) · ★ · soukoun et chadda · ★ |
| 5 | **Les voyelles longues** (nouvelle leçon : ا و ي qui allongent) · ★ · mots du Coran · ★ |

En tout : 4 nouvelles leçons (écrites le 9 décembre 2026 par la chaîne Enseignant d'arabe → Scénario → Sources → Pédagogue ; leurs vidéos restent à faire) et 15 ateliers. Les niveaux 1 à 5 passent de 124 à 143 étapes.

**Pour un enfant qui a déjà avancé :** ce qu'il a fait reste fait. Une leçon déplacée plus tôt est déjà faite ou s'ouvre normalement ; un atelier nouveau derrière lui apparaît « à faire » sans bloquer le niveau où il est.

## Les premières phrases au niveau 2 (décidé le 9 décembre 2026)

« Mes premières phrases » (as-salamou 'alaykoum, ismi, choukran, ma'a s-salama) s'apprend à l'oreille : pas besoin de savoir lire. Elle passe du niveau 5 au niveau 2, un niveau après « Dire salam » (programme en spirale). Seule la phrase d'entrée change : « Tu sais lire des mots » devient « Tu sais déjà dire salam » (voix et vidéo refaites).

## Les nombres (décidé le 9 décembre 2026)

Les nombres arrivent dès le début, à l'oreille d'abord (comme un enfant arabophone), le mot arabe affiché avec sa transcription pour le parent :
- **Niveau 1 :** « Je compte de 1 à 5 » (وَاحِد، اِثْنَان، ثَلَاثَة، أَرْبَعَة، خَمْسَة), avec les 5 prières, les 5 doigts, les 3 points de ث.
- **Niveau 2 :** « Je compte de 6 à 10 ».
- **Niveau 3 :** les chiffres écrits en arabe (١ ٢ ٣…), dans un atelier.
- **Niveau 7 :** jusqu'à 20 et les dizaines.
- Dans les ateliers, l'exercice `compte` : il entend « thalatha » et touche les 3 dattes (quand les leçons des nombres seront écrites).

## Les ateliers

Une étape courte (2-3 minutes), **sans histoire**, avec la voix : 6 à 8 exercices sur les lettres déjà vues, surtout les plus récentes et celles que l'enfant confond.

- Les exercices : `ecoute-lettre`, `ecoute-syllabe`, `jumelles`, `lire`, `place`, `ordre`, `sens` (détail dans `agents/enseignant-arabe.md`).
- **Réussi** avec 5 bonnes réponses sur 7 ou plus ; sinon, on recommence tout de suite, avec d'autres exercices. Jamais de note affichée.
- **« Je trace » (décidé le 9 décembre 2026) :** à la fin des ateliers de lettres (a01 à a10), l'enfant trace au doigt les lettres nouvelles (deux au plus), par-dessus le modèle en pâle. Le tracé est réussi s'il couvre au moins 55 % de la lettre et reste dessus à 70 % (avec une marge pour un gros doigt). Jamais « faux » : « Encore un petit bout ! » ; après 3 essais, on peut passer. Prochaine étape : le point de départ et le sens du tracé, lettre par lettre, avec l'enseignant (`lib/models/trace_score.dart`, `lib/widgets/tracage.dart`).
- Fichiers : `assets/ateliers/<id>.json` (les lettres travaillées, les exercices) ; sur le chemin, une étape `"atelier": "<id>"` dans `assets/path.json`.

## Des ateliers très variés (décidé le 9 décembre 2026)

Le porteur du projet a trouvé les ateliers trop répétitifs. Ce qui change :
- **La matière, par lots :** `assets/arabe/mots.json` (lot 1 : 204 mots voyellés, par thèmes), `assets/arabe/questions.json` (lot 1 : 134 questions écrites à la main pour les ateliers a01 à a06), et la fiche de chaque lettre (points, où ils sont, sa forme) dans `lettres.json`. Lot 2 : niveau 3 ; lot 3 : niveaux 4 et 5. Objectif : environ 600 mots et 450 questions.
- **Une vingtaine de sortes d'exercices :** écouter la lettre, écouter la syllabe, les jumelles, lire, combien de points, dessus ou dessous, le nom de la lettre, la devinette, vrai ou faux, l'intruse, le petit signe, l'ordre, quel mot commence par, par quelle lettre commence ce mot (à l'oreille), le sens d'un mot, lire un mot, où est la lettre, les questions écrites, « Je trace ».
- **Jamais deux fois la même question dans un atelier**, et l'appli se souvient des 60 dernières questions vues dans chaque atelier pour ne pas les reposer trop vite.
- **Le rappel :** dans chaque atelier, 2 exercices sur 7 portent sur les lettres d'avant (celles qui reviennent aujourd'hui d'abord), ou sur les questions écrites des ateliers d'avant.
- **« Je me souviens »** pose aussi une ou deux questions sur les lettres qui reviennent ce jour-là (en plus des leçons).

## « J'écris » : de plus en plus difficile (décidé le 9 décembre 2026)

À la fin de chaque atelier (et dans « Je me souviens »), l'enfant écrit au doigt. Ce qu'il écrit n'utilise que des lettres déjà apprises, et la difficulté monte avec le niveau (champ `ecriture` de `assets/arabe/ateliers.json`) :

| Niveau | J'écris |
| --- | --- |
| 1 | la lettre, puis la syllabe, par-dessus le modèle |
| 2 | la lettre, la syllabe, puis un petit mot (بَاب) par-dessus le modèle |
| 3 | la lettre et un mot par-dessus le modèle ; recopier une syllabe sans modèle dessous |
| 4 | un mot par-dessus, puis recopier des mots |
| 5 | recopier, et la dictée (entendre le mot et l'écrire de mémoire) |

Pour recopier et la dictée, l'appli remet le tracé de l'enfant à la place et à la taille du modèle, puis compare (`recaler` dans `lib/models/trace_score.dart`), avec plus d'indulgence. « Je me souviens » fait écrire une lettre qui revient ce jour-là (ou un mot avec elle). Un tracé réussi fait avancer la fiche de la lettre ; un tracé abandonné la fait revenir le lendemain.

## « Je dis » (décidé le 9 décembre 2026)

Dans chaque atelier (un « Je dis » glissé au milieu des questions) et dans « Je me souviens » (une séance sur deux, à la place de « J'écris ») : l'enfant écoute le modèle, touche le micro et le dit, puis entend **sa voix, puis le modèle**. Il compare lui-même : « C'était pareil ! » ou « Je réessaie » (après 3 essais, il peut passer). Ce qu'il dit : une lettre ou une syllabe au niveau 1, puis des mots et les **phrases utiles** (Bismillah, al-hamdou lillah, as-salamou 'alaykoum, choukran, in cha Allah… thème « phrases » de `mots.json`).

- **Vie privée :** l'enregistrement reste sur l'appareil, n'est jamais envoyé, et s'efface en quittant l'écran. Sur iPhone, l'appli demande l'accès au micro (« Je dis ») ; sans micro, l'enfant le dit à voix haute et touche « Je l'ai dit ».
- Code : `lib/widgets/je_dis.dart`, `lib/models/atelier/dire.dart` ; paquet `record`.

À venir : les mini-jeux arabes, puis un essai de correction automatique de la voix, sur le téléphone (modèle de reconnaissance hors ligne, testé avec un enfant avant d'être activé).

## La révision lettre par lettre

- Chaque lettre (et chaque signe : voyelles, soukoun, chadda…) a sa **fiche**, comme les leçons dans « Je me souviens » : boîtes 1, 3, 7, 21, 60 jours.
- Une erreur dans un atelier ou une révision remet la lettre en boîte 0 : elle revient le lendemain.
- Nouveau bonus de « Je me souviens », à tour de rôle avec les deux autres : **« Écoute et touche la lettre »** (4 lettres proposées, dont la jumelle).

## Les voix arabes

Le narrateur français ne sait pas dire ع, ح, ق ou ض. Il faut **une voix arabe** pour chaque lettre, chaque syllabe (28 lettres × 3 voyelles, plus les voyelles longues et le tanwin) et chaque mot d'exemple : environ 250 petits sons.

- **Décidé :** la voix française provisoire en attendant les enregistrements du porteur du projet (`tools/voix/arabe.py`, sortie `medias/audio/arabe/`, même nom de fichier pour chaque son).
- Tant que `"voix_arabe"` vaut `false` dans `assets/arabe/lettres.json`, deux lettres que la voix française dit pareil (ح et ه, ق et ك, ص et س, ط et ت, ض et د, ظ ذ et ز, ع et ا) ne sont jamais ensemble dans un exercice d'écoute : on les distingue à la vue. Quand les vrais sons sont là, on passe `"voix_arabe"` à `true`.

## Niveau 6 · Je lis (environ 26 étapes)

| Arabe (7 leçons + 5 ★) | Coran (5) | Sunna (5) |
| --- | --- | --- |
| Le tanwin (ـً ـٍ ـٌ) | ad-Duha (93) | « Dis du bien ou tais-toi » (an-Nawawi n° 15, al-Bukhari et Muslim) |
| La ta marbouta ة | ach-Charh (94) | « Ô enfant, je vais t'apprendre des paroles » (n° 19, at-Tirmidhi, hasan sahih) |
| La hamza ء | at-Tin (95) | « Efface une mauvaise action par une bonne » (n° 18, at-Tirmidhi, hasan) |
| ال : les lettres lunaires | al-Qadr (97) | « La bonne parole est une aumône » (n° 26, al-Bukhari et Muslim) |
| ال : les lettres solaires | Ayat al-Kursi (2:255) | « Laisser ce qui ne te concerne pas » (n° 12, at-Tirmidhi, hasan) |
| Je lis al-Ikhlas seul | | |
| Je lis la Fatiha seul | | |

Plus 4 pauses-jeux et le défi. Les hadiths sont écrits en arabe, avec la voix arabe et la voix française séparées (comme à la veillée) : ils servent aussi à lire.

## Niveau 7 · Je comprends (environ 26 étapes)

| Arabe (7 leçons + 5 ★) | Coran (5) | Sunna (5) |
| --- | --- | --- |
| Les mots de la Fatiha, un par un | al-'Alaq (96:1-5) : « Lis ! » | « La religion, c'est le bon conseil » (n° 7, Muslim) |
| Les mots qui reviennent le plus dans le Coran | al-A'la (87) | « Allah aide celui qui aide son frère » (n° 36, Muslim) |
| Ce que je dis dans la prière | al-Layl (92) | « Allah aime le travail bien fait en toute chose » (n° 17, Muslim) |
| أَنَا، أَنْتَ، هُوَ : moi, toi, lui | al-Balad (90) | « Faites ce que vous pouvez » (n° 9, al-Bukhari et Muslim) |
| Ma maison, ma famille en arabe | « Seigneur, augmente ma science » (20:114) | « Chaque Subhan Allah est une aumône » (n° 25, Muslim) |
| Les nombres jusqu'à 20, les dizaines | | |
| هٰذَا، هٰذِهِ : ma première phrase | | |

Plus 4 pauses-jeux et le défi.

## Ce qui reste à vérifier

- **Comité :** le choix des sourates et des hadiths (texte exact, numéro, jugement) ; aucun ne doit faire peur. Les hadiths n° 13, 16 et 2 sont déjà sur le chemin : ils ne reviennent pas.
- **Sources :** chaque mot du Coran cité (sourate:verset).
- **Pédagogue :** l'ordre des niveaux 6 et 7 et la longueur des ateliers.

## Comment on construit

1. Les ateliers, la révision lettre par lettre et les voix arabes provisoires ; le chemin des niveaux 1 à 5 réordonné.
2. Les 2 nouvelles leçons des niveaux 4 et 5.
3. Le niveau 6, série par série (5 étapes à la fois, avec tous les agents), puis le niveau 7.
