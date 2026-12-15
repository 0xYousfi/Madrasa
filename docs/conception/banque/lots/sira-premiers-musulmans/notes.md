# Banque, étape 5 : lot « Les premiers musulmans » (`sira-premiers-musulmans`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4 (arbre en fleurs). Fichiers : `faits.json` (14 faits : 8 `verifie`, 6 `a_verifier`), `questions.json` (6 questions de révision, b01 à b06 ; `#q`, `#r1`, `#r2` rattachées).*

## La règle du 14 décembre appliquée

L'ordre des premiers croyants après Khadija, Ali « qui vivait chez lui », son jeune âge, Zayd, les amis d'Abou Bakr et la maison d'al-Arqam viennent d'Ibn Ishaq (ou d'Ibn Sa'd), sans chaîne relue ni jugement trouvé (`recits-sira.md` n° 13 ; al-'Awshan range « إعالته ﷺ لعلي » parmi ce qui n'est pas établi). Ces faits sont `a_verifier` (03, 04, 05, 08, 09) et **jamais questionnés** ; 03, 04 et 09 sont déjà sous « On raconte que… » dans l'histoire. Le fait 01 (l'appel en secret) est aussi `a_verifier` : passage d'Ibn Hicham et d'Ar-Rahiq non relu.

Ce qui est questionné repose sur l'authentique ou le consensus : Khadija la première (consensus rapporté par Ibn al-Athir) ; Abou Bakr parmi les tout premiers et « peu nombreux » (al-Bukhari 3660) ; Abou Bakr, son compagnon (al-Bukhari 3656, en appui) ; les conduites de l'enfant.

