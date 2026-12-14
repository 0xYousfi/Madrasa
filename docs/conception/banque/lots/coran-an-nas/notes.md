# Banque, étape 5 : lot « An-Nas » (`coran-an-nas`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 2 (pousse). Fichiers : `faits.json` (15 faits, tous `verifie`), `questions.json` (13 questions de révision, b01 à b13 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| An-Nas (114), versets 1-6 | Arabe copié par script depuis `assets/quran/cites/versets.json`, traduction depuis `traduction_fr.json` (Hamidullah), rien retapé | 1 : « Dis : "Je cherche protection auprès du Seigneur des hommes. » ; 4 : « contre le mal du mauvais conseiller, furtif, » ; 5 : « qui insuffle des mauvaises pensées dans les poitrines des hommes, » |
| As-Sa'di sur 114:4 | [quran.com](https://quran.com/en/114:4/tafsirs/ar-tafseer-al-saddi) : « يوسوس ويخنس أي: يتأخر إذا ذكر العبد ربه واستعان على دفعه » | Appuie « quand on se souvient d'Allah, il recule » (fait 07) |
| Hadith de 'Aïcha, le geste du coucher | [sunnah.com/bukhari:5017](https://sunnah.com/bukhari:5017) : livre 66 (Fada'il al-Qur'an) hadith 39 : chaque nuit, paumes jointes, souffle, al-Ikhlas, al-Falaq, an-Nas, mains passées sur le corps, trois fois | **Numéro 5017 confirmé.** La page n'a donné que des extraits : les passages arabes des faits 08 à 11 sont à relire lettre à lettre par le comité |

## Références de la leçon à corriger

1. « Sahih al-Bukhari, hadith de 'Aïcha (Livre des mérites du Coran) … Numéro (5017) à vérifier » → **Sahih al-Bukhari 5017** (vérifié).
2. **Histoire** : « Cette petite voix qui pousse à mal faire, le Coran l'appelle le chuchoteur. » Hamidullah dit « le mauvais conseiller, furtif » (114:4). « Chuchoteur » est le sens du mot al-waswas, mais la phrase présente ce mot comme celui du Coran (décision du 10 décembre, point 5). Proposition : « Cette petite voix qui pousse à mal faire, an-Nas en parle : al-waswas, le chuchoteur. » (au comité et à l'agent Scénario ; texte de la leçon non modifié).

## Questions existantes à réécrire

- **`#r2`** (« Dans le Coran, la petite voix qui pousse à mal faire s'appelle le chuchoteur. » — vrai) : même problème que l'histoire (un nom présenté comme celui du Coran, qui n'est pas la traduction officielle). Réécriture proposée, au format de la leçon :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "La sourate an-Nas parle du chuchoteur, qui souffle de mauvaises idées dans les cœurs.",
  "vrai": true,
  "feedback": "C'est vrai ! Et quand on se souvient d'Allah, il recule."
}
```
  Faits : 05 (principal), 06. Aucune répétition calculée avec le lot ni la banque.
- `#q` et `#r1` : conformes. `#r1` : les mauvaises réponses (« les trois premières sourates », « une seule très longue sourate ») portent sur un geste, pas sur un enseignement : gardées.

## Choix faits pour les faits

- 15 faits : 6 versets ; dernière sourate ; Seigneur des hommes (v. 1) ; Seigneur, Souverain, Dieu des hommes (v. 1-3, texte complet de la sourate citée, vrai/faux VRAI seulement) ; le chuchoteur (v. 4) ; il souffle de mauvaises idées (v. 5, **sensible**, non questionné seul) ; il recule quand on se souvient d'Allah (as-Sa'di) ; les quatre éléments du geste du coucher (5017) ; isti'adha ; 3 faits de conduite (la petite voix, prendre le bien d'un autre, taper).
- **Rien qui fait peur** : aucun fait sur le verset 6 (djinns et hommes), aucune description du chuchoteur, le Shaytan n'est pas nommé (as-Sa'di le nomme sur 114:1 : non repris), jamais « il te guette ». Aucune question « complète le verset ».
- Le détail de 5017 « en commençant par la tête et le visage » n'est pas questionné (aucune description du corps).

