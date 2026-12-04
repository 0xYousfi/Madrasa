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
