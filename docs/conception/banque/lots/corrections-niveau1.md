# Corrections du niveau 1 après la relecture de l'administrateur

*Rôles Scénario, Sources et Pédagogue, 14 décembre 2026. Décision : `docs/decisions.md`, « banque, étape 5 : relecture du niveau 1 ». Seuls les champs `sources` (référence, note) et `revision[0]` des trois leçons ci-dessous ont changé ; une seule citation de verset a été touchée dans une histoire (al-Fatiha, verset 6).*

## 1. Révisions `#r1` réécrites

Règle : aucune mauvaise réponse du type « D'après le Coran / Allah / le Prophète ﷺ » suivie d'une chose fausse.

| Leçon | Avant | Après | Fait principal | Type (`rattacher`) |
| --- | --- | --- | --- | --- |
| `croire-allah-createur` | « D'après le Coran, pourquoi Allah nous a-t-Il donné des oreilles, des yeux et un cœur ? » (mauvaises réponses = raisons prêtées au Coran) | Choix : « Allah t'a donné des oreilles, des yeux et un cœur. Que fais-tu pour ces cadeaux ? » Bonne : « Je remercie Allah ». Mauvaises : « Je me vante devant les copains », « Je n'y fais pas attention » (conduites de l'enfant) | 06 (inchangé) | `pourquoi` → `situation` |
| `coran-adam` | Choix « Qu'est-ce qu'Adam savait… ? » (« Construire une maison », « Planter un jardin » = enseignements prêtés à Allah) | Vrai/faux VRAI : « C'est Allah qui a appris à Adam le nom de toutes les choses. » | 02 (inchangé) | `quoi` → `vrai-faux` |
| `coran-al-ikhlas` | Choix « Combien vaut al-Ikhlas, d'après le Prophète ﷺ ? » (« La moitié », « Tout le Coran » = enseignement faux prêté au Prophète ﷺ) | Choix sur un mot : « Al-Ikhlas vaut le tiers du Coran. Que veut dire « le tiers » ? » Bonne : « Une part sur trois ». Mauvaises : « Une part sur deux », « Toutes les parts » | 04 (inchangé) | `combien` → `sens` |

- La forme n'a pas pu être gardée : un « pourquoi Allah… », un « qu'a-t-Il appris… » ou un « combien, d'après le Prophète ﷺ » à choix a toujours des mauvaises réponses qui Leur prêtent une chose fausse. Le vrai/faux n'était pas possible pour `croire-allah-createur` et `coran-al-ikhlas` : les clés (06, vrai-faux) et (04, vrai-faux) sont déjà prises par b06 et b05.
- Répétitions : ressemblance calculée comme la base (trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5) avec tous les lots et toutes les leçons : aucune. Les plus proches : b06 (énoncé 0,59, réponse 0) et b05 d'al-Ikhlas (énoncé 0,63, réponse 0).
- Les clés (fait principal, type) restent uniques dans les trois lots. Phrases de 15 mots au plus, tutoiement, aucun accord de genre.
- À faire hors de ce lot : réenregistrer les voix des trois `#r1` (`tools/voix/questions.py`) et remettre à jour la base (`tools/banque/verser_existant.py --maj <nom>`) ; l'ancien `#r1` passe alors « refusee ».

## 2. Sources des leçons

