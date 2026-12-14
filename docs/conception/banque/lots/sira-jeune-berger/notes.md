# Banque, étape 5 : lot « Le jeune berger » (`sira-jeune-berger`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 2 (pousse). Fichiers : `faits.json` (11 faits, tous `verifie`), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées).*

## La règle du 14 décembre appliquée

« On raconte que, tout petit, chez Halima, il sortait avec son frère de lait. Ils gardaient les agneaux, derrière les tentes. » : même chaîne que le récit de Halima, et Ahmad 17648 jugé faible. **Aucun fait, aucune question** sur les agneaux, les tentes, le frère de lait ; chaque `ne_dit_pas` le rappelle. Tout le reste de l'histoire vient de Sahih al-Bukhari 2262.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Abu Hurayra, les prophètes et les moutons | [sunnah.com/bukhari:2262](https://sunnah.com/bukhari:2262) (Kitab al-Ijara, livre 37 hadith 3) : « مَا بَعَثَ اللَّهُ نَبِيًّا إِلاَّ رَعَى الْغَنَمَ » ; « نَعَمْ كُنْتُ أَرْعَاهَا عَلَى قَرَارِيطَ لأَهْلِ مَكَّةَ » | Exact, numéro déjà juste dans la leçon |
| Le sens de « قراريط » | [HadeethEnc](https://hadeethenc.com/ar/browse/hadith/6219) : « مقابل جزء من الدراهم والدنانير » (une petite somme d'argent) | Sens de la leçon (« quelques pièces ») confirmé par ce commentaire. Un avis en fait un lieu près de La Mecque (Ibrahim al-Harbi, rapporté dans *Fath al-Bari*) : non relu, au comité |

## Références de la leçon à corriger

1. Histoire : « Sais-tu quel a été le **premier** travail du Prophète ﷺ ? » : « premier » n'est dans aucune source (al-Bukhari 2262 ne dit pas l'âge ; le récit de Halima est faible). Proposition : « Sais-tu quel travail a fait le Prophète ﷺ, jeune ? » (au comité et à l'agent Scénario).
2. Retour de `#q` « Il construisait des maisons » : la réponse est juste comme mauvaise réponse (ce n'était pas son travail), mais il a porté des pierres pour la Kaaba (autre leçon, `sira-05-pierre-noire`). Rien à changer ; à garder en tête.

## Questions existantes à réécrire

- **`#r2`** (« Selon le Prophète ﷺ, aucun autre prophète n'a gardé de moutons. » — faux) : un vrai/faux « faux » qui prête au Prophète ﷺ un enseignement qu'il n'a pas donné, et qui commence par « Selon le Prophète ﷺ » (décisions du 14 décembre). Réécriture proposée :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "Le Prophète ﷺ a dit que tous les prophètes envoyés par Allah ont gardé des moutons.",
  "vrai": true,
  "feedback": "C'est vrai ! Et lui aussi a gardé des moutons, à La Mecque."
}
```
  Fait 03 (clé `vrai-faux` réservée pour elle : aucune question b ne la prend). Ressemblance avec b01 sous le seuil (énoncé 0,44, « vrai »).
- `#q` → fait 01 (`quoi`) ; `#r1` → fait 02 (`quoi`) : conformes.

## Choix faits pour les faits

- 11 faits : cinq faits d'al-Bukhari 2262 (il gardait les moutons des gens de La Mecque ; quelques pièces ; tous les prophètes ; « et toi ? » ; « oui »), amana, et 5 faits de conduite (prendre soin ; l'animal confié ; la plante ; le sac des courses ; le livre prêté), tirés de la situation et de la mission.
- Fait 02 (« quelques pièces ») : `verifie`, mais seule `#r1` le questionne ; aucune nouvelle question tant que le comité n'a pas écarté l'avis « lieu ».
- La morale « Un berger veille sur chaque mouton, même le plus lent » est du narrateur : pas un fait.
- Partage avec `sira-04-al-amin` (même valeur amana) : ici « prendre soin » ; là-bas « garder et rendre ». La question « que veut dire amana ? » est ici seulement.

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b09 | b03 | b10 | 4 (36 %) |
| situation | b05 | b06, b08 | b07 | 4 (36 %) |
| qui | | | b02 | 1 |
| sens | | b04 | | 1 |
| ou-quand | | | b11 | 1 |
| **Total** | **3** | **4** | **4** | **11** |

- Vrai/faux : 3 « vrai », 1 « faux » (b10, une conduite d'enfant). Avec `#q`, `#r1`, `#r2` : 14 questions. Le thème a un seul hadith : on varie la forme, pas les détails.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| Agneaux, tentes, frère de lait | « On raconte que… » : jamais questionné. |
| « Selon le Prophète ﷺ, qui a gardé des moutons ? » (choix) | Mauvaises réponses = enseignements faux prêtés au Prophète ﷺ (« seulement Moussa »…). |
| « Quel a été son premier travail ? » | « Premier » non sourcé. |
| « Combien lui donnait-on ? » | Le hadith ne dit pas combien ; et le sens de « qirats » est à confirmer. |
| Mauvaise réponse « Dans le désert » (b11) | À moitié vraie (le récit de Halima). |
| Mauvaise réponse « Je demande à Papa de m'aider » (b05) | Demander de l'aide n'est pas une faute. |

## Questions dont je doute

1. **b02** (qui a demandé « et toi ? ») : un détail du hadith, difficulté 3.
2. **b11** (« À La Mecque ») : facile si l'enfant se souvient de la naissance ; difficulté 3 car la question demande de relier deux leçons.
3. Ressemblance sous le seuil : b01 / `sira-naissance#b01` (énoncé 0,43, « vrai »).

## Vérification par script

`/tmp/lot2/verifier.py` : tout passe ; aucune répétition avec la banque, les autres lots, le pilote, les révisions des leçons ni les réécritures proposées. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#r2` : vrai/faux « faux » sur un enseignement du Prophète ﷺ ; réécriture ci-dessus.
- [ ] « قراريط » : petite somme (HadeethEnc) ou lieu (al-Harbi) ? `#r1` et le fait 02 en dépendent.
- [ ] « Le premier travail » dans l'histoire.
- [ ] Traductions de sens d'al-Bukhari 2262 écrites par l'agent.
