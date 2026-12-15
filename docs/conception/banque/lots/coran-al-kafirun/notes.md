# Banque, étape 5 : lot « Al-Kafirun » (`coran-al-kafirun`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (14 faits : 13 `verifie`, 1 `a_verifier`), `questions.json` (6 questions de révision, b01 à b06 ; `#q`, `#r1`, `#r2` rattachées).*

**Ligne suivie** : rester sur « adorer Allah seul » et « être bon et juste avec tous ». Rien de dur ni de méprisant envers les autres : le verset 1 (« Ô vous les infidèles ! ») n'est jamais questionné ; aucune question ne parle des autres religions ou de leurs pratiques ; aucune phrase d'association, même fausse.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Kafirun (109), versets 1-6 | Arabe (`assets/quran/109.json`) et Hamidullah copiés par script | 2 : « Je n’adore pas ce que vous adorez. » ; 6 : « A vous votre religion, et à moi ma religion." » (l'histoire les cite mot pour mot, sans guillemets) |
| As-Sa'di sur 109:2 et 109:6 | [109:2](https://quran.com/en/109:2/tafsirs/ar-tafseer-al-saddi) : « أي: تبرأ مما كانوا يعبدون من دون الله، ظاهرًا وباطنًا » ; [109:6](https://quran.com/en/109:6/tafsirs/ar-tafseer-al-saddi) : « ولهذا ميز بين الفريقين » | Appuie « n'adorer qu'Allah, sans mélange » |
| Al-Mumtahana (60), verset 8 | Hamidullah : « Allah ne vous défend pas d’être bienfaisants et équitables envers ceux qui ne vous ont pas combattus pour la religion … Car Allah aime les équitables. » | Appuie « avec tout le monde, on reste juste et bon » et le retour de `#q` |
| Abu Dawud 5055 | [sunnah.com/abudawud:5055](https://sunnah.com/abudawud:5055) (al-Adab, livre 43 hadith 283 ; Nawfal) : « اقْرَأْ {قُلْ يَا أَيُّهَا الْكَافِرُونَ} ثُمَّ نَمْ عَلَى خَاتِمَتِهَا » … « فَإِنَّهَا بَرَاءَةٌ مِنَ الشِّرْكِ » ; **sahih (al-Albani)** | Exact, numéro juste |
| Le marché des chefs de Quraych | Récit d'Ibn Ishaq (voies faibles qui se renforcent, `recits-sira.md` n° 6) | Sous « On raconte que… » : **fait 08 `a_verifier`, jamais questionné** |

## Références de la leçon à corriger

Aucun numéro à corriger. Note de la source 109 : écrire la traduction exacte « A vous votre religion, et à moi ma religion » (Hamidullah, sans accent sur le A) si elle est citée entre guillemets.

## Questions existantes à réécrire

- **`#r2`** (vrai/faux FAUX « La sourate al-Kafirun dit : j'adore ce que vous adorez. ») : un vrai/faux « faux » qui **prête au Coran une phrase d'association**, interdite même fausse (`pedagogue.md` §3.5 ; règles du 14 décembre : jamais de phrase fausse sur le Coran en vrai/faux). Réécriture proposée (même fait, en VRAI, verset 2 mot pour mot) :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "La sourate al-Kafirun dit : « Je n’adore pas ce que vous adorez. »",
  "vrai": true,
  "feedback": "C'est vrai ! On n'adore qu'Allah, sans mélange."
}
```
  Fait 01, clé (01, `vrai-faux`) inchangée. Ressemblance sous le seuil avec b01 (énoncé 0,43, « vrai »).
- **`#r1`** (« Comment finit la sourate al-Kafirun ? ») : conforme sur le fond, mais le choix « Au nom d'Allah, ar-Rahman, ar-Rahim » est un verset (1:1) qui n'est pas dans la traduction Hamidullah. Proposition : remplacer seulement ce texte par « Au nom d’Allah, le Tout Miséricordieux, le Très Miséricordieux » (Hamidullah, 1:1), retour inchangé (« Ça, c'est Bismillah, au début des sourates ! Et la fin d'al-Kafirun ? »). « Dis : Il est Allah, Unique » est déjà mot pour mot (112:1).
- `#q` → faits 09, 04, 05 (`situation`) : conforme.

## Choix faits pour les faits

- 14 faits : versets 2 et 6 ; n'adorer qu'Allah (as-Sa'di, Abu Dawud 5055) ; Allah aime les équitables, être bon et juste (60:8) ; le conseil de la réciter avant de dormir et son sens (5055) ; le marché (`a_verifier`) ; six faits de conduite (jouer avec le voisin, ne pas se moquer, aider, être juste dans un jeu, réciter avant de dormir, la phrase à retenir).
- 60:8 précise « ceux qui ne vous ont pas combattus » : les conduites ne parlent que de voisins et de camarades ; le cas contraire n'est jamais questionné.
- Fait 06 : la sourate du coucher n'est pas la seule (al-Ikhlas, al-Falaq, an-Nas aussi) : aucune question « quelle sourate avant de dormir ? » avec d'autres sourates en mauvaises réponses.

## Questions (6)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01 | b06 | b02 | 3 (50 %) |
| situation | b03 | b04 | b05 | 3 (50 %) |
| **Total** | **2** | **2** | **2** | **6** |

- Les 3 vrai/faux sont « vrai ». Avec `#q`, `#r1`, `#r2` : 9 questions. Lot petit par honnêteté : presque toute question à choix sur le contenu de la sourate demanderait des mauvaises réponses d'association.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| Tout sur le marché des chefs de Quraych | « On raconte que… » (règle du 14 décembre). |
| « Qui adore-t-on ? », « Que dit le verset 2 ? » (choix) | Mauvaises réponses = phrases d'association. |
| Le verset 1, le mot « kafirun », « infidèles » | Rien de dur envers les autres. |
| « Quelle sourate réciter avant de dormir ? » | Les autres sourates du coucher seraient à moitié vraies. |
| « Combien de versets a al-Kafirun ? » | La leçon ne le dit pas. |
| Vrai/faux « Allah aime les équitables » | Répétait `bon-caractere-etre-juste#b12` et `pratique-proprete#b01` (énoncé 0,57-0,58, « vrai »). |
| Situation « des enfants se moquent d'un camarade » | Répétait `bon-caractere-ne-pas-se-moquer#q` (énoncé 0,51, réponse 0,58). |
| Toute fête ou pratique d'une autre religion | Consigne : rester sur « adorer Allah seul » ; débats de fiqh. |

## Questions dont je doute

1. **b05** (les équipes) : « Je le fais toujours jouer gardien » est une injustice discrète, tentante ; le retour reste doux.
2. **b06** reprend la phrase à retenir ; ressemblance avec b01 sous le seuil.
3. **b04** : « tombe » sans détail de blessure, pour ne pas inquiéter.

## Vérification par script

`/tmp/l3work/verifier.py` : tout passe (après le retrait des deux répétitions ci-dessus et la coupe d'un énoncé de 16 mots). Aucune répétition avec la banque, les lots (niveaux 1 à 3), le pilote, les révisions ni les réécritures. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#r2` : phrase d'association en vrai/faux « faux » ; réécriture en VRAI ci-dessus.
- [ ] `#r1` : la Basmala en traduction Hamidullah.
- [ ] 60:8 pour « avec tout le monde, on reste juste et bon » (la leçon généralise ; les questions restent sur voisins et camarades).
- [ ] Fait 08 (le marché) : jugement à relire dans *Sahih as-Sira* d'al-Albani (p. 201).
- [ ] Traductions de sens (as-Sa'di, Abu Dawud 5055) écrites par l'agent ; exception aux 25 %.