## Questions (13)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b03 | b05, b08 | b04, b10, b13 | 6 (46 %) |
| combien | b01 | b07 | | 2 |
| situation | b11 | b12 | | 2 |
| ou-quand | | b02 | | 1 |
| quoi | b06 | | | 1 |
| sens | | b09 | | 1 |
| **Total** | **4** | **6** | **3** | **13** |

- Vrai/faux : 5 « vrai » (sur Allah, le Coran, le Prophète ﷺ) et 1 « faux » (b13, une conduite d'enfant).
- Rattachées : `#q` → 13, 07 (`situation`) ; `#r1` → 09, 02 (`quoi`) ; `#r2` → 05 (`vrai-faux`).
- Plus de 25 % de vrai/faux : accepté pour les leçons sur le Coran (décision du 14 décembre, relecture du niveau 1, point 3).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Auprès de qui demande-t-on protection dans an-Nas ? » (choix) | Les mauvaises réponses nommeraient un autre protecteur qu'Allah (association, même fausse). Remplacée par le vrai/faux b03. |
| « Que fait le chuchoteur quand on pense à Allah ? » (choix) | Les mauvaises réponses inventeraient des gestes au chuchoteur (ghayb). Remplacée par le vrai/faux b05. |
| « Que souffle le chuchoteur ? » | Mauvaises réponses absurdes ou effrayantes. |
| Tout sur le verset 6 (djinns) | Peur et ghayb. |
| « Que faisait-il avec ses mains après la récitation ? » (choix) | Mauvaises réponses à moitié vraies : la main sous la joue (Hudhayfa, leçon `pratique-invocations-coucher-reveil`), les mains levées pour invoquer. Remplacée par le vrai/faux b08. |
| Vrai/faux « An-Nas a six versets » / « An-Nas est la dernière sourate » | Répétitions calculées avec `coran-al-ikhlas#b01` (énoncé 0,49) et `coran-al-fatiha#b01` (0,53), même réponse « vrai » : remplacés par b01 (`combien`) et b02 (`ou-quand`). |
| « Le soir, tu peux réciter an-Nas avec un parent » (vrai/faux, fait de la mission) | Répétition de b10 (énoncé 0,52, même réponse), puis de `coran-al-falaq#b11`. Fait retiré. |
| Toute question « complète le verset » | Interdit (le Coran ne se modifie pas). |

## Questions dont je doute

1. **b06** (où soufflait-il ?) : les mauvaises réponses (oreiller, couverture, lampe…) sont un peu faciles ; difficulté 1.
2. **b04** (« le Souverain des hommes ») : vient du texte complet de la sourate, pas de l'histoire. L'appli affiche la sourate verset par verset ; difficulté 3.
3. **b12** (taper au parc) : gardée parce que la tentation est réelle ; rien de violent détaillé.
4. Ressemblances sous le seuil : b03 / `coran-al-falaq#b02` (énoncé 0,43, « vrai ») ; b04 / `coran-al-ikhlas#b04` (0,42, « vrai »).

## Vérification par script

`/tmp/lot2/verifier.py` (hors du dépôt) : JSON valide, 15 mots au plus par phrase (élisions comptées comme deux mots, ﷺ non compté), clés (fait, type) uniques avec `#q`, `#r1`, `#r2`, 1 bonne et 5 ou 6 mauvaises réponses, faits cités existants et `verifie`, ﷺ après « Prophète », aucun vrai/faux « faux » sur Allah, le Prophète ﷺ ou le Coran, aucune mauvaise réponse qui commence par « D'après / Selon / Allah / Le Prophète », types du niveau 2. Répétitions (trigrammes comme `pg_trgm`, énoncé ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots (dont les lots du niveau 2 en cours), le pilote, les `#q` / `#r` de toutes les leçons, `assets/arabe/questions.json` et les réécritures proposées : aucune. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] « Le Coran l'appelle le chuchoteur » (histoire et `#r2`) alors que Hamidullah dit « le mauvais conseiller, furtif » : réécriture de `#r2` ci-dessus.
- [ ] Faits 08 à 11 : relire les extraits arabes de Sahih al-Bukhari 5017 sur la page.
- [ ] Fait 04 (Souverain, Dieu des hommes) : questionner les versets 2-3, absents de l'histoire mais affichés ?
- [ ] Traductions de sens (as-Sa'di sur 114:4, 5017) écrites par l'agent.
- [ ] Exception aux 25 % (vrai/faux) pour cette leçon de Coran.
