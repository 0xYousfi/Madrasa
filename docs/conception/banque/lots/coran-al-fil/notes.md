# Banque, étape 5 : lot « Al-Fil » (`coran-al-fil`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4 (arbre en fleurs). Fichiers : `faits.json` (13 faits : 12 `verifie`, 1 `a_verifier`), `questions.json` (8 questions de révision, b01 à b08 ; `#q`, `#r1`, `#r2` rattachées).*

## Rien qui fait peur

Consigne : pas de destruction détaillée, pas de châtiment questionné. Le verset 5 (« Et Il les a rendus semblables à une paille mâchée ») n'est ni cité ni questionné ; le commentaire d'as-Sa'di sur 105:4 (ce que les pierres ont fait à l'armée) non plus. Aucune nouvelle question sur les pierres : seule la révision existante `#r1` en parle (fait 08, marqué `sensible`). Les questions portent sur la protection d'Allah, les oiseaux, la ruse rendue vaine et le nom de la sourate.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Fil (105), versets 1-5 | Arabe (`assets/quran/105.json`) et Hamidullah (`cites/traduction_fr.json`) copiés par script | 1 : « N’as-tu pas vu comment ton Seigneur a agi envers les gens de l’Eléphant [1096]. » ; 2 : « N’a-t-Il pas rendu leur ruse complètement vaine ? » ; 3 : « et envoyé sur eux des oiseaux par volées. » ; 4 : « qui leur lançaient des pierres d’argile ? » |
| As-Sa'di sur 105:1 | [quran.com](https://quran.com/en/105:1/tafsirs/ar-tafseer-al-saddi) : « من الحبشة واليمن » ; « كادوا بيته الحرام وأرادوا إخرابه » ; « واستصحبوا معهم الفيلة لهدمه » ; « خرج أهل مكة من مكة خوفًا على أنفسهم منهم » | Appuie le Yémen, la Kaaba visée, les éléphants, et « les gens de La Mecque ne pouvaient pas l'arrêter » (ils ont quitté la ville). Abraha n'est pas nommé dans ce passage |
| As-Sa'di sur 105:3 | [quran.com](https://quran.com/en/105:3/tafsirs/ar-tafseer-al-saddi) : « أبابيل أي: متفرقة » | « Par groupes » |
| Sahih al-Bukhari 2731 | [sunnah.com/bukhari:2731](https://sunnah.com/bukhari:2731) : Kitab ash-Shurut, livre 54 hadith 19 (2731-2732), al-Miswar ibn Makhrama et Marwan : « وَلَكِنْ حَبَسَهَا حَابِسُ الْفِيلِ » | Exact (conseil aux parents) |
| Ibn Hicham | Non relu | « Avant la naissance du Prophète ﷺ » reste au comité (fait 05) |

## Références de la leçon à corriger

1. Note de la source Sira : « Les gens de La Mecque ne pouvaient pas l'arrêter » est appuyé par **as-Sa'di sur 105:1** (« خرج أهل مكة من مكة خوفًا على أنفسهم منهم ») : l'ajouter, ce qui règle le point « à confirmer comme cadre » (recette `recits-sira.md` n° 16).
2. **« Avant la naissance du Prophète ﷺ »** : at-Tirmidhi 3619 (déjà cité dans `sira-naissance`) dit « né l'année de l'éléphant », pas « avant ». L'ordre vient d'Ibn Ishaq. Au comité : garder, ou écrire « L'année de la naissance du Prophète ﷺ… ». Fait 05 `a_verifier`, sans question.
3. Al-Bukhari 2731 : préciser « Kitab ash-Shurut, livre 54 hadith 19 (2731-2732) ».
4. « Pierres d'argile durcie » (histoire) : Hamidullah dit « pierres d’argile ». C'est une paraphrase, sans guillemets : conforme, à laisser au comité.

## Questions existantes

- `#q` → fait 07 (`quoi`) : conforme (des choses, pas des paroles).
- `#r1` → fait 08 (`quoi`) : conforme au texte (105:4), mais c'est la seule question qui touche à l'arme du châtiment. Le retour reste sur « le plan de l'armée a échoué ». **À signaler au comité**, pas de réécriture proposée.
- `#r2` → fait 06 (`vrai-faux`, « faux ») : porte sur les gens de La Mecque, pas sur Allah ni le Coran ; appuyé par as-Sa'di. Conforme.

## Questions (8)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b05 | b03 | b06, b08 | 4 (50 %) |
| sens | b01 | | | 1 |
| qui | b04 | | | 1 |
| ou-quand | | b02 | | 1 |
| situation | | b07 | | 1 |
| **Total** | **3** | **3** | **2** | **8** |

- Les 4 vrai/faux sont « vrai ». b06 cite le verset 2 mot pour mot (Hamidullah). b04 (« Qui a protégé la Kaaba ? » → Allah) : aucune mauvaise réponse ne dit une chose fausse sur Allah.
- b02 : aucune mauvaise réponse « Abyssinie » (as-Sa'di : « d'Abyssinie et du Yémen »).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « La sourate al-Fil a cinq versets » (vrai/faux) | Répète `coran-al-ikhlas#b01` (énoncé 0,50, « vrai »). En « combien », même réponse que la question « combien » d'al-Falaq. |
| « Al-Fil veut dire l'éléphant » (vrai/faux) | Même idée que `arabe-lettres-ayn-ghayn-fa-qaf#b15` ; b01 en « sens ». |
| Tout sur ce qui est arrivé à l'armée (105:4-5) | Peur ; consigne. |
| « Quand l'armée est-elle venue ? » | Fait 05 `a_verifier` ; déjà dans `sira-naissance`. |
| « Qui était le chef ? » (Abraha), « Avec quels animaux ? » | Nom absent de l'histoire ; réponse évidente par le nom de la sourate. |
| Al-Hudaybiya et la chamelle (2731) | Conseil aux parents ; nouvel épisode. |
| Complète « Il est plus fort que… » | Mauvaises réponses vraies (« Allah est plus fort que les éléphants »). |

## Questions dont je doute

1. **b04** (qui) : facile ; les mauvaises réponses (un roi, les marchands, les bergers) sont inventées mais jamais vraies.
2. **b08** : « plus fort que la plus grande armée » reformule la phrase à retenir ; même idée que b07 (situation), autre forme.
3. **b03** : « détruire la Kaaba » est dans l'histoire ; rien n'est détaillé.

## Vérification par script

`/tmp/n4lots/verifier.py` : tout passe. Aucune répétition avec la banque, les lots (niveaux 1 à 4), le pilote, les révisions des leçons, l'arabe ni les réécritures proposées. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Fait 05 : « avant la naissance » ou « l'année de la naissance » du Prophète ﷺ.
- [ ] Ajouter as-Sa'di sur 105:1 pour « ne pouvaient pas l'arrêter » (`#r2`).
- [ ] `#r1` (les pierres d'argile) : seule question liée au châtiment ; la garder ?
- [ ] Traductions de sens d'as-Sa'di et de 2731 écrites par l'agent ; exception aux 25 %.
