# Vérification des sources : les histoires du soir

*Agent Sources, 3 décembre 2026. Contenu : `assets/histoires_soir.json`. Statut : brouillon.*

**Méthode.** Chaque phrase est classée : *fond sourcé* (dit par la source), *cadre* (mise en récit sans contenu religieux), ou *sans source* (retiré). Les paroles sont rapportées au discours indirect, sauf la question du Prophète ﷺ à Abu 'Umayr, citée comme le rapporte le hadith. La dernière phrase de chaque histoire est du cadre (une invitation pour le soir).

| Histoire | Source | Ce qui a été retiré à la relecture | Point pour le comité |
| --- | --- | --- | --- |
| Les dormants de la caverne | Sourate al-Kahf (18), versets 9-26 ; sens selon as-Sa'di | Le nombre des jeunes gens (le Coran ne le tranche pas, v. 22), leurs noms, le nom du chien ; l'invocation n'est pas citée entre guillemets (pas de traduction officielle chargée pour cette sourate) | Relecture du résumé des versets 17 à 19 |
| L'homme et le chien qui avait soif | Sahih al-Bukhari et Sahih Muslim, hadith d'Abu Hurayra | « une journée très chaude », « eau fraîche », « pour avoir les mains libres » (absents du hadith) | Numéros des hadiths |
| Abou 'Oumayr et son petit oiseau | Sahih al-Bukhari et Sahih Muslim, hadith d'Anas ibn Malik | La mort de l'oiseau (absente de la version de Bukhari retenue), « avec douceur » | Numéros ; la traduction de la question « qu'a fait le petit oiseau ? » |
| Le petit-fils sur le dos du Prophète ﷺ | Sunan an-Nasa'i et Musnad Ahmad, hadith de Shaddad ibn al-Had | Le nom exact de l'enfant (al-Hasan ou al-Husayn, le rapporteur hésite) | **Jugement du hadith** (sahih selon al-Albani) et numéros |
| La pluie du vendredi | Sahih al-Bukhari et Sahih Muslim, hadith d'Anas ibn Malik | « il ne pleuvait plus depuis longtemps » | Numéros ; « six jours » selon la version retenue |

**Écartée :** « Le chameau qui pleurait » (Sunan Abi Dawud), gardée en réserve dans `docs/histoires-du-soir/propositions.md`.

**Voix :** la voix française de synthèse dit « salla Llahou alayhi wa sallam » après le nom du Prophète ﷺ, et prononce mal Abou 'Oumayr, al-Hasan, al-Husayn et Shaddad, en attendant les enregistrements.

## Papi raconte : les épisodes du niveau 1 (4 décembre 2026)

*Agent Sources. Ces histoires suivent la frise du temps (`assets/frise.json`) : Papi les raconte quand l'enfant a fait la leçon de l'épisode. La première et la dernière phrase sont du **cadre** (Papi, son fauteuil, son thé, son livre) ; tout le reste est du **fond** et suit les sources des leçons correspondantes, avec un peu plus de détails.*

