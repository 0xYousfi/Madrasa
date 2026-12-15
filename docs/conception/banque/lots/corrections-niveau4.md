# Corrections du niveau 4 après la relecture de l'administrateur

*Rôles Scénario, Sources, Pédagogue et Enseignant d'arabe, 15 décembre 2026. L'administrateur a approuvé toutes les propositions de la relecture du niveau 4. Elles sont appliquées dans les leçons (`assets/lessons/`), avec le texte des `notes.md` des lots. Trois questions sont écrites ici, comme il l'a demandé (le Rahman `#r1`, le Ramadan `#q`, l'Aïd `#r1`). Trois textes des notes sont ajustés parce qu'une règle l'exigeait ; ils sont signalés plus bas. `coran-souleymane-fourmi` n'est pas touchée. Les lots du niveau 5 non plus.*

## À retirer de la banque (questions b.. du lot)

| Question | Prise par | Clé |
| --- | --- | --- |
| `croire-rahman-rahim#b01` | `croire-rahman-rahim#r1` | fait 01, `vrai-faux` (même texte, ressemblance 1,00, même réponse « vrai ») |

La question reste dans `croire-rahman-rahim/questions.json`. Au prochain versement, elle doit passer « refusee ». Aucune autre réécriture ne prend la clé d'une question b.

## 1. Questions réécrites, leçon par leçon

Dans ce tableau, « vrai » veut dire un vrai/faux dont la réponse est VRAI, et « 2 choix » une question de leçon à deux choix, « C'est vrai » (la bonne) et « C'est faux ». `#q` = `question`, `#r1` = `revision[0]`, `#r2` = `revision[1]`. La colonne `rattacher` donne les faits (le fait principal en premier) et le type. Un `#q` à deux choix « C'est vrai / C'est faux » est un vrai vrai/faux : il est donc typé `vrai-faux`.

