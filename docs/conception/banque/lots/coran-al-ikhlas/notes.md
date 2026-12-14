# Banque, étape 5 : lot « Al-Ikhlas » (`coran-al-ikhlas`)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Niveau 1 (graine). Fichiers : `faits.json` (8 faits, tous `verifie`), `questions.json` (7 questions de révision, b01 à b07 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Abu Sa'id al-Khudri, « le tiers du Coran » | [sunnah.com/bukhari:5013](https://sunnah.com/bukhari:5013) : Fada'il al-Qur'an, livre 66 hadith 35. « إِنَّهَا لَتَعْدِلُ ثُلُثَ الْقُرْآنِ » | Exact. **Numéro : 5013** (il manquait dans la leçon et dans l'exemple `fait-coran-ikhlas-02` de `docs/conception/banque/sources.md`) |
| 'Aïcha, le compagnon qui finissait par al-Ikhlas | [bukhari:7375](https://sunnah.com/bukhari:7375) (livre 97 hadith 5) et [muslim:813](https://sunnah.com/muslim:813) (livre 6 hadith 318). Relus : « فَيَخْتِمُ بِـ », « سَلُوهُ لأَىِّ شَىْءٍ يَصْنَعُ ذَلِكَ », « لأَنَّهَا صِفَةُ الرَّحْمَنِ فَأَنَا أُحِبُّ أَنْ أَقْرَأَ بِهَا » (Muslim), « أَخْبِرُوهُ أَنَّ اللَّهَ يُحِبُّهُ » | Exact. Écrire **al-Bukhari 7375 ; Muslim 813** |
| Versets 1 et 4 | `traduction_fr.json` : « Dis : "Il est Allah, Unique. » ; « Et nul n’est égal à Lui." » | L'histoire paraphrase sans guillemets : conforme |

## Références de la leçon à corriger

1. « Sahih al-Bukhari, hadith d'Abu Sa'id al-Khudri » → **Sahih al-Bukhari 5013**.
2. « Sahih al-Bukhari et Sahih Muslim, hadith de 'Aïcha » → **al-Bukhari 7375 ; Muslim 813**.
3. « Ses amis » : le hadith dit qu'il dirigeait une **troupe** (سرية) envoyée par le Prophète ﷺ et récitait « pour ses compagnons ». Déjà noté « à valider » dans la fiche de vérification ; rien à questionner là-dessus.
4. **`#r1` (existante)** : « Combien vaut la sourate al-Ikhlas, d'après le Prophète ﷺ ? » avec « La moitié du Coran » et « Tout le Coran ». Ces mauvaises réponses prêtent au Prophète ﷺ un enseignement qu'il n'a pas donné : c'est ce que la décision du 14 décembre (b10 du pilote) a refusé. **À revoir par l'administrateur** ; b05 (vrai-faux, même fait) peut la remplacer.

## Choix faits pour les faits

- 8 faits : quatre versets, Allah est Unique, nul n'est égal à Lui, le tiers du Coran (5013), le compagnon qui terminait par al-Ikhlas, « demandez-lui pourquoi », sa réponse, « annoncez-lui qu'Allah l'aime ».
- **Non retenus** : versets 2 et 3 (as-Samad, n'engendre pas) : l'histoire ne les explique pas, et toute question à choix sur eux aurait des mauvaises réponses fausses sur Allah. Le hadith de la récitation trois fois (al-Bukhari 5015) : nouvelle source, non citée.

## Questions (7)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01 | b04, b05 | b07 | 4 (57 %) |
| quoi | b06 | | b02 | 2 |
| qui | b03 | | | 1 |
| **Total** | **3** | **2** | **2** | **7** |

- Les 4 vrai-faux sont « vrai » : aucune phrase fausse sur Allah ni sur le Prophète ﷺ.
- Rattachées : `#q` → faits 07, 08 (`pourquoi`) ; `#r1` → 04 (`combien`) ; `#r2` → 08, 07 (`vrai-faux`).
- Lot petit par honnêteté : la plupart des formes à choix demanderaient des paroles fausses prêtées au Prophète ﷺ ou à Allah.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « D'après le Prophète ﷺ, quelle sourate vaut le tiers du Coran ? » | Chaque mauvaise réponse (« al-Falaq »…) prête au Prophète ﷺ un enseignement faux. |
| « Qu'a dit le Prophète ﷺ au sujet du compagnon ? » (parole) | Mêmes raisons : paroles inventées dans sa bouche. |
| « Qu'a annoncé le Prophète ﷺ au compagnon ? » | Idem. |
| « Qui aimait le compagnon, d'après le Prophète ﷺ ? » | « Ses compagnons » serait à moitié vrai. |
| « D'après al-Ikhlas, qui est égal à Allah ? » | Mauvaises réponses d'association, interdites même fausses. |
| Vrai-faux « il l'aimait parce qu'elle décrit le Tout Miséricordieux » | Répétition de `#q` (même fait, même idée) et trop proche de `#r2`. |
| « Combien de versets a al-Ikhlas ? » (combien) | Type de niveau 2 ; remplacé par b01 (vrai-faux) et b02 (quoi). |

## Questions dont je doute

1. **b02** (laquelle a quatre versets ?) : seule al-Ikhlas a 4 versets parmi les choix ; Quraych (4 versets) est volontairement absente. Difficile au niveau 1 : difficulté 3.
2. **b06** : « Al-Fatiha » comme mauvaise réponse : le compagnon récitait aussi al-Fatiha, mais pas **à la fin**. Le retour reste neutre.

## Vérification par script

Même script que les autres lots : tout passe (voir `coran-al-fatiha/notes.md`). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#r1` : mauvaises réponses qui prêtent au Prophète ﷺ un enseignement faux (règle du 14 décembre).
- [ ] « Ses amis » pour la troupe (سرية).
- [ ] Traductions de sens des hadiths 5013, 7375, 813.
- [ ] Exception aux 25 % pour les leçons de Coran du niveau 1.


## Retirée au versement (Claude, 14 décembre)

b07 (« demandez-lui pourquoi ») : la banque l'a repérée comme répétition de #r2 (même début, même réponse « vrai »), et le détail est secondaire.