**Aucune torture détaillée** : al-Bukhari 3660 parle de « cinq esclaves » ; ce qu'ils ont subi (Bilal, Soumayya…) n'est ni dans la leçon ni dans les faits.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 3660 ('Ammar ibn Yasir) | [sunnah.com/bukhari:3660](https://sunnah.com/bukhari:3660) : Fada'il as-Sahaba, livre 62 hadith 12. « رَأَيْتُ رَسُولَ اللَّهِ صلى الله عليه وسلم وَمَا مَعَهُ إِلاَّ خَمْسَةُ أَعْبُدٍ وَامْرَأَتَانِ وَأَبُو بَكْرٍ » | Exact. Appuie « pas nombreux » (`#r2`) et Abou Bakr parmi les tout premiers |
| Sahih al-Bukhari 3656 (Ibn 'Abbas) | [sunnah.com/bukhari:3656](https://sunnah.com/bukhari:3656) : livre 62 hadith 8. « لَوْ كُنْتُ مُتَّخِذًا خَلِيلاً … أَبَا بَكْرٍ … أَخِي وَصَاحِبِي » | Appui authentique de « son ami fidèle » (`#r1`) |
| Khadija, la première à croire | Ibn al-Athir, *Usd al-Ghaba*, notice de Khadija : « وأول خلق الله أسلم بإجماع المسلمين » (lu via [hadithtransmitters.hawramani.com](https://hadithtransmitters.hawramani.com/%d8%ae%d8%af%d9%8a%d8%ac%d8%a9-%d8%a8%d9%86%d8%aa-%d8%ae%d9%88%d9%8a%d9%84%d8%af/?book=5556)) | Consensus rapporté : fait 02 `verifie`. Page de l'édition à relever par le comité |
| Ibn Hicham, Ar-Rahiq | Non relus en ligne | Faits 01, 05, 08 `a_verifier` |

## Références de la leçon à corriger

1. Source Sira : ajouter l'appui **Ibn al-Athir, *Usd al-Ghaba*** (consensus : Khadija la première) et **al-Bukhari 3656** (« mon frère et mon compagnon ») pour « son ami fidèle ».
2. Histoire : « **Puis Zayd, qui vivait aussi dans sa maison.** » et « **Abou Bakr a parlé de l'islam à ses amis, et plusieurs sont devenus musulmans.** » viennent d'Ibn Ishaq comme la phrase sur Ali, mais sont **hors** de « On raconte que… ». Comme pour Khadija au niveau 3 (formule placée dès le premier élément faible), au comité : étendre la formule (« On raconte que Zayd… ») ou dire qu'elle couvre le passage. Aucune question n'y porte.
3. « Après Hira, le Prophète ﷺ a d'abord parlé de l'islam en secret » : passage non relu, à vérifier par le comité.

## Questions existantes à réécrire

- **`#q`**, retour du choix « Ali » : « Ali, l'enfant, a cru très tôt » donne comme sûr un détail rangé sous « On raconte que… » (règle du 14 décembre : on ne questionne pas un détail faible, et le retour fait partie de la question). Réécriture du retour seulement :

```json
{
  "text": "Ali",
  "correct": false,
  "feedback": "Ce n'est pas Ali. Qui était la toute première, dans la maison du Prophète ﷺ ?"
}
```
  Le reste de `#q` est conforme (fait 02, `qui`). Le choix « Abou Bakr » n'est pas à moitié vrai : la question demande qui a cru **en premier**, et le consensus dit Khadija.
- `#r1` → faits 07, 06 (`qui`) ; `#r2` → fait 10 (`vrai-faux`, « faux » sur le nombre, pas sur le Prophète ﷺ) : conformes.

## Questions (6)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| situation | b03 | b04 | b05 | 3 (50 %) |
| vrai-faux | b01 | | b02 | 2 |
| complete | b06 | | | 1 |
| **Total** | **3** | **1** | **2** | **6** |

- Avec `#q`, `#r1`, `#r2` : **9 questions**. C'est honnête : tout autre détail (l'ordre, Ali, Zayd, les amis d'Abou Bakr, al-Arqam, la durée du secret) est faible ou non relu. Plus de 25 % de situations : exception acceptée pour les conduites.
- Les 2 vrai/faux sont « vrai ».

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| Ali (cousin, enfant, deuxième), Zayd, al-Arqam, les amis d'Abou Bakr | « On raconte que… » ou Ibn Ishaq non relu. |
| « Pendant combien de temps l'appel était-il secret ? » | Fait 01 `a_verifier`. |
| « Combien de femmes 'Ammar a-t-il vues ? » (3660) | Détail absent de l'histoire ; les esclaves amèneraient leurs souffrances. |
| « Selon 'Ammar, qui était avec le Prophète ﷺ ? » (qui) | Répéterait `#r1` (même réponse « Abou Bakr »). |
| Vrai/faux « peu nombreux, mais ils ont gardé leur foi » | Retourne `#r2` (même fait, même idée). |
| Situation « cacher qu'on est musulman » (faux) | À moitié vraie : les premiers musulmans ont d'abord gardé l'appel secret. |
| « Que veut dire thabat ? » | Le mot n'est pas dans l'histoire. |

## Questions dont je doute

1. **b02** : « parmi les rares musulmans » vient de 3660 (note de la leçon), pas de l'histoire ; difficulté 3.
2. **b04** (le Ramadan) : aucune règle de fiqh n'est discutée ; seule la manière de répondre compte.
3. **b05** : « Je dis que je n'y crois plus » est volontairement fort ; le retour reste doux.

## Vérification par script

`/tmp/n4lots/verifier.py` : tout passe (aucune question sur un fait `a_verifier`, aucun mot « on raconte », « Arqam », « dix ans » dans les questions). Aucune répétition avec la banque, les lots (niveaux 1 à 4, dont `sira-khadija` et `sira-grotte-hira`), le pilote, les révisions, l'arabe ni les réécritures proposées. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#q` : retour du choix « Ali » (détail faible donné comme sûr).
- [ ] « On raconte que… » à étendre à Zayd et aux amis d'Abou Bakr ?
- [ ] Appuis à ajouter : Ibn al-Athir (Khadija la première) ; al-Bukhari 3656 (« ami fidèle »).
- [ ] L'appel en secret (Ibn Hicham, Ar-Rahiq) : passages à relever.
- [ ] Traductions de sens (3660, 3656, Ibn al-Athir) écrites par l'agent.
