# Banque, étape 5 : lot « Al-Fatiha » (`coran-al-fatiha`)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Niveau 1 (graine). Méthode : `docs/conception/banque/methode-lot.md`. Fichiers : `faits.json` (11 faits : 10 `verifie`, 1 `a_verifier`), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées sans changement de texte).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Hadith qudsi « J'ai partagé la prière… » | [sunnah.com/muslim:395a](https://sunnah.com/muslim:395a) : Kitab as-Salat, livre 4 hadith 41, Abu Hurayra. Arabe relu : « قَسَمْتُ الصَّلاَةَ بَيْنِي وَبَيْنَ عَبْدِي نِصْفَيْنِ », « حَمِدَنِي عَبْدِي », « هَذَا لِعَبْدِي وَلِعَبْدِي مَا سَأَلَ » | Exact. Écrire **Sahih Muslim 395a** |
| 'Ubada ibn as-Samit | [bukhari:756](https://sunnah.com/bukhari:756) (livre 10 hadith 150) ; [muslim:394a](https://sunnah.com/muslim:394a) (livre 4 hadith 37) : « لاَ صَلاَةَ لِمَنْ لَمْ يَقْرَأْ بِفَاتِحَةِ الْكِتَابِ » | Exact |
| Sept versets | Mushaf (`assets/quran/1.json`) ; [bukhari:4474](https://sunnah.com/bukhari:4474) (Abu Sa'id ibn al-Mu'alla) : « هِيَ السَّبْعُ الْمَثَانِي » | Exact ; 4474 n'est pas encore cité par la leçon |
| Versets 2 et 6 | `assets/quran/cites/traduction_fr.json` (Hamidullah) : « Louange à Allah, Seigneur de l’Univers. » ; « Guide-nous dans le droit chemin, » | Verset 2 exact dans l'histoire. Verset 6 : voir ci-dessous |

Le texte arabe des versets dans `faits.json` est copié par script depuis `assets/quran/1.json`, la traduction depuis `traduction_fr.json` : rien n'est retapé.

## Références de la leçon à corriger (`sources` du JSON)

1. « Sahih Muslim, hadith qudsi d'Abu Hurayra » : ajouter **395a** (sunnah.com).
2. « Sahih al-Bukhari et Sahih Muslim, hadith de 'Ubada » : ajouter **al-Bukhari 756 ; Muslim 394a**.
3. Pour « sept versets » : ajouter al-Bukhari 4474 (la fiche de vérification cite al-Hijr 15:87, que la leçon ne cite pas).
4. **Histoire** : « Guide-nous dans le droit chemin. » est entre guillemets avec un point ; Hamidullah finit le verset 6 par une **virgule** (le verset 7 continue la phrase). Ponctuation à trancher par le comité (garder la citation exacte, ou sortir la phrase des guillemets).
5. `docs/verification/coran-al-fatiha.md`, phrase 6 : la fiche cite encore l'ancienne paraphrase (« le Seigneur de tous les mondes ») ; l'histoire a maintenant la traduction Hamidullah. Fiche à mettre à jour.

## Choix faits pour les faits

- 10 faits de fond : le nom (celle qui ouvre), première sourate du mushaf, sept versets, récitée dans chaque prière, Allah répond dans la prière, sens du verset 2, « Mon serviteur M'a loué », la demande du droit chemin, « il aura ce qu'il a demandé », l'image « parler avec Allah » (fait `lecon` de `#q`).
- **Fait 11 `a_verifier`** : « Du'a veut dire : parler à Allah ». Du'a se traduit d'ordinaire par « invocation, demande » ; la définition de la leçon est plus large. Aucune question tant que le comité n'a pas fixé le sens.
- **Non retenus** : les réponses d'Allah aux versets 3, 4 et 5 (texte complet de 395a, mais pas dans l'histoire) ; le verset 7 (ceux qui ont encouru la colère) ; « la plus grande sourate » (4474) ; la récitation derrière l'imam (divergence de fiqh).

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b05 | b04 | b09, b11 | 5 (45 %) |
| quoi | | b02, b10 | b06 | 3 (27 %) |
| sens | | b03 | b08 | 2 |
| qui | b07 | | | 1 |
| **Total** | **3** | **4** | **4** | **11** |

- Vrai-faux : 4 « vrai », 1 « faux » (b04, nombre de versets : détail neutre). Aucun « faux » sur Allah.
- Rattachées : `#q` → faits 10, 05 (type `complete`, inchangé) ; `#r1` → 03 (`combien`) ; `#r2` → 08, 09 (`vrai-faux`).
- **Plus de 25 % de vrai-faux** : les types de niveau 1 (qui, quoi, parole, situation, vrai-faux, sens, écoute) se prêtent mal au Coran sans prêter à Allah une parole fausse (voir refus). Même situation que le pilote : exception à décider, ou garder un sous-lot de 8 (b01, b02, b03, b06, b07, b08, b10, b11).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Tu dis le verset 2. Que répond Allah ? » (parole) | Les mauvaises réponses seraient d'autres paroles d'Allah mises à la mauvaise place : parole fausse prêtée à Allah. Remplacée par le vrai-faux b09. |
| « Complète : Guide-nous dans le droit… » | Interdit : une mauvaise réponse ferait un faux verset. |
| « Combien de fois récite-t-on al-Fatiha dans une prière ? » | Fiqh (rak'a, prière derrière l'imam). |
| « Qui te répond ? » avec « les anges » | À moitié vrai (les anges disent « amin » avec l'imam, al-Bukhari 780). |
| « Quelle sourate récites-tu au début de la prière ? » avec al-Ikhlas | À moitié vrai : on récite aussi al-Ikhlas dans la prière. |
| « La première sourate descendue » | Faux (c'est al-'Alaq) : fait noté dans `ne_dit_pas`. |
| Écoute et choisis | Le format audio de la banque n'est pas encore fixé. |

## Questions dont je doute

1. **b08** : les mauvaises réponses sont le sens d'autres formules (Subhana Allah, Allahu akbar, Bismillah…), jamais présentées comme versets. À confirmer par le comité.
2. **b07** : « Papa, qui prie avec toi » et « Maman, qui prie avec toi » : deux choix de famille ; l'appli n'en tire que deux mauvaises réponses à la fois.
3. **b06** et **b05** : même fait (chaque prière) sous deux formes ; voulu par la répétition espacée.

## Vérification par script

`python3 <script> docs/conception/banque/lots/coran-al-fatiha` : JSON valide, 15 mots au plus par phrase (élisions comptées comme deux mots), clés (fait, type) uniques avec `#q`, `#r1`, `#r2`, 1 bonne et 5 mauvaises réponses par question à choix, faits cités tous `verifie`, toute citation entre guillemets trouvée mot pour mot dans Hamidullah, ﷺ après « Prophète », pas de répétition avec les autres leçons. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Fait 11 : sens de « du'a » (« parler à Allah » ou « invoquer, demander »).
- [ ] Verset 6 dans l'histoire : virgule de Hamidullah ou point.
- [ ] b08 : sens d'autres formules de dhikr comme mauvaises réponses.
- [ ] Traductions de sens des hadiths (395a, 756, 4474), écrites par l'agent Sources.
- [ ] Exception aux 25 % pour les leçons de Coran du niveau 1.