| Histoire (épisode) | Fond sourcé | Retiré ou adouci | Point pour le comité |
| --- | --- | --- | --- |
| Au tout début (`creation`) | Bukhari 3191 (« il y avait Allah, et rien d'autre », vérifié sur sunnah.com) ; 7:54 (six jours) ; 13:3 (la terre étendue, montagnes, rivières) ; 21:30 et 21:33 (l'eau, toute chose vivante ; chacun dans son orbite) ; 50:38 (aucune fatigue) ; 17:44 et 24:41 (tout glorifie Allah, les oiseaux ailes déployées) | Le Trône sur l'eau et l'écriture dans le Livre (Bukhari 3191) : gardés pour plus tard, trop abstraits à 6 ans. « Comme un poisson nage dans l'eau » : image du cadre, déjà validée dans la leçon. | Les « six jours » sans commentaire : suffisant pour l'âge ? |
| Adam et le premier pardon (`adam`) | 2:30-37 (l'annonce aux anges, les noms, la prosternation sauf Iblis, le Paradis et l'arbre, la descente, le repentir accepté) ; 15:26-29 (l'argile, l'esprit insufflé) ; 7:20-23 (le murmure du Shaytan, la demande de pardon) ; 4:1 (tous les gens viennent d'eux) | « Khalifa » rendu par « des hommes qui vivraient sur la terre, les uns après les autres » (sens selon as-Sa'di) ; « Il lui a insufflé de Son esprit » rendu par « Il lui a donné la vie » ; l'invocation d'Adam au discours indirect | La formule « Il lui a donné la vie » pour 15:29 |
| Le bébé né un lundi (`naissance`) | Ibn Hicham et le Nectar cacheté (La Mecque, l'année de l'éléphant, les Banou Hachim, Amina, Abdallah mort avant la naissance, le nom donné par Abd al-Muttalib) ; sourate al-Fil (105) ; Muslim 1162 b (le jeûne du lundi, vérifié sur sunnah.com) | Les oiseaux et les pierres de la sourate al-Fil (gardés pour le niveau 4) | Passages exacts d'Ibn Hicham ; la mention de la mort d'Abdallah pour des enfants de 6 ans (douce, sans détail) |
| Halima, la nourrice du désert (`halima`) | Ibn Hicham, récit de Halima rapporté par Ibn Ishaq (sécheresse, Banu Sa'd, le bébé qui pleure de faim, aucune ne prend l'orphelin, le lait suffit aux deux, la chamelle, l'ânesse, le bien tant qu'il reste chez eux) ; le Nectar cacheté (la coutume des nourrices du désert) | Les paroles de Halima au discours indirect ; l'ouverture de la poitrine (gardée pour plus tard) ; « l'air pur » (raison non retenue) | Passages exacts d'Ibn Hicham |

**Voix :** provisoire (Piper), comme les autres histoires du soir : `python3 tools/voix/histoires_soir.py voix.onnx papi-creation papi-adam papi-naissance papi-halima`.

## Papi raconte : les épisodes du niveau 2 (5 décembre 2026)

*Agent Sources. Même méthode : première et dernière phrase de cadre, le reste en fond sourcé.*

