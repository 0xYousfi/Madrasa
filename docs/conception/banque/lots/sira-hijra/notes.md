# Banque, étape 5 : lot « La Hijra vers Médine » (`sira-hijra`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (13 faits : 11 `verifie`, 2 `a_verifier`), `questions.json` (8 questions de révision, b01 à b08 ; `#q`, `#r1`, `#r2` rattachées).*

## Les décisions du 14 décembre appliquées

- **L'araignée et les colombes** (récit faible) : absentes de tous les faits et de toutes les questions ; écrit dans le `ne_dit_pas` des faits de la grotte.
- Tout ce qui est questionné vient d'**al-Bukhari 3905, 3653, 3925**, de **Muslim 2381** et de **9:40** (Hamidullah). Le complot de Qouraych et le départ « la nuit » (Ibn Hicham, pages non relevées) sont `a_verifier`, sans question.
- Pas de violence : ce que Qouraych voulait faire n'est jamais détaillé.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 3905 ('Aïcha) | [sunnah.com/bukhari:3905](https://sunnah.com/bukhari:3905) : Manaqib al-Ansar, livre 63 hadith 130. « فَإِنِّي قَدْ أُذِنَ لِي فِي الْخُرُوجِ » ; « الصَّحَابَةُ بِأَبِي أَنْتَ يَا رَسُولَ اللَّهِ » ; « بِغَارٍ فِي جَبَلِ ثَوْرٍ » ; « فَكَمَنَا فِيهِ ثَلاَثَ لَيَالٍ » | La permission, Abou Bakr, **la grotte de Thawr par un texte authentique** |
| Sahih al-Bukhari 3653 (Anas, d'Abu Bakr) | [sunnah.com/bukhari:3653](https://sunnah.com/bukhari:3653) : Fada'il as-Sahaba, livre 62 hadith 5. « لَوْ أَنَّ أَحَدَهُمْ نَظَرَ تَحْتَ قَدَمَيْهِ » ; « مَا ظَنُّكَ يَا أَبَا بَكْرٍ بِاثْنَيْنِ اللَّهُ ثَالِثُهُمَا » | Exact |
| Sahih Muslim 2381 | [sunnah.com/muslim:2381](https://sunnah.com/muslim:2381) : livre 44 hadith 1. « نَظَرْتُ إِلَى أَقْدَامِ الْمُشْرِكِينَ عَلَى رُءُوسِنَا » | Appui de « juste au-dessus de la grotte » (`#r2`) |
| Sahih al-Bukhari 3925 (al-Bara') | [sunnah.com/bukhari:3925](https://sunnah.com/bukhari:3925) : livre 63 hadith 150. « فَمَا رَأَيْتُ أَهْلَ الْمَدِينَةِ فَرِحُوا بِشَىْءٍ فَرَحَهُمْ بِرَسُولِ اللَّهِ ﷺ » | Exact |
| At-Tawba (9), verset 40 | Arabe et Hamidullah copiés par script : « Ne t’afflige pas, car Allah est avec nous. » | Exact |

## Références de la leçon à corriger

1. Ajouter **al-Bukhari 3905** (livre 63 hadith 130) comme source de la permission d'émigrer, du départ avec Abou Bakr et de la grotte de Thawr : ces trois phrases ne dépendent alors plus d'Ibn Hicham.
2. Ajouter **Muslim 2381** à côté de 3653 pour « Ils sont arrivés juste au-dessus de la grotte » (« les pieds des associateurs au-dessus de nos têtes »).
3. Préciser 3653 (livre 62 hadith 5) et 3925 (livre 63 hadith 150).
4. « Il est parti la nuit » : passage d'Ibn Hicham à relever (aucune question).
5. Note de la source 9:40 : « Le second de deux » → Hamidullah dit « deuxième de deux ».

## Questions existantes

- **`#q`** (« Qu'a dit le Prophète ﷺ à Abou Bakr dans la grotte ? ») → fait 09 (`parole`). **À réécrire** : la mauvaise réponse « Lis ! » met dans la bouche du Prophète ﷺ un mot de Jibril, et « La Vérité est venue… » une parole d'un autre jour (cas `sira-grotte-hira#q`, réécrit au niveau 3). Réécriture proposée, en vrai/faux à deux choix :

```json
{
  "prompt": "Dans la grotte, le Prophète ﷺ a parlé à Abou Bakr. Il a dit : « Ne t’afflige pas, car Allah est avec nous. » Est-ce vrai ?",
  "choices": [
    { "text": "C'est vrai", "correct": true, "feedback": "Oui ! Avec Allah, ils n'étaient pas seuls." },
    { "text": "C'est faux", "correct": false, "feedback": "Souviens-toi de la grotte de Thawr. Qui était avec eux ?" }
  ]
}
```
  Type `parole` → **`vrai-faux`** dans `rattacher` si la réécriture est acceptée ; la clé (09, vrai-faux) est libre (aucune question b ne la prend). Le Pédagogue note qu'elle devient facile (même réserve que pour `croire-les-livres#q`).
- `#r1` → fait 04 (`ou-quand`) : conforme (Hira, « une grotte près de Médine » : lieux, rien de prêté).
- `#r2` → faits 06, 07 (`vrai-faux`, vrai) : conforme ; appui Muslim 2381.

## Questions (8)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b02 | b03, b06 | b04 | 4 (50 %) |
| situation | b07 | | b08 | 2 |
| qui | b01 | | | 1 |
| sens | | b05 | | 1 |

Tous les vrai/faux sont « vrai ». Les paroles du Prophète ﷺ et d'Abou Bakr ne sont questionnées qu'en vrai/faux VRAI, au discours indirect (b03, b04). b05 : seul 9:40 est entre guillemets, tel quel.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| L'araignée, les colombes, Souraqa | Faible (décision du 14 décembre) ; Souraqa n'est pas dans la leçon. |
| « Qu'a dit Abou Bakr ? » (parole, choix) | Paroles fausses prêtées à un compagnon : b03 en vrai/faux. |
| « Combien de nuits dans la grotte ? » (trois) | Pas dans la leçon (3905 seulement). |
| « Quand sont-ils partis ? » (la nuit) | Ibn Hicham non relevé (fait 05). |
| « Que voulaient faire les Qouraych ? » | Violence ; fait 01 `a_verifier`. |
| « Nouvelle école : Allah est avec moi » | Répète `coran-moussa-pharaon#b11` (énoncé 0,47) : b08 reprend le déménagement de la situation de la leçon. |
| « Abou Bakr avait-il peur ? » | Émotion prêtée à un compagnon. |
| Le calendrier de l'Hégire | Seulement dans le conseil aux parents. |

## Questions dont je doute

1. **b01** : « 'Umar » et « Hamza » sont des compagnons connus, mais ni l'un ni l'autre n'était dans la grotte : mauvaises réponses sûres. 'Ali (resté à La Mecque selon la Sira) n'est pas proposé.
2. **b05** : énoncé « il a été dit » pour ne pas répéter `#q` ; le fait 09 est en appui.

## Vérification par script

`/tmp/n5lots/verifier.py` : tout passe (contre tous les lots, dont ceux du niveau 5, le pilote, toutes les `#q`/`#r`, l'arabe et les réécritures proposées).

## Points pour le comité

- [ ] `#q` : réécriture proposée ci-dessus.
- [ ] Sources de la leçon : 3905 et Muslim 2381 à ajouter ; « la nuit » (Ibn Hicham) à relever.
- [ ] Traductions de sens (3905, 3653, 2381, 3925) écrites par l'agent.
