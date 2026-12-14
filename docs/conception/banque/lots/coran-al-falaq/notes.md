# Banque, étape 5 : lot « Al-Falaq » (`coran-al-falaq`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 2 (pousse). Fichiers : `faits.json` (14 faits, tous `verifie`), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Falaq (113), versets 1-5 | Arabe et Hamidullah copiés par script (`versets.json`, `traduction_fr.json`) | 1 : « Dis: "Je cherche protection auprès du Seigneur de l'aube naissante, » ; 2 : « contre le mal des êtres qu'Il a créés, » ; 3 : « contre le mal de l'obscurité quand elle s'approfondit, » |
| As-Sa'di sur 113:1 et 113:2 | [113:1](https://quran.com/en/113:1/tafsirs/ar-tafseer-al-saddi) : « فالق الحب والنوى، وفالق الإصباح » ; [113:2](https://quran.com/en/113:2/tafsirs/ar-tafseer-al-saddi) : « وهذا يشمل جميع ما خلق الله » | Appuie « le Seigneur de l'aube fait venir la lumière du matin » (fait 03) et « contre tout mal » (histoire) |
| Hadith de 'Uqba ibn 'Amir | [sunnah.com/muslim:814a](https://sunnah.com/muslim:814a) : livre 6 hadith 319. « أَلَمْ تَرَ آيَاتٍ أُنْزِلَتِ اللَّيْلَةَ لَمْ يُرَ مِثْلُهُنَّ قَطُّ », puis les deux sourates nommées | **Numéro : 814a** (la leçon dit « 814 à vérifier ») |

## Références de la leçon à corriger

1. « Sahih Muslim, hadith de 'Uqba ibn 'Amir … Numéro (814) à vérifier » → **Sahih Muslim 814a** (sunnah.com).
2. Note de la source hadith : la citation entre guillemets (« N'as-tu pas vu des versets… ») est une traduction de l'agent, pas une traduction fixée : la mettre au discours indirect ou la faire valider par le comité.

## Questions existantes à réécrire

- **`#r1`** (« Dans al-Falaq, contre quoi demande-t-on la protection d'Allah ? ») : les mauvaises réponses « la grosse chaleur de l'été » et « le grand froid de l'hiver » sont **à moitié vraies** : le verset 2 demande protection « contre le mal des êtres qu'Il a créés », qui « englobe tout ce qu'Allah a créé » (as-Sa'di). Le retour de la bonne réponse ajoute aussi « celui qui est jaloux » (verset 5, à ne pas détailler). Une forme à choix sûre n'existe pas (toute mauvaise réponse est soit un mal créé, soit absurde). Réécriture proposée :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "La nuit devient très noire. Avec al-Falaq, on demande à Allah de nous protéger de son mal.",
  "vrai": true,
  "feedback": "C'est vrai ! Et le Seigneur de l'aube fait venir la lumière du matin."
}
```
  Fait 05. Type à passer de `quoi` à `vrai-faux` dans `rattacher` si la réécriture est acceptée (clé libre). Aucune répétition calculée (la plus proche, b02, reste sous le seuil).
- `#q` : conforme (le retour « Tu peux appeler un grand, bien sûr » est repris comme fait 13). `#r2` : conforme (Muslim 814a : « des versets descendus cette nuit », les deux sourates).

## Choix faits pour les faits

- 14 faits : 5 versets ; Seigneur de l'aube (v. 1) ; Allah fait venir la lumière du matin (as-Sa'di) ; al-falaq = l'aube ; la nuit très noire (v. 3, **sensible**, seulement `#r1`) ; trois faits de 814a ('Uqba, « jamais vu de pareils », al-Falaq et an-Nas) ; tawakkul ; 5 faits de conduite (couloir, doudou, réveil la nuit, appeler un grand, réciter le soir).
- **Rien qui fait peur** : les versets 4 (celles qui soufflent sur les nœuds) et 5 (l'envieux) ne sont ni des faits ni des questions ; `ne_dit_pas` le rappelle partout. Ce qu'as-Sa'di dit de la nuit (ce qui s'y répand) n'est pas repris. La peur n'est jamais présentée comme une faute (fait 13).
- Le fait « appeler un grand » empêche aussi d'utiliser « j'appelle un parent » comme mauvaise réponse dans les situations.

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b02 | b03, b11 | b06, b10 | 5 (45 %) |
| sens | | b04, b07 | | 2 |
| situation | b08 | b09 | | 2 |
| combien | b01 | | | 1 |
| qui | | b05 | | 1 |
| **Total** | **3** | **6** | **2** | **11** |

- Les 5 vrai/faux sont « vrai ». Rattachées : `#q` → 10, 02 (`situation`) ; `#r1` → 05 (`quoi`) ; `#r2` → 08, 06 (`vrai-faux`).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Auprès de qui cherche-t-on protection ? » (choix) | Mauvaises réponses = autre protecteur qu'Allah. |
| « Que fait venir le Seigneur de l'aube ? » (choix) | Toute mauvaise réponse serait fausse sur Allah ou à moitié vraie (la pluie…). Remplacée par le vrai/faux b03. |
| « Dans al-Falaq, contre quoi… ? » sous une autre forme | Même fait que `#r1`, et mauvaises réponses à moitié vraies (voir plus haut). |
| Vrai/faux « contre tout mal » (fait du verset 2) | Très proche de b02 (énoncé 0,42, même réponse « vrai ») : deux vrai/faux presque pareils dans la même leçon. Le fait reste, pour `#r1`. |
| Tout sur les versets 4 et 5 | Sorcellerie et envie : peur, consigne. |
| « Al-Falaq et an-Nas sont les meilleures sourates » | Le hadith dit « jamais vu de pareils », pas « les meilleures ». |
| Mauvaise réponse « Le matin », « Le soleil » (b04) | À moitié vraies pour al-falaq. |
| Mauvaise réponse « Demander la protection d'Allah » (b07, tawakkul) | Trop proche : défendable. |

## Questions dont je doute

1. **b05** (qui, 'Uqba) : les mauvaises réponses (Abou Bakr, Bilal, Ali, Zayd, Anas) ne sont pas encore toutes connues au niveau 2 ; le retour donne une piste (« son nom commence par 'U »). Difficulté 2.
2. **b08, b09** (doudou, réveil) : les mauvaises réponses évitent tout ce qui est juste (appeler un grand, allumer une petite lumière) ; à relire par l'administrateur.
3. **b10** : deux affirmations vraies dans un vrai/faux ; gardé pour dire que la peur se respecte.
4. Ressemblance sous le seuil : b02 / `coran-an-nas#b03` (énoncé 0,43, « vrai »).

## Vérification par script

Même script que `coran-an-nas` (`/tmp/lot2/verifier.py`) : tout passe ; aucune répétition avec la banque, les autres lots (y compris ceux du niveau 2 en cours) ni les réécritures proposées. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#r1` : mauvaises réponses à moitié vraies (verset 2) ; réécriture en vrai/faux ci-dessus.
- [ ] Fait 03 et b03 : « Le Seigneur de l'aube fait venir la lumière du matin », d'après « فالق الإصباح » (as-Sa'di).
- [ ] Fait 04 : al-falaq = « l'aube » (sens retenu par la leçon et Hamidullah ; as-Sa'di donne aussi la graine qui se fend).
- [ ] L'histoire nomme « le mal de celui qui est jaloux » : le comité dit si cette mention reste au niveau 2 (aucune question dessus).
- [ ] Traductions de sens (814a, as-Sa'di) écrites par l'agent ; exception aux 25 % (vrai/faux).