| Leçon | Champ | Avant | Après | `rattacher` (lot) |
| --- | --- | --- | --- | --- |
| `croire-rahman-rahim` | `#q` | « Combien en a-t-Il gardé ? » (« Cinquante », « Quatre-vingts » : faux nombres sur ce qu'Allah a fait) | 2 choix : « Allah a gardé auprès de Lui quatre-vingt-dix-neuf parts de miséricorde. Est-ce vrai ? » | 08, 09 `combien` → **08, 09 `vrai-faux`** |
| `croire-rahman-rahim` | `#r1` | Choix « Quels deux beaux noms d'Allah dit-on dans Bismillah ? » (« Al-Kawthar et al-'Asr », « Al-Amin et as-Sadiq » donnés comme noms d'Allah) | **Écrite ici.** Vrai : « Dans Bismillah, il y a deux beaux noms d'Allah : ar-Rahman et ar-Rahim. » ; retour « C'est vrai. Deux beaux noms, qui parlent de Sa miséricorde. » (texte proposé dans les notes) | 01, 05 `quoi` → **01, 05 `vrai-faux`** (b01 retirée) |
| `pratique-ramadan` | `#q` | « Avec quoi le Prophète ﷺ rompait-il son jeûne ? » (« soupe », « pain » : des gestes qu'il n'a pas faits) | **Écrite ici.** 2 choix : « À l'iftar, le Prophète ﷺ commençait par des dattes. Est-ce vrai ? » ; retours « Oui ! Des dattes fraîches, sinon des dattes sèches, sinon quelques gorgées d'eau. » / « Écoute encore l'histoire : avec quoi rompait-il son jeûne ? » | 06, 07, 08 `quoi` → **06, 07, 08 `vrai-faux`** |
| `coran-an-nasr` | `#q` | « Quand la victoire arrive, que fait le Prophète ﷺ ? » (« une grande fête », « se repose » : des demandes prêtées à la sourate) | 2 choix : « Dans an-Nasr, Allah demande au Prophète ﷺ **de célébrer Sa gloire et d'implorer Son pardon**. Est-ce vrai ? » ; retours des notes | 05 `quoi` → **05 `vrai-faux`** |
| `coran-an-nasr` | `#r2` | Vrai/faux **faux** « …un par un, très lentement. » | Vrai : « La sourate an-Nasr annonce que les gens entrent en foule dans la religion d'Allah. » | 04 `vrai-faux` (inchangé) |
| `bon-caractere-colere` | `#r1` | Choix « Qui est le vrai fort, d'après le Prophète ﷺ ? » (enseignements faux prêtés au Prophète ﷺ) | Vrai : « Le Prophète ﷺ a dit que le vrai fort se maîtrise **dans la colère**. » ; retour des notes | 05, 04 `quoi` → **05, 04 `vrai-faux`** |
| `sira-premiers-musulmans` | `#q`, choix « Ali » | Retour « Ali, l'enfant, a cru très tôt… » (un détail faible donné comme sûr) | Retour : « Ce n'est pas Ali. Qui était la toute première, dans la maison du Prophète ﷺ ? » | 02 `qui` (inchangé) |
| `coran-youssouf-pardonne` | `#q` | « …qu'a fait Youssouf ? » (« Il est parti voir le roi », « Il est retourné à son travail ») | Situation : « Ton copain a raconté ton secret. Le lendemain, il s'excuse. Que fais-tu, comme Youssouf ? » (texte des notes) | 09, 08 `quoi` → **13, 09 `situation`** |
| `coran-youssouf-pardonne` | `#r1` | Choix « Que faisait Youssouf… ? » (troupeaux, bateaux du roi) | Vrai : « En Égypte, Youssouf s'occupait des réserves de nourriture. » | 02, 01 `quoi` → **02 `vrai-faux`** |
| `coran-youssouf-pardonne` | `#r2` | Vrai/faux **faux** « Les frères ont tout de suite reconnu Youssouf. » | Vrai : « Youssouf a reconnu ses frères, mais eux ne l'ont pas reconnu. » | 05 `vrai-faux` (inchangé) |
| `pratique-aid` | `#r1` | Choix « Que mangeait le Prophète ﷺ le matin de l'Aïd al-Fitr… ? » (« pain », « olives ») | **Écrite ici.** Vrai : « Pour la fête du Fitr, le Prophète ﷺ prenait des dattes avant de sortir. » ; retour « C'est vrai : il ne sortait pas avant d'avoir mangé des dattes. » | 05, 06 `quoi` → **05 `vrai-faux`** |
| `pratique-aid` | `#r2` | Vrai/faux **faux** « …par le même chemin qu'à l'aller. » | Vrai : « Le jour de l'Aïd, le Prophète ﷺ revenait par un autre chemin. » | 09 `vrai-faux` (inchangé) |
| `croire-paradis` | `#q` | « Comment sont les merveilles du Paradis ? » (comparaisons avec les parcs et les jouets) | 2 choix : « Allah a préparé au Paradis des merveilles que personne ne peut imaginer. Est-ce vrai ? » | 10, 09 `quoi` → **10, 09 `vrai-faux`** |
| `pratique-sadaqa` | `#q` | « D'après le Prophète ﷺ, lequel de ces gestes est une sadaqa ? » | Situation : « Un copain est triste, et tu n'as rien à lui donner. Quelle sadaqa peux-tu lui faire ? » | 09, 10 `quoi` → **09, 10 `situation`** |
| `pratique-sadaqa` | `#r1` | Choix « À quoi ressemble celui qui donne pour Allah ? » (autres images prêtées au Coran) | Vrai : « Dans le Coran, celui qui donne pour Allah ressemble à une graine aux sept épis. » | 02, 03, 04 `quoi` → **02, 03, 04 `vrai-faux`** |
| `pratique-sadaqa` | `#r2` | Vrai/faux **faux** « La sadaqa diminue ce qu'on a. » | Vrai : « Le Prophète ﷺ a dit que la sadaqa ne diminue pas ce qu'on a. » | 05 `vrai-faux` (inchangé) |
| `sira-moqueries` | `#q`, choix « Je me moque d'eux à mon tour » | Retour « Le Prophète ﷺ ne répondait pas aux moqueries par des moqueries. » | Retour : « Allah a demandé au Prophète ﷺ de s'écarter d'eux, d'une belle façon. Et toi ? » | 13, 15 `situation` (inchangé) |
| `sira-moqueries` | `#r1`, un choix | « Celui qu'on critique » (l'insulte de Qouraych donnée comme sens du nom du Prophète ﷺ) | « Celui qui voyage » ; retour « Pas celui qui voyage. C'est un nom de louange : que veut-il dire ? » | 05 `sens` (inchangé) |
| `coran-ayyoub` | `#r1` | Choix « Qu'est-ce qui a jailli… ? » (« un arbre », « un coffre plein d'or ») | Vrai : « Une source d'eau fraîche a jailli pour Ayyoub. Il s'y est lavé, et il en a bu. » | 09, 08 `quoi` → **09, 08 `vrai-faux`** |
| `coran-moussa-pharaon` | `#q` | « …pourquoi Moussa n'avait-il pas peur ? » (fausses raisons prêtées à Moussa) | Situation : « Ce soir, il y a de l'orage, et tu as un peu peur. Que peux-tu dire, comme Moussa ? » | 07 `pourquoi` → **16, 07 `situation`** |
| `coran-moussa-pharaon` | `#r1` | Choix « …qu'a fait Moussa avec son bâton ? » (gestes faux) | Vrai : « Allah a révélé à Moussa : « Frappe la mer de ton bâton ! » » (26:63 mot pour mot) | 08, 09 `quoi` → **08 `vrai-faux`** |
| `creation-mon-corps` | `#q` | « Pourquoi Allah nous a-t-Il donné l'ouïe, la vue et le cœur ? » (faux buts prêtés à Allah) | Situation : « C'est l'heure de dormir, mais tu veux encore jouer. Que fais-tu ? » | 04, 03 `pourquoi` → **11, 06 `situation`** |
| `creation-mon-corps` | `#r1` | « Complète : …la plus belle… » (« maison », « couleur » : le sens d'un verset complété par un mot faux) | Vrai : « Allah a créé l'homme dans la forme la plus parfaite, dit le Coran. » | 01 `complete` → **01 `vrai-faux`** |
| `coran-quraych` | `#q` | « Que demande Allah aux Qouraych… ? » (demandes prêtées à Allah) | 2 choix : « La sourate Quraych dit : « Qu’ils adorent donc le Seigneur de cette Maison (la Kaaba). » Est-ce vrai ? » (106:3 mot pour mot) | 07 `quoi` → **07 `vrai-faux`** |
| `sira-taif` | `#q` | « Qu'a répondu le Prophète ﷺ ? » (réponses qu'il n'a pas faites) | 2 choix : « L'ange des montagnes a proposé de punir les gens de Taïf. Le Prophète ﷺ a dit non : il a espéré que leurs enfants adorent Allah seul. Est-ce vrai ? » | 10 `quoi` → **10 `vrai-faux`** |
| `sira-taif` | `#r2`, retour | « …sont venus à Médine et sont devenus musulmans. » | « C'est vrai. Le Prophète ﷺ avait espéré le bien pour eux ! » (énoncé inchangé) | 11 `vrai-faux` (inchangé) |
| `arabe-soukoun-chadda` | `#r2` | « Dans مُحَمَّد (Mouhammad), le mim est doublé. » (ﷺ manquant) | « Dans مُحَمَّد (Mouhammad ﷺ), le mim est doublé. » | 10 `vrai-faux` (inchangé) |

Avant, toutes ces questions de leçon étaient des choix à trois réponses, sauf les vrai/faux indiqués. Elles gardent leur difficulté. Les trois écrites ici ont la difficulté 2 (Rahman `#r1`, Aïd `#r1`) ou restent la question de la leçon (Ramadan `#q`).

### Ajustements et textes écrits ici

- **`croire-rahman-rahim#r1`** : c'est la proposition de rechange des notes (« si le comité préfère la réécrire »). Elle a le même texte que b01 : b01 est donc à retirer, comme l'a décidé l'administrateur.
- **`pratique-ramadan#q`** : la situation (fait 06) est déjà prise par b06 (« C'est l'heure de l'iftar… que prends-tu en premier ? »). On a donc écrit un vrai/faux à deux choix, comme les livres au niveau 3. Le premier jet (« Le Prophète ﷺ rompait son jeûne avec des dattes. ») répétait b07 (ressemblance 0,64, même réponse « vrai ») : il a été réécrit avec « À l'iftar… commençait par ». Il n'a plus aucune paire au-dessus de 0,35.
- **`pratique-aid#r1`** : la situation (fait 05) est déjà prise par b05. On a donc écrit un vrai/faux. Le nombre impair est au comité (récit suspendu) : il n'est plus dans le retour. Les premiers jets répétaient b06 (« Le matin de l'Aïd al-Fitr, le Prophète ﷺ mangeait un nombre impair de dattes. ») à 0,45-0,63. « Pour la fête du Fitr… prenait des dattes… » descend sous 0,38.
- **`coran-an-nasr#q`** (règle des répétitions) : le texte des notes (« …de Le glorifier et de Lui demander pardon. Est-ce vrai ? ») répète b07 (« Glorifier Allah et Lui demander pardon, c'est aussi une façon de Le remercier. ») : ressemblance de l'énoncé 0,484, calculée par PostgreSQL (pg_trgm), et même réponse « vrai ». En effet, `verser_existant.py --maj` garde « vrai » pour une question à deux choix. Le calcul des notes comparait probablement « C'est vrai ». On reprend donc les mots de Hamidullah (110:3 : « célèbre la gloire de ton Seigneur et implore Son pardon ») : « …de célébrer Sa gloire et d'implorer Son pardon ». Plus aucune paire au-dessus de 0,38. Les retours ne changent pas.
- **`bon-caractere-colere#r1`** (règle des 15 mots) : le texte des notes fait 16 mots si ﷺ compte pour un mot (comme le test). « quand il est en colère » devient « dans la colère » (13 mots). Le sens est celui d'al-Bukhari 6114 (« عِنْدَ الْغَضَبِ »).
- **`sira-moqueries#q`** : les notes proposaient ce retour « si al-Bukhari 4838 n'est pas ajouté ». La relecture l'a pourtant mis parmi les « retours à corriger », et l'administrateur l'a approuvé. Il est donc appliqué, même si 4838 est maintenant dans les sources. « D'une belle façon » est une paraphrase, sans guillemets (Hamidullah : « d’une façon convenable »).

## 2. Histoires, situations et conseils aux parents

| Leçon | Avant | Après |
| --- | --- | --- |
| `sira-premiers-musulmans` (histoire) | « Puis **Zayd**, qui vivait aussi dans sa maison. » | « On raconte que **Zayd**, qui vivait aussi dans sa maison, a cru lui aussi. » |
| `sira-premiers-musulmans` (histoire) | « Abou Bakr a parlé de l'islam à ses amis, et plusieurs sont devenus musulmans. » | « On raconte qu'il a parlé de l'islam à ses amis : plusieurs ont cru. » |
| `arabe-soukoun-chadda` (histoire) | « Et dans **مُحَمَّد** (Mouhammad), le mim est doublé. » | « Et dans **مُحَمَّد** (Mouhammad ﷺ), le mim est doublé. » |
| `arabe-lettres-se-lient` (situation) | « {enfant}, Papa écrit بَيْت sur une feuille. … » | « {enfant}, Papa écrit جَبَل sur une feuille. … » (جَبَل est dans `mots.json` ; son ب est au milieu, ـبـ, sans soukoun) |
| `arabe-lettres-se-lient` (conseil) | « Écrivez بَيْت en grand. » | « Écrivez جَبَل en grand. » |
| `arabe-syllabes` (conseil) | « Ces trois verbes reviennent souvent dans le Coran. » | « كَتَبَ et ذَهَبَ reviennent souvent dans le Coran. » (le verbe جَلَسَ n'y est pas) |
| `croire-rahman-rahim` (conseil) | « As-Sa'di distingue les deux noms : ar-Rahman, … toute la création ; ar-Rahim, … réservée aux croyants. » | « Selon as-Sa'di, les deux noms disent une miséricorde immense, qui embrasse toute chose. » (c'est ce que dit le passage relu ; même correction dans la note de 1:1) |

Pour les premiers musulmans, Abou Bakr parmi les tout premiers reste dit sans formule, car c'est authentique (al-Bukhari 3660). La phrase « Et son ami fidèle, Abou Bakr. » ne change donc pas. Le nouveau « il » désigne Abou Bakr, nommé juste avant. L'histoire fait maintenant 104 mots (130 au plus). Dans le lot, les énoncés des faits 05 et 08 (`a_verifier`, sans question) prennent aussi « On raconte que… ».

## 3. Sources des leçons

| Leçon | Correction |
| --- | --- |
| `croire-rahman-rahim` | 1:1 : la distinction attribuée à as-Sa'di est remplacée (voir plus haut). Al-Bukhari 6000 : « Kitab al-Adab, livre 78 hadith 31 ». |
| `pratique-ramadan` | Abu Dawud 2356 : livre 14 hadith 44. Al-Bukhari 1904 : livre 30 hadith 14. Al-Bukhari 1960 : livre 30 hadith 67. |
| `coran-an-nasr` | « Muslim 484 d » → **484d** (Kitab as-Salat, livre 4 hadith 250). As-Sa'di sur 110:3 ajouté à la note (« فإن هذا من الشكر »). |
| `bon-caractere-colere` | Al-Bukhari 6114, 6115, 6116 : livre 78 hadiths 141, 142, 143. Abu Dawud 4782 : livre 43 hadith 10. |
| `sira-premiers-musulmans` | Al-Bukhari 3660 : livre 62 hadith 12. **Sources ajoutées :** al-Bukhari 3656 (« mon frère et mon compagnon », pour « son ami fidèle ») et Ibn al-Athir, *Usd al-Ghaba* (le consensus : Khadija a été la première à croire). |
| `coran-youssouf-pardonne` | Note de 12:58 : « en Égypte (« إلى مصر ») », selon as-Sa'di. |
| `pratique-aid` | Livres et numéros (Abu Dawud 1134 : livre 2 hadith 745 ; al-Bukhari 952, 953, 986 : livre 13, hadiths 4, 5, 35). Note de 953 : le nombre impair vient de la chaîne de Murajja ibn Raja', citée sans la relier (« وقال ») ; au comité. |
| `croire-paradis` | 56:25-26 : la traduction exacte de Hamidullah (« ni futilité ni **blasphème** »). 47:15 : la fin du verset n'est pas racontée aux enfants. Al-Bukhari 1896 : livre 30 hadith 6. Al-Bukhari 3244 : livre 59 hadith 55, et le sens de « hadith qudsi ». |
| `coran-al-fil` | « Ne pouvaient pas l'arrêter » : appuyé par as-Sa'di sur 105:1. Al-Bukhari **2731-2732**, Kitab ash-Shurut, livre 54 hadith 19. |
| `pratique-sadaqa` | At-Tirmidhi 1956 : « hasan gharib » selon at-Tirmidhi, « hasan » selon Dar as-Salam ; le jugement d'al-Albani est au comité. Livres et numéros : Muslim 2588, al-Bukhari 2989, at-Tirmidhi 1956. |
| `bon-caractere-pardonner` | « Numéro exact (4750 ?) à vérifier » → **Sahih al-Bukhari 4750** (Kitab at-Tafsir, livre 65 hadith 272). Numéro vérifié. Muslim 2588 : livre 45 hadith 90. |
| `sira-moqueries` | Notes de 15:95, 15:97-98 et 73:10 en traduction Hamidullah, mot pour mot. Al-Bukhari 3533 : livre 61 hadith 42, traduction de sens. **Source ajoutée :** al-Bukhari 4838 (livre 65 hadith 359 : « il ne repousse pas le mal par le mal, mais il excuse et pardonne »). |
| `coran-ayyoub` | **Source ajoutée :** an-Nisa 4:163 (Hamidullah : « … à Job … »). As-Sa'di sur 21:83 (longtemps, beaucoup perdu) et sur 38:42 (« une source ») dans les notes. Al-Bukhari **5641-5642** (une seule page ; livre 75 hadith 2). |
| `pratique-vendredi` | Muslim 854 → **854a** (livre 7 hadith 26). |
| `coran-al-masad` | Al-Bukhari 4971 : livre 65 hadith 493. Al-Bukhari 2753 : livre 55 hadith 16. Les paroles entre guillemets de la note de 4971 sont signalées comme des traductions de sens. |
| `bon-caractere-patience` | Al-Bukhari 1469 : livre 24 hadith 71. **Source ajoutée :** al-Anbiya 21:83-84 (« Le mal m’a touché. » ; as-Sa'di), pour « Ayyoub a patienté dans la maladie ». |
| `sira-taif` | Al-Bukhari 3231 : livre 59 hadith 42. Abu Dawud 3025 : livre 20 hadith 98. |
| `coran-quraych` | Note [1099] de Hamidullah ajoutée (« En hiver: vers le Yémen. En été: vers la Syrie. »). |
| `coran-moussa-pharaon` | 28:4 : « les Banou Israïl, selon as-Sa'di ». **Source ajoutée :** Ta-Ha 20:47 (Hamidullah : « Nous sommes tous deux, les Messagers de ton Seigneur. Envoie donc les Enfants d’Israël en notre compagnie… »). |
| `creation-mon-corps` | Al-Bukhari 1975 : livre 30 hadith 82. |

Toutes les citations de Hamidullah viennent de `assets/quran/cites/traduction_fr.json` ou de `traduction_fr/106.json`. Elles sont copiées telles quelles, apostrophes typographiques comprises. La nouvelle référence « Sourate Ta-Ha (20), verset 47 » a son texte arabe : `tools/versets_cites.py` a été relancé avec quran-json 3.1.2, et `versets.json` a une entrée de plus. Sa traduction sera ajoutée par `tools/sources_coran.py` sur GitHub Actions ; d'ici là, le test l'accepte. 4:163 et 21:83-84 étaient déjà relevés.

**Faits des lots mis à jour :**
- `coran-ayyoub` 02 (« Ayyoub était un prophète ») et `coran-moussa-pharaon` 03 (« Allah a envoyé Moussa… ») passent `verifie`, avec le passage Hamidullah. Leur source est maintenant dans la leçon. Ils n'ont toujours pas de question.
- `sira-moqueries` 12 passe `verifie`, avec al-Bukhari 4838, mais n'a pas de question.
- `arabe-soukoun-chadda` 10 : le passage cité prend ﷺ.
- `sira-premiers-musulmans` 05 et 08 : « On raconte que… ».
- `bon-caractere-patience` 08 reste `a_verifier`. La source est ajoutée, mais as-Sa'di sur 38:41 n'a toujours pas été relu.

**Non appliqué, car c'est au comité** (la relecture le classe ainsi) : « a commencé à descendre » (Ramadan) ; « la victoire » ou « le secours » (an-Nasr) ; « jaloux », « ont eu honte », « des années plus tard » (Youssouf) ; « le jour le plus dur de sa vie » et « très triste » (Taïf) ; « une pierre » (sadaqa) ; « avant la naissance » (al-Fil) ; la mer « ouverte en deux » et « 10 mouharram » (Moussa) ; la forme du soukoun dans le mushaf ; « pour voir le ciel » et l'amana (mon corps) ; la mission de Quraych (« avant de manger ») ; « tous les gens de La Mecque » (al-Masad) ; « un amour plein de douceur » (Rahman) ; la typographie des citations (« m'a », « l'avons », « Qu'Allah »).

## 4. Voix et vidéos à refaire

| Fichier | Changement (« ecrit » et « dit ») | À refaire |
| --- | --- | --- |
| `tools/voix/croire-rahman-rahim.json` | réplique 12 (question) | voix 12 ; carte (`v_fleurs_1.py`, `plan_rahman`, plan 07) → `python3 v_famille_auto.py v_fleurs_1 croire-rahman-rahim render` |
| `tools/voix/pratique-ramadan.json` | réplique 15 (question) | voix 15 ; carte (`plan_ramadan`, plan 08) → `python3 v_famille_auto.py v_fleurs_1 pratique-ramadan render` |
| `tools/voix/coran-an-nasr.json` | réplique 12 (question ; la vidéo posait « Quand Allah donne la victoire, que faut-il faire ? ») | voix 12 ; carte (`plan_nasr`, plan 06) → `python3 v_famille_auto.py v_fleurs_1 coran-an-nasr render` |
| `tools/voix/sira-premiers-musulmans.json` | répliques 06 et 08 (« On raconte que… ») | voix 06, 08 ; sous-titres et durées des plans 03 et 04 → `python3 v_famille_auto.py v_fleurs_1 sira-premiers-musulmans render` |
| `tools/voix/coran-youssouf-pardonne.json` | réplique 15 (question) | voix 15 ; carte (`v_fleurs_2.py`, `plan_youssouf`, plan 07) → `python3 v_famille_auto.py v_fleurs_2 coran-youssouf-pardonne render` |
| `tools/voix/croire-paradis.json` | réplique 14 (question ; la vidéo posait « Qui a déjà vu les merveilles du Paradis ? ») | voix 14 ; carte (`plan_paradis`, plan 06) → `python3 v_famille_auto.py v_fleurs_2 croire-paradis render` |
| `tools/voix/pratique-sadaqa.json` | réplique 14 (question) | voix 14 ; carte (`v_fleurs_3.py`, `plan_sadaqa`, plan 06) → `python3 v_famille_auto.py v_fleurs_3 pratique-sadaqa render` |
| `tools/voix/sira-taif.json` | réplique 14 (question ; carte de cinq lignes) | voix 14 ; carte (`v_fleurs_4.py`, `plan_taif`, plan 06) → `python3 v_famille_auto.py v_fleurs_4 sira-taif render` |
| `tools/voix/coran-quraych.json` | réplique 12 (question ; dans « dit », le verset sans guillemets ni parenthèses) | voix 12 ; carte (`plan_quraych`, plan 06, quatre lignes) → `python3 v_famille_auto.py v_fleurs_4 coran-quraych render` |
| `tools/voix/coran-moussa-pharaon.json` | réplique 16 (question) | voix 16 ; carte (`plan_moussa`, plan 07) → `python3 v_famille_auto.py v_fleurs_4 coran-moussa-pharaon render` |
| `tools/voix/creation-mon-corps.json` | réplique 13 (question) | voix 13 ; carte (`plan_corps`, plan 07) → `python3 v_famille_auto.py v_fleurs_4 creation-mon-corps render` |
| `tools/voix/arabe-soukoun-chadda.json` | réplique 09 (« Mouhammad ﷺ » ; « dit » prend l'enregistrement `muhammad_saw`) | voix 09 ; sous-titres, et l'étiquette « Mouhammad ﷺ » sous مُحَمَّد (`plan_soukoun`, plan 06) → `python3 v_famille_auto.py v_fleurs_4 arabe-soukoun-chadda render` |
| `tools/voix/arabe-lettres-se-lient.json` | réplique 01 (جَبَل ; « dit » : nouvel enregistrement `jabal`, secours « djabal », ajouté à `enregistrements/LISEZMOI.md`) | voix 01 ; جَبَل au lieu de بَيْت dans `v_arabe_compter.py` (plans 01_feuille, 02_mains : les lettres ج ب ل se rejoignent, 07_retenir) → `python3 v_famille_auto.py v_arabe_compter arabe-lettres-se-lient render` |
| Petites voix des questions (`tools/voix/questions.py`) | `#q` du Rahman, du Ramadan, d'an-Nasr, du Paradis, de Youssouf, de la sadaqa, de Moussa, de mon corps, de Quraych, de Taïf ; un retour de `#q` des premiers musulmans et des moqueries ; `#r1` du Rahman, de la colère, de Youssouf, de l'Aïd, de la sadaqa, des moqueries (un choix), d'Ayyoub, de Moussa, de mon corps ; `#r2` d'an-Nasr, de Youssouf, de l'Aïd, de la sadaqa, de Taïf (retour), du soukoun | relancer `questions.py` (il ne refait que les textes changés) |

Il y a donc **14 vidéos** à refaire. Les cartes ont été changées dans les scripts d'origine : aucune de ces leçons n'est dans `NEW_Q` de `v_famille_auto.py`. Les scripts compilent (`py_compile`). Les cartes de Taïf, de Quraych et d'an-Nasr ont été dessinées à part : le texte tient dans l'image. Aucune vidéo n'a été rendue ici.

Documents qui citent encore l'ancien texte (ce n'est pas l'appli) : les storyboards `croire-rahman-rahim`, `pratique-ramadan`, `coran-an-nasr`, `coran-youssouf-pardonne`, `croire-paradis`, `pratique-sadaqa`, `sira-taif`, `coran-quraych`, `coran-moussa-pharaon`, `creation-mon-corps` (carte de question), `arabe-lettres-se-lient` (بَيْت) ; `docs/arabe/revue-arabe-lettres-se-lient.md` ; les fiches de vérification `sira-premiers-musulmans`, `arabe-soukoun-chadda`, `pratique-sadaqa` et `creation-mon-corps`.

Les fiches `docs/relecture/` ont été remises à jour par `python3 tools/fiches.py`.

**Base** : `python3 tools/banque/verser_existant.py --maj <nom>` pour les questions des leçons (les anciens `#q`/`#r` passent « refusee »). Puis `verser_lot.py` pour les 13 lots dont le `rattacher` a changé (croire-rahman-rahim, pratique-ramadan, coran-an-nasr, bon-caractere-colere, coran-youssouf-pardonne, pratique-aid, croire-paradis, pratique-sadaqa, coran-ayyoub, coran-moussa-pharaon, creation-mon-corps, coran-quraych, sira-taif), et pour les 3 lots dont seuls des faits ont changé (arabe-soukoun-chadda, sira-premiers-musulmans, sira-moqueries). `croire-rahman-rahim#b01` passe « refusee ».

## 5. Contrôles

- **JSON** : les 23 leçons, les lots touchés et les scripts de voix sont valides. Chaque fichier garde son format (indentation 2 ou 1, aller-retour identique). Chaque question a un seul choix correct.
- **Phrases** : on a compté de deux façons, comme le test (ﷺ compte pour un mot) et avec les élisions comptées pour deux. Toutes les phrases nouvelles ou changées font 15 mots au plus. Quatre phrases anciennes, non touchées, font 16 ou 17 au second comptage : dans les histoires du Rahman (« Chaque fois que tu dis Bismillah… »), du Ramadan (« De l'aube jusqu'au coucher du soleil… »), des premiers musulmans (« Après Hira… ») et de mon corps (« Dans le Coran, Allah dit… »).
- **Répétitions** : même calcul que la base (pg_trgm et `normaliser`, refait dans PostgreSQL ; énoncé ≥ 0,45 **et** réponse ≥ 0,5). Une question de leçon à deux choix compte avec la réponse « vrai ». On a comparé avec toutes les questions b des lots, le pilote, toutes les `#q`/`#r` des leçons et `assets/arabe/questions.json`. Seule paire trouvée : `croire-rahman-rahim#r1` ~ b01, à retirer. `sira-moqueries#r1` a le même énoncé que `sira-naissance#b07`, mais cette question a été retirée au niveau 1. Les plus proches sous le seuil : Paradis `#q` ~ b07 (0,41), sadaqa `#r2` ~ `bon-caractere-partager#b08` (0,40), Youssouf `#r2` ~ b04 (0,39).
- **Clés (fait principal, type)** : elles sont uniques dans les 13 lots touchés, sauf pour b01, à retirer. Tous les faits cités dans les `rattacher` changés existent et sont `verifie`.
- **Mauvaises réponses** : aucune ne commence par « D'après » ou « Selon » dans les 23 leçons. Il ne reste aucun vrai/faux « faux » sur Allah, le Prophète ﷺ, un prophète ou le Coran. Les trois vrai/faux « faux » qui restent portent sur un détail neutre : le nombre des premiers musulmans, le point de ب, et les gens de La Mecque face à l'armée (al-Fil `#r2`). Aucune mauvaise réponse ne prête plus au Prophète ﷺ un geste qu'il n'a pas fait : la soupe, le pain et les olives sont partis.
- `flutter test` n'a pas été lancé : Flutter n'est pas installé ici.