| Histoire (épisode) | Fond sourcé | Retiré ou adouci | Point pour le comité |
| --- | --- | --- | --- |
| Le grand bateau de Nouh (`nouh`) | 71:2-9 et 23 (l'appel jour et nuit, en public et en secret ; les doigts dans les oreilles, les vêtements sur la tête ; les idoles) ; 29:14 ; 11:37-44 (le bateau, les moqueries, un couple de chaque espèce, la famille et les croyants peu nombreux, « au nom d'Allah », al-Judi) ; 54:11-12 | Le fils de Nouh qui se noie (11:42-43) : gardé pour plus tard ; « des vagues comme des montagnes » rendu par « de grandes vagues » | Rien de nouveau par rapport à la leçon |
| Ibrahim regarde les étoiles (`ibrahim-pere`) | 6:74-79 (l'étoile, la lune, le soleil qui disparaissent ; Ibrahim se tourne vers le Créateur) ; 19:42-47 (« ô mon père », « paix sur toi ») | La lecture d'as-Sa'di est suivie : Ibrahim argumente face à son peuple, il ne doute pas. « Je demanderai pardon pour toi » (19:47) n'est pas repris, pour ne pas ouvrir la question de 9:114. | La phrase « Ibrahim voulait montrer une chose à son peuple » (lecture d'as-Sa'di) |
| Le petit garçon et son grand-père (`orphelin`) | Ibn Hicham (le voyage à Yathrib, la mort d'Amina à al-Abwa' à six ans, Abd al-Muttalib et le tapis à l'ombre de la Kaaba, sa mort quand l'enfant a huit ans, Abou Talib) ; 93:6 ; **Bukhari 6005** (Sahl ibn Sa'd, vérifié sur sunnah.com) | La parole du grand-père (« il aura une grande destinée ») : seule l'idée « laissez-le » est gardée | Passages exacts d'Ibn Hicham ; la mort d'Amina dite en une phrase |
| Le premier travail du Prophète ﷺ (`berger`) | Ibn Hicham (les agneaux derrière les tentes, avec son frère de lait) ; **Bukhari 2262** (Abu Hurayra, vérifié sur sunnah.com) | La journée du berger est du cadre, sans contenu religieux | Le voyage en Syrie avec Abou Talib (Bahira) : non retenu, à discuter pour plus tard |
| Celui à qui on peut tout confier (`al-amin`) | Ibn Hicham (le surnom al-Amin, les dépôts, Ali qui reste pour les rendre à l'Hégire) ; 4:58 | « Nous ne t'avons jamais entendu mentir » (la colline de Safa) : non retenu tant que le numéro n'est pas vérifié | Passages exacts d'Ibn Hicham |

**Voix :** `python3 tools/voix/histoires_soir.py voix.onnx papi-nouh papi-ibrahim papi-orphelin papi-berger papi-al-amin`.

## Papi raconte : les épisodes du niveau 3 (5 décembre 2026)

*Agent Sources. Même méthode : première et dernière phrase de cadre, le reste en fond sourcé.*

| Histoire (épisode) | Fond sourcé | Retiré ou adouci | Point pour le comité |
| --- | --- | --- | --- |
| Le puits de Zamzam et la maison d'Allah (`kaaba`) | **Bukhari 3364** (Hajar et Ismaïl dans la vallée, « Allah ne nous abandonnera pas », Safa et Marwa sept fois, l'ange et Zamzam, puis la construction) ; 2:127, 2:158, 22:26 | Le détail de l'ange qui creuse avec son talon ou son aile ; les Jurhum | Rien de nouveau : numéro déjà vérifié |
| Youssouf, le puits et la belle patience (`youssouf-reve`) | 12:4 et 8-21 (la jalousie, le puits, l'inspiration d'Allah, le mensonge, « une belle patience », les voyageurs, l'Égypte) | La chemise tachée d'un faux sang ; la vente pour quelques dirhams | L'histoire s'arrête à l'Égypte : la suite (le pardon) est au niveau 4 |
| Khadija et le voyage au Cham (`khadija`) | Ibn Hicham (le commerce, la réputation de véracité, Maysara, le mariage à vingt-cinq ans) ; **Bukhari 3818** (il parlait d'elle très souvent, vérifié sur sunnah.com) | La jalousie de 'Aïcha dans le hadith | Passage exact d'Ibn Hicham |
| Le tissu qui a ramené la paix (`pierre-noire`) | Ibn Hicham (chaque tribu un pan de mur, la dispute de plusieurs nuits, le plus âgé, al-Amin, le vêtement aux quatre bords) | Le serment des tribus aux mains trempées dans le sang ; le nom d'Abu Umayya | Passage exact d'Ibn Hicham |
| La nuit où le Coran a commencé (`hira`) | **Bukhari 3** (Hira, « lis ! », les premiers versets, « couvrez-moi », les paroles de Khadija, Waraqa et l'ange de Moussa) ; **Bukhari 3902** (quarante ans) ; Ibn Hicham (Khadija la première à croire) | L'étreinte de l'ange (trois fois) | La phrase « Khadija a été la première à croire en lui » |

**Voix :** `python3 tools/voix/histoires_soir.py voix.onnx papi-kaaba papi-youssouf papi-khadija papi-pierre-noire papi-hira`.

## Papi raconte : les épisodes du niveau 4 (7 décembre 2026)

*Agent Sources. Même méthode : première et dernière phrase de cadre, le reste en fond sourcé.*

| Histoire (épisode) | Fond sourcé | Retiré ou adouci | Point pour le comité |
| --- | --- | --- | --- |
| La chemise de Youssouf (`youssouf-pardon`) | 12:21-56 (la maison du ministre, la prison injuste, le rêve des vaches, les réserves) ; 12:58-100 (le pardon, la chemise, Ya'qoub qui revoit, la famille en Égypte) | La femme du ministre ; la coupe dans le sac du petit frère ; la prosternation du verset 100 | Rien de nouveau |
| Ayyoub et la pluie d'or (`ayyoub`) | **Bukhari 279** (les sauterelles d'or, « je ne peux me passer de Ta bénédiction », vérifié sur sunnah.com) ; 38:41-44 | La nudité mentionnée dans le hadith | Rien de nouveau |
| Le petit panier sur le fleuve (`moussa`) | 28:4-13 (l'inspiration à la mère, le coffre, la femme de Pharaon, la sœur, les nourrices, le retour) ; 20:38-40 | « Ne le tuez pas » (28:9) ; le massacre des nouveau-nés | Le mot « Nil » (as-Sa'di : le fleuve d'Égypte) |
| Bilal et le mot Ahad (`premiers-musulmans`) | Ibn Hicham (Umayya, le soleil, « Ahad, Ahad », Abou Bakr l'affranchit) ; **Bukhari 3754** (« il a affranchi notre maître », vérifié sur sunnah.com) ; le Nectar cacheté (premier muezzin) | La pierre sur la poitrine ; le sort d'Umayya à Badr | Passages exacts d'Ibn Hicham |
| Le parchemin et les termites (`moqueries`) | Ibn Hicham et le Nectar cacheté (le boycott, le défilé d'Abou Talib, la termite, « bismika Allahumma ») | Les cris des enfants affamés ; les noms des chefs | Durée (environ trois ans) et passages exacts |
| Les raisins de 'Addas (`taif`) | Ibn Hicham et le Nectar cacheté (le jardin de 'Utba et Shayba, 'Addas, Ninive, « mon frère Younous ») | La conversion de 'Addas (rapportée de façons différentes) | Passage exact d'Ibn Hicham |

**Voix :** `python3 tools/voix/histoires_soir.py voix.onnx papi-youssouf-pardon papi-ayyoub papi-moussa papi-bilal papi-termites papi-taif`.

## Papi raconte : les épisodes du niveau 5 (8 décembre 2026)

*Agent Sources. Même méthode : première et dernière phrase de cadre, le reste en fond sourcé.*

| Histoire (épisode) | Fond sourcé | Retiré ou adouci | Point pour le comité |
| --- | --- | --- | --- |
| La huppe et la reine de Saba (`souleymane`) | 27:20-44 (les oiseaux passés en revue, la nouvelle de Saba, le culte du soleil, la lettre « au nom d'Allah… », la reine qui se soumet à Allah) | La menace contre la huppe (v. 21) ; les cadeaux ; le trône apporté ; le palais de verre | Rien de nouveau |
| La courge et les cent mille (`younous`) | 37:139-148 (la terre nue, l'arbre de *yaqtin*, cent mille ou plus qui croient) ; 10:98 ; 21:87-88 | Le châtiment écarté (10:98) n'est pas raconté | « Courge » pour *yaqtin* (as-Sa'di) |
| Les oiseaux d'argile (`issa`) | 3:49-51 (l'oiseau d'argile, l'aveugle et le lépreux, « par la permission d'Allah », « adorez-Le ») ; 5:110 | La résurrection des morts ; « le lépreux » devient « des malades » | Rien de nouveau |
| Le cheval de Souraqa (`hijra`) | **Bukhari 3615** (Souraqa, « ne sois pas triste, Allah est avec nous », le cheval qui s'enfonce, la promesse tenue) ; **Bukhari 3906** (la récompense de Qouraych) ; 9:40 — vérifiés sur sunnah.com | « Invoqua contre lui » devient « invoqua Allah » | Rien de nouveau |
| Le tronc qui pleurait (`medine`) | **Bukhari 3584** (la chaire proposée par les Ansar, le tronc qui pleure comme un enfant, l'étreinte, « le rappel qu'il entendait ») ; **Bukhari 3583** — vérifiés sur sunnah.com | « Une femme ou un homme des Ansar » : la femme seulement | Rien de nouveau |
| Ferme ta porte, tu es à l'abri (`grand-pardon`) | **Muslim 1780** (« qui ferme sa porte est en sécurité », vérifié par recherche) ; **Abu Dawud 3021** (Abou Soufyane musulman, la même annonce) | Les combats du même hadith | Le jugement d'Abu Dawud 3021 (hasan selon al-Albani, relevé par recherche) |
| Qui a fait le bien aujourd'hui ? (`compagnons`) | **Muslim 1028** (les quatre bonnes actions d'Abou Bakr en un jour, vérifié par recherche) | — | Rien de nouveau |

**Voix :** `python3 tools/voix/histoires_soir.py voix.onnx papi-huppe papi-younous-peuple papi-issa-oiseaux papi-souraqa papi-tronc papi-portes papi-abou-bakr`.

- Recette étape 1 (10 décembre 2026, lot textes) : toutes les phrases ramenées à 15 mots au plus (27 histoires) ; papi-younous-peuple : « Alors, n'attends pas pour demander pardon à Allah » ; papi-al-amin aligné sur la leçon corrigée ; papi-portes et papi-abou-bakr : intentions prêtées retirées. Voix medias/audio/soir/<id>.mp3 à refaire.

## Décision du 14 décembre 2026 : récits de la Sira à la chaîne discutée

*Agent Sources, avec le Pédagogue. Même méthode : première et dernière phrase de cadre, le reste en fond sourcé. Les deux nouvelles histoires restent à la place des retirées dans `assets/histoires_soir.json` et dans la frise (même épisode, même déblocage) ; phrases de 15 mots au plus, histoire de 130 mots au plus (niveau 4).*

| Histoire (épisode) | Fond sourcé | Retiré ou adouci | Point pour le comité |
| --- | --- | --- | --- |
| **Retirée** : Les raisins de 'Addas (`taif`, ancien id `papi-taif`) | — | Récit mursal (al-'Umari ; Islamqa n° 440114) qui met une parole dans la bouche du Prophète ﷺ | Audio `medias/audio/soir/papi-taif.mp3` (et R2) à retirer |
| **Nouvelle** : Le nuage et l'ange des montagnes (`taif`, `papi-nuage-taif`, 128 mots) | **Bukhari 3231** ('Aïcha demande s'il a connu un jour plus dur ; le chef qui n'accepte pas ; il repart affligé ; le nuage, Jibril, « Allah a entendu » ; l'ange des montagnes le salue et propose de punir ; « j'espère que de leur descendance… ») — vérifié sur sunnah.com | Uhud (nommé dans la question de 'Aïcha) ; les deux montagnes refermées (« punir » suffit) ; le nom d'Ibn 'Abd Yalil et de Qarn ath-Tha'alib ; « leur descendance » rendu par « leurs enfants », comme dans la leçon | Doublon assumé avec la leçon sira-taif (option validée : la leçon sous une autre forme, par la voix de 'Aïcha) |
| **Retirée** : Le parchemin et les termites (`moqueries`, ancien id `papi-termites`) | — | Annonce de l'invisible prêtée au Prophète ﷺ par une voie très faible (Ibn Ishaq sans chaîne ; Musa ibn 'Uqba mu'dal) | Audio `medias/audio/soir/papi-termites.mp3` (et R2) à retirer |
| **Nouvelle** : La promesse du voyageur (`moqueries`, `papi-voyageur`, 119 mots) | **Bukhari 3612** (Khabbab : la plainte au Prophète ﷺ couché sur son manteau à l'ombre de la Kaaba ; « ne pries-tu pas Allah pour nous ? » ; le voyageur de Sanaa à Hadramaout qui ne craint qu'Allah, et le loup pour ses moutons ; « mais vous êtes pressés ») ; **Bukhari 3660** (peu nombreux au début) — vérifiés sur sunnah.com | Ce que les croyants d'avant ont subi (milieu du hadith) ; « Par Allah » (serment rendu par « il leur a promis ») | « Au Yémen » (cadre, géographie) |

**Changements dans les histoires gardées :** papi-halima §3, papi-berger §2, papi-khadija §5, papi-orphelin §6 commencent par « On raconte que… » ; papi-pierre-noire §4-5 sans « plusieurs nuits » ni « le plus âgé » (al-Hakim 1683 ajouté). Notes de source seulement : papi-naissance, papi-al-amin, papi-bilal (Ibn Majah 150, hasan), papi-orphelin (Amina, huit ans).

**Voix :** `python3 tools/voix/histoires_soir.py voix.onnx papi-nuage-taif papi-voyageur papi-halima papi-berger papi-khadija papi-orphelin papi-pierre-noire`.
