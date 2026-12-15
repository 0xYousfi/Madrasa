# Banque, étape 5 : lot « An-Nasr » (`coran-an-nasr`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4 (arbre en fleurs). Fichiers : `faits.json` (13 faits, tous `verifie`), `questions.json` (9 questions de révision, b01 à b09 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| An-Nasr (110), versets 1-3 | Arabe (`assets/quran/110.json`) et Hamidullah (`cites/traduction_fr.json`) copiés par script | 1 : « Lorsque vient le secours d’Allah ainsi que la victoire, » ; 2 : « et que tu vois les gens entrer en foule dans la religion d’Allah, » ; 3 : « alors, par la louange, célèbre la gloire de ton Seigneur et implore Son pardon. Car c’est Lui le grand Accueillant au repentir. » |
| Sahih Muslim 484d ('Aïcha) | [sunnah.com/muslim:484d](https://sunnah.com/muslim:484d) : Kitab as-Salat, livre 4 hadith 250 (USC-MSA 4/984). « يُكْثِرُ مِنْ قَوْلِ سُبْحَانَ اللَّهِ وَبِحَمْدِهِ أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ » ; « خَبَّرَنِي رَبِّي أَنِّي سَأَرَى عَلاَمَةً » ; « إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ » … « فَتْحُ مَكَّةَ » | Exact. Écrire **484d** (sans espace) |
| As-Sa'di sur 110:1, 110:2, 110:3 | [110:1](https://quran.com/en/110:1/tafsirs/ar-tafseer-al-saddi) : « بنصر الله لرسوله، وفتحه مكة » ; [110:2](https://quran.com/en/110:2/tafsirs/ar-tafseer-al-saddi) : « أفواجًا » ; [110:3](https://quran.com/en/110:3/tafsirs/ar-tafseer-al-saddi) : « فأمر رسوله أن يشكر ربه على ذلك، ويسبح بحمده ويستغفره » ; « فإن هذا من الشكر » ; « أن أجل رسول الله ﷺ قد قرب ودنا » | Appuie « remercier Allah » (valeur chukr). La fin de la vie du Prophète ﷺ n'est pas racontée : jamais questionnée |

## Références de la leçon à corriger

1. « Sahih Muslim 484 d » → **Sahih Muslim 484d** (sunnah.com ; Kitab as-Salat, livre 4 hadith 250).
2. Ajouter **as-Sa'di sur 110:3** dans la note coran : glorifier et demander pardon, c'est remercier (« فإن هذا من الشكر »). C'est la base de la valeur (chukr) et du fait 11.
3. **« Son nom veut dire : la victoire »** : Hamidullah traduit نَصۡر par « le secours » (« le secours d’Allah ») et الفتح par « la victoire ». Le nom peut se dire « la victoire » (l'aide qui fait vaincre ; as-Sa'di : « بنصر الله لرسوله »), mais l'histoire et `#r1` s'écartent ici des mots de la traduction officielle. Au comité : garder « la victoire », ou écrire « le secours, la victoire ». Aucune nouvelle question ne porte sur ce choix.

## Questions existantes à réécrire

- **`#q`** (« Quand la victoire arrive, que fait le Prophète ﷺ ? ») : les retours des mauvaises réponses (« La fête, ce n'est pas ce que dit la sourate ») montrent que la question demande **ce que la sourate commande**. « Il fait une grande fête » et « Il se repose après l'effort » prêtent donc à la sourate (à Allah) une demande qu'elle ne fait pas : même cas que `coran-al-kawthar#r1`, réécrit au niveau 3. Réécriture proposée, en vrai/faux à deux choix (modèle accepté : `croire-les-livres#q`) :

```json
{
  "prompt": "Dans an-Nasr, Allah demande au Prophète ﷺ de Le glorifier et de Lui demander pardon. Est-ce vrai ?",
  "choices": [
    {
      "text": "C'est vrai",
      "correct": true,
      "feedback": "Oui ! Le glorifier, Le louer, Lui demander pardon : c'est ainsi qu'on remercie."
    },
    {
      "text": "C'est faux",
      "correct": false,
      "feedback": "Souviens-toi du dernier verset : que doit faire le Prophète ﷺ quand la victoire arrive ?"
    }
  ]
}
```
  Fait 05. Type à passer de `quoi` à **`vrai-faux`** dans `rattacher` si la réécriture est acceptée ; la clé (05, vrai-faux) est libre (aucune question b ne la prend). Aucune répétition calculée.
- **`#r2`** (vrai/faux **faux** « Quand la victoire arrive, les gens entrent dans l'islam un par un, très lentement. ») : phrase fausse sur ce que dit la sourate (règle : plus de vrai/faux « faux » sur le Coran ; cas Youssouf `#r2` et al-Kafirun `#r2` au niveau 3). Réécriture proposée :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "La sourate an-Nasr annonce que les gens entrent en foule dans la religion d'Allah.",
  "vrai": true,
  "feedback": "C'est vrai : les gens entrent dans l'islam en foule !"
}
```
  Clé inchangée (04, vrai-faux). Aucune répétition calculée.
- `#r1` → fait 02 (`sens`) : conforme, sous réserve du point 3 ci-dessus. Dans la base, `#q` était typée `ou-quand` : corrigé en `quoi` dans `rattacher`.

## Choix faits pour les faits

- 13 faits : les trois versets (fait 01 : nombre ; 03 : verset 1 ; 04 : verset 2 ; 05 et 06 : verset 3) ; le nom (02) ; deux faits de Muslim 484d (l'invocation, le signe annoncé) ; le sens des deux formules (traductions du conseil aux parents) ; as-Sa'di (remercier) ; deux faits de conduite (la phrase à retenir, la course).
- Fait 08 (le signe annoncé) : vérifié, mais **aucune question** : l'histoire ne le raconte pas à l'enfant ; il appuie le « alors » de l'histoire.
- **Non retenus** : la conquête de La Mecque (Muslim 484d, as-Sa'di : niveau 5) ; la fin de la vie du Prophète ﷺ (Ibn 'Abbas, as-Sa'di) ; « la plus petite sourate ».

## Questions (9)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01 | b02, b03 | b07, b09 | 5 (55 %) |
| sens | | b04 | b05 | 2 |
| situation | b06 | | | 1 |
| complete | b08 | | | 1 |
| **Total** | **3** | **3** | **3** | **9** |

- Les 5 vrai/faux sont « vrai ». b02 et b09 citent Hamidullah mot pour mot (b02 coupe le verset 1 par « … », comme al-Fatiha 1:6 au niveau 1). Aucune question « compléter » un verset : b08 complète la **phrase à retenir**.
- Plus de 25 % de vrai/faux : exception acceptée pour le Coran (niveaux 1 à 3).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Combien de versets a an-Nasr ? » (combien) | Répète `coran-al-kawthar#b01` (même énoncé, réponse « Trois ») ; b01 le dit en vrai/faux. |
| « Comment les gens entrent-ils dans la religion d'Allah ? » (quoi) | Mauvaises réponses = ce que la sourate ne dit pas (cas de l'ancien `#r2`). |
| « Que demande Allah au Prophète ﷺ dans an-Nasr ? » (quoi) | Demandes fausses prêtées à Allah (cas `#q`). |
| « Qui disait souvent Subhan Allahi wa bihamdihi… ? » (qui) | Les compagnons le disaient aussi : mauvaises réponses à moitié vraies. b03 en vrai/faux. |
| La conquête de La Mecque, la fin de la vie du Prophète ﷺ | Pas dans la leçon ; lourd pour 6-7 ans. |
| Tout vrai/faux « faux » sur la sourate | Règle du 14 décembre. |

## Questions dont je doute

1. **b04, b05** (sens) : les mauvaises réponses sont d'autres formules vraies (Bismillah, in cha Allah…) ; chacune a un sens différent, donc jamais à moitié vraie. Les traductions sont celles du conseil aux parents, à fixer par le comité.
2. **b09** : « Lui » = Allah ; le retour le dit. Ressemblance sous le seuil avec `coran-adam#b07` (énoncé 0,40, réponse « vrai »).
3. **b07** : vient d'as-Sa'di, pas de l'histoire ; il donne la raison de la valeur (chukr). Difficulté 3.

## Vérification par script

`/tmp/n4lots/verifier.py` (calcul de `/tmp/l3work/verifier.py`, types du niveau 4, `niveau_min` 4, contrôles en plus : rien d'Ibn Ishaq retiré, aucune mauvaise réponse qui commence par « D'après / Selon / Allah / le Prophète », aucun vrai/faux « faux » sur Allah, le Prophète ﷺ ou le Coran) : tout passe. Comparé avec toutes les questions b des lots (niveaux 1 à 4 déjà écrits, y compris les lots du niveau 4 écrits en même temps), le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées (`/tmp/n4lots/reecritures.json`) : aucune répétition. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#q` et `#r2` : réécritures ci-dessus (demandes prêtées à la sourate ; vrai/faux « faux » sur le Coran).
- [ ] Le nom « an-Nasr = la victoire » face à Hamidullah (« le secours ») : histoire et `#r1`.
- [ ] Numéro **Muslim 484d** ; ajouter as-Sa'di sur 110:3 aux sources.
- [ ] Traductions de sens (484d, as-Sa'di, les deux formules) écrites par l'agent ; exception aux 25 %.
