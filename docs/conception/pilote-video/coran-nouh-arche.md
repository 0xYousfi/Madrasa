# Vidéo : Nouh et l'arche (`coran-nouh-arche`) — storyboard à valider

*30 décembre 2026. Narrateur seul (voix n° 10 ; « surpris » sur les questions, « joyeux » sur les exclamations),
clips vivants, environ 60 s. **Nouveauté demandée par le propriétaire : la pause du milieu est le jeu « Deux par
deux » à la place de la question** ; la vidéo reprend quand le dernier couple est monté. Le moment de jeu séparé
(après la vidéo) disparaît ; la question de l'étape 2 reste après la vidéo.*

**Règles** : Nouh n'est jamais montré (ni visage, ni silhouette, ni ombre, ni main), ni les croyants qui montent
avec lui. Rien qui fait peur : l'eau est une pluie douce et une arche qui flotte au calme ; aucune noyade, aucune
vague menaçante. La famille et les cousins sont des personnes ordinaires ; l'enfant toujours de dos.
**Sources** (`faits` vérifiés de la leçon) : Hud 11:25-44 (Nouh appelle son peuple ; l'arche ; les notables qui
passent se moquent, v. 38 ; « Charge [dans l’arche] un couple de chaque espèce… », v. 40 ; peu ont cru) ;
al-'Ankabut 29:14-15 ; al-Qamar 54:11-12 (l'eau du ciel et de la terre) ; as-Sa'di. Aucune liste d'animaux.

| Scène | Image (clip ?) | Narrateur (relu par Sources le 30 décembre) |
| --- | --- | --- |
| 1 | La cour de récré, papiers par terre ; l'enfant de dos qui en ramasse un ; des copains plus loin (c1-cour-5) | À la récré, tu vois des papiers par terre. Tu dis : « On les ramasse ensemble ? » Tes copains rigolent. Tu as envie de laisser tomber. (cadre) |
| 2 | Le village ancien, sans personne (n2-village-23) | Il y a très longtemps, الله a envoyé le prophète نوح à son peuple. (fait-01, 11:25 ; 29:14) |
| 3 | Le même village, du jour à la nuit | Il est resté très, très longtemps parmi eux. Il les a appelés à adorer الله seul. Mais peu de gens ont cru avec lui. (fait-03, 29:14 ; fait-02, 11:26 ; fait-04, 11:40) |
| 4 | Le chantier : la coque de l'arche du jeu, ouverte, des planches (retouche du décor ; clip) | Un jour, الله lui a demandé de construire un grand bateau : l'arche. (fait-05/06, 11:37-38) |
| 5 | Le même chantier, autre cadrage, le chemin vide | Chaque fois que des chefs de son peuple passaient, ils se moquaient de lui. (fait-07, 11:38 « des notables ») |
| 6 | L'arche presque finie (retouche), coups de marteau au loin | Que va faire نوح ? (surpris) Il a continué à construire l'arche ! (fait-08, 11:38) |
| 7 | L'arche finie sur la colline, le ciel qui se couvre, les premières gouttes (clip) | Puis l'eau est venue, du ciel et de la terre. الله lui a dit de faire monter un couple de chaque espèce. (fait-09, 54:11-12 ; fait-10, 11:40) |
| ⏸ | **Le jeu « Deux par deux »** | |
| 8 | Les animaux du jeu qui montent la rampe, la porte | Les croyants sont montés avec lui. (fait-11, 11:40-41 ; juste selon Sources. Choix du propriétaire : on ne parle pas de sa famille, pour ne pas ouvrir l'histoire du fils qui n'est pas monté. Jamais « seulement les croyants ».) |
| 9 | L'arche qui flotte au calme (retouche ; clip) | Et الله a sauvé نوح et les gens de l'arche ! (joyeux ; fait-12, 29:15) |
| 10 | La cour : l'enfant de dos jette un papier, un copain vient aider (c2-cour-fin-23 ; clip) | Comme نوح a continué, tu continues à ramasser. Et un copain vient t'aider ! — bandeau : Même si on se moque, je continue. (cadre) |

**Moqueurs** : non montrés (décision prudente) ; « des chefs de son peuple », jamais « tout le monde ». Ne jamais dire
que Nouh s'est tu (il leur a répondu, 11:38-39).

**Coût estimé** : 5 nouvelles images × 2 ≈ 0,15 $ (parc chute, village, chantier, arche qui flotte, parc reprise) ;
4 clips ≈ 1,40 $ (chantier, pluie, arche qui flotte, vélo) ; voix ≈ 0,08 $. Réutilisés sans frais : le décor de
l'arche et les animaux animés du jeu. Total ≈ 1,65 $.

**Appli** (fait) : nouveau champ `pause_jeu` (au lieu de `pause_question`) avec `t` et `jeu: "arche"` ; à l'arrêt, le
jeu s'ouvre par-dessus la leçon, puis la vidéo reprend. Le champ `jeu` (moment après la vidéo) est retiré de la
leçon de Nouh.

**Montage** : `tools/videos/coran_nouh.py` (pluie douce dessinée par nous sur le clip ; les animaux du jeu montent la rampe). 52,9 s, pause du jeu à 38,34 s.