| Leçon | Changement |
| --- | --- |
| `croire-allah-createur` | 76:1 : note séparée en « Traduction Hamidullah : « S'est-il écoulé pour l'homme… mentionnable ? » » puis « Sens selon as-Sa'di : … ». **Ajout** de « Sourate al-Fatiha (1), verset 2 » (« Louange à Allah, Seigneur de l'Univers. ») pour « On dit : Al-hamdu lillah ». |
| `pratique-bismillah` | Lettre à Héraclius : « Sahih al-Bukhari 7 ; Sahih Muslim 1773a », « Numéro à vérifier par le comité » retiré. 'Umar ibn Abi Salama : « Sahih al-Bukhari 5376 ; Sahih Muslim 2022a ». |
| `arabe-01-lettre-alif` | Note : « Prononciation et voyelles des mots vérifiées (Enseignant d'arabe, 14 décembre 2026) » au lieu de « à faire vérifier ». |
| `bon-caractere-salam` | Adam : « Sahih al-Bukhari 6227 ; Sahih Muslim 2841 », « Numéros à vérifier » retiré. « Répandez le salam » : « Sahih Muslim 54a ». |
| `coran-al-fatiha` | « Sahih Muslim 395a » (hadith qudsi) ; « Sahih al-Bukhari 756 ; Sahih Muslim 394a » ('Ubada). **Ajout** : « Sahih al-Bukhari 4474 » pour « Elle a sept versets ». **Histoire** : « « Guide-nous dans le droit chemin. » » devient « « Guide-nous dans le droit chemin, … » » : virgule de Hamidullah (`traduction_fr.json`), et « … » parce que le verset 7 continue la phrase (sans lui, la phrase de l'histoire dépassait 15 mots). Fiche `docs/relecture/coran-al-fatiha.md` remise à jour par `tools/fiches.py`. |
| `sira-naissance` | « Sahih Muslim 1162b ». at-Tirmidhi 3619 : « hasan gharib » selon at-Tirmidhi, sahih selon Dar as-Salam (au lieu de « jugement à confirmer »). Ar-Rahiq : chapitre « المولد » relu, page à préciser. |
| `pratique-proprete` | « Sahih Muslim 223 » ; siwak : « Sahih al-Bukhari 887 ; Sahih Muslim 252 » ; réveil : « Sahih al-Bukhari 162 ; Sahih Muslim 278a ». **Ajout** : « Sahih al-Bukhari 245 (Hudhayfa) ; Sahih Muslim 253a ('Aïcha) » pour « Il utilisait souvent le siwak ». |
| `arabe-nombres-1-5` | « Sahih al-Bukhari 46 ; Sahih Muslim 11a (11 chez Fu'ad 'Abd al-Baqi) », « Numéros à vérifier » retiré. |
| `bon-caractere-merci` | « Sunan Abi Dawud 4811 (sahih, al-Albani) ; Jami' at-Tirmidhi 1954 (hasan sahih, at-Tirmidhi) ». « Jazak Allahu khayran » : « Jami' at-Tirmidhi 2035 (hasan) » ; note : « a fait le plus bel éloge », jugement « hasan jayyid gharib » (at-Tirmidhi), hasan (Dar as-Salam) ; « jugé authentique » et « à vérifier » retirés. |
| `croire-allah-unique` | **Ajout** de « Sourate al-An'am (6), verset 83 » (l'histoire dit « Ibrahim voulait leur montrer la vérité »). Note d'al-Ikhlas : traduction Hamidullah d'as-Samad et sens d'as-Sa'di séparés ; « Il n'a besoin de personne » signalé au comité. |
| `coran-al-ikhlas` | « Sahih al-Bukhari 5013 » ; « Sahih al-Bukhari 7375 ; Sahih Muslim 813 ». |
| `coran-adam` | Sources inchangées (la source de « le premier homme » reste au comité). |
| `pratique-invocation-repas` | « Sahih al-Bukhari 5376 ; Sahih Muslim 2022a » ; « Sahih Muslim 2734a ». |
| `bon-caractere-partager` | « Sahih al-Bukhari 13 ; Sahih Muslim 45a » ; « Sahih al-Bukhari 2486 ; Sahih Muslim 2500 ». |
| `creation-soleil-lune` | 36:38-40 : note séparée en traduction Hamidullah mot pour mot (« détermination », « palme vieillie », « vogue dans une orbite ») puis mots de l'histoire selon as-Sa'di (« par décret » retiré). |
| `sira-chez-halima` | « Sahih Muslim 162c », « Numéro à vérifier » retiré. |
| `bon-caractere-03-verite` (pilote) | « Sahih Muslim 2607a », « Référence à vérifier par le comité » retiré ; « Sahih Muslim 208a (208 chez Fu'ad 'Abd al-Baqi) » ; Ibn Hicham : chapitre de la reconstruction de la Kaaba et appui al-Hakim 1683 (al-Wadi'i). |
| `arabe-02-lettre-ba`, `arabe-lettre-ta`, `arabe-lettre-tha`, `arabe-voyelles` | Rien à changer. |
| `coran-souleymane-fourmi` | Non touchée (consigne). |

`assets/quran/cites/versets.json` : 6:83 ajouté par `tools/versets_cites.py` (paquet quran-json 3.1.2, rien de tapé). Sa traduction Hamidullah sera ajoutée à `traduction_fr.json` par le workflow `sources-coran` (le test le tolère d'ici là) ; la note de la leçon ne cite donc pas le verset entre guillemets.

## Non fait (hors consigne : histoire ou comité)

- `sira-naissance` : « Plus tard, le Prophète ﷺ jeûnait le lundi » (1162b ne le dit pas en toutes lettres) et le retour de `#q`.
- `sira-chez-halima` : retour de `#r1` qui nomme les Banu Sa'd.
- `pratique-proprete` : « c'est la Sunna » et la mission des mains avant le repas.
- Traductions de sens des hadiths, du'a, as-Samad, « le premier homme » : au comité.

## Vérifications

JSON valides (leçons, lots) ; règles de `test/lessons_test.dart` refaites en Python (phrases ≤ 15 mots, histoire, 2 à 4 choix, un seul correct) : 0 erreur ; chaque référence coranique a son texte dans `versets.json` ; `python3 tools/test_sources_coran.py` : OK ; `python3 tools/fiches.py` lancé. `flutter test` n'a pas pu être lancé (Flutter absent de l'environnement).
