# Banque, étape 5 : lot « Le rêve de Youssouf » (`coran-reve-youssouf`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (13 faits, tous `verifie`), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| Yusuf 12:4-6 | `traduction_fr.json` (Hamidullah écrit « Joseph », « Jacob ») : v. 4 « Ô mon père ! J'ai vu [en songe], onze étoiles, et aussi le soleil et la lune ; je les ai vus prosternés devant moi. » ; v. 5 « "Ô mon fils, dit-il, ne raconte pas ta vision à tes frères car ils monteraient un complot contre toi… » ; v. 6 « Ainsi ton Seigneur te choisira… » | Conforme |
| Sens selon as-Sa'di | quran.ksu.edu.sa : sur **12:4** « فأوَّلها يعقوب » et « فكانت هذه الرؤيا مقدمة لما وصل إليه يوسف عليه السلام من الارتفاع في الدنيا والآخرة » ; sur 12:6 « يصطفيك ويختارك » (rien sur ce que Ya'qoub a compris) | « Ya'qoub comprend que le rêve annonce un rang élevé » : c'est sur **12:4**, pas 12:6 |
| Bukhari 7044 | [sunnah.com/bukhari:7044](https://sunnah.com/bukhari:7044) : livre 91, hadith 58, Abu Qatada. « الرُّؤْيَا الْحَسَنَةُ مِنَ اللَّهِ » ; « فَلاَ يُحَدِّثْ بِهِ إِلاَّ مَنْ يُحِبُّ » ; « فَلْيَتَعَوَّذْ بِاللَّهِ مِنْ شَرِّهَا » | Exact |
| Muslim 2262 | [sunnah.com/muslim:2262](https://sunnah.com/muslim:2262) : livre 42, hadith 8, Jabir. « وَلْيَسْتَعِذْ بِاللَّهِ مِنَ الشَّيْطَانِ ثَلاَثًا وَلْيَتَحَوَّلْ عَنْ جَنْبِهِ الَّذِي كَانَ عَلَيْهِ » | Exact |

## Références de la leçon à corriger (`sources` du JSON)

1. Note de 12:4-6 : « Sens selon le tafsir d'as-Sa'di (Ya'qoub comprend que le rêve annonce un rang élevé) » : écrire « as-Sa'di sur 12:4 ». Même correction dans `docs/verification/coran-reve-youssouf.md` (phrase 5 : « selon as-Sa'di sur 12:6 »).
2. Histoire : « Ne raconte pas ta vision à tes frères… » entre guillemets : Hamidullah écrit « Ô mon fils, dit-il, ne raconte pas ta vision à tes frères car… ». Le « Ne » majuscule et les points de suspension sont une coupe : typographie à trancher par le comité (même cas que 19:42 au niveau 2).
3. Histoire : « Au matin, il l'a raconté à son père » : « au matin » n'est pas dans 12:4 (décor d'un moment précis). Proposition : « Il l'a raconté à son père. » « Une nuit » et « un jeune garçon » ne sont pas non plus dans 12:4-6 (fiche de vérification : « F, Yusuf 12:4 ») : au comité.

## Choix faits pour les faits

- 7 faits de fond (Coran) : fils de Ya'qoub, le rêve (onze étoiles, soleil, lune), la prosternation, raconté à son père, « ne raconte pas ta vision à tes frères » (mot pour mot), « ton Seigneur te choisira », le nom de la sourate. 1 fait de tafsir : le rêve annonçait un haut rang (as-Sa'di sur 12:4).
- 4 faits de hadith : le beau rêve vient d'Allah, se raconte à ceux qu'on aime, après un mauvais rêve on demande la protection d'Allah, on se tourne de l'autre côté.
- 1 fait de conduite (13) : raconter son beau rêve à quelqu'un qu'on aime (sert à `#q` réécrite).
- **Les frères** : seulement « ne raconte pas ta vision à tes frères ». Jamais questionnés : le complot (12:5), le Diable ennemi de l'homme, la jalousie, le puits, la suite. Rien qui les humilie.
- **Non retenus** : ce que représentent les étoiles (selon as-Sa'di : les frères, la mère, le père) ; l'interprétation des rêves (12:6) ; « on ne raconte pas un mauvais rêve » et le crachotement (7044) ; « trois fois » (2262).

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02, b07 | b03, b08, b09 | b05, b06 | 8 (73 %) |
| combien | | b04 | | 1 |
| situation | | b10 | b11 | 2 |
| **Total** | **3** | **5** | **3** | **11** |

- Les 8 vrai-faux sont « vrai ». Aucune mauvaise réponse ne prête une parole à Youssouf, à Ya'qoub ou au Prophète ﷺ ; dans les situations, les mauvais choix sont des gestes de l'enfant.
- Rattachées : `#q` → fait 10 (`quoi`) ; `#r1` → faits 02, 03 (`quoi`) ; `#r2` → fait 05 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** : l'énoncé commence par « D'après le Prophète ﷺ » ; ses mauvaises réponses (« À des gens qu'on ne connaît pas », « À personne : on le garde ») lui prêtent un enseignement faux (règle du 14 décembre). Proposition :

```json
{
  "prompt": "Ce matin, tu te souviens d'un beau rêve. À qui le racontes-tu ?",
  "choices": [
    {"text": "À quelqu'un que j'aime", "correct": true, "feedback": "Oui ! Le Prophète ﷺ a dit : un beau rêve se raconte à ceux qu'on aime."},
    {"text": "À un inconnu dans la rue", "correct": false, "feedback": "Le Prophète ﷺ a dit de bien choisir. À qui le raconte-t-on ?"},
    {"text": "À n'importe qui", "correct": false, "feedback": "Pas à n'importe qui ! À qui raconte-t-on un beau rêve ?"}
  ]
}
```

Fait 13 (et 10), type `situation`. Aucune clé du lot n'est prise.

**`#r1`** : ses mauvaises réponses (« Des arbres, des montagnes et la mer », « Des oiseaux, des moutons et des chameaux ») changent ce que Youssouf a dit avoir vu (12:4 est sa parole). Proposition, vrai/faux VRAI :

```json
{"type": "vrai_faux", "difficulte": 2, "prompt": "Youssouf a rêvé : onze étoiles, le soleil et la lune se prosternaient devant lui.", "vrai": true,
 "feedback": "C'est vrai. Un rêve étonnant : un signe d'Allah."}
```

Fait 02, type `vrai-faux`. **Si elle est acceptée, retirer b03** (même clé).

**`#r2`** : vrai-faux **faux** qui prête à Ya'qoub, un prophète, la parole contraire de la sienne (« Ya'qoub a dit à Youssouf de raconter son rêve à ses frères »). Proposition, même fait et même type, mot pour mot dans Hamidullah :

```json
{"type": "vrai_faux", "difficulte": 3, "prompt": "Ya'qoub a dit à son fils : « ne raconte pas ta vision à tes frères ».", "vrai": true,
 "feedback": "C'est vrai. Ya'qoub lui a dit de garder son rêve."}
```

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Pourquoi Ya'qoub a-t-il dit de ne pas le raconter aux frères ? » | Le complot : peur, et les frères mis en cause. |
| « Que représentent les étoiles ? » | Pas dans la leçon (as-Sa'di). |
| « Qu'a dit Ya'qoub à Youssouf ? » (parole) | Paroles prêtées à un prophète en mauvaises réponses. |
| « D'où vient un beau rêve ? » (quoi) | Mauvaises réponses = enseignement faux prêté au Prophète ﷺ ; écrite en vrai-faux (b08). |
| « Combien de fois demande-t-on la protection ? » | « Trois fois » n'est pas dans la leçon. |
| Vrai-faux « Après un mauvais rêve, on se tourne de l'autre côté » | Même savoir que b11 ; on garde la situation. |
| Tout ce qui raconte un mauvais rêve | Peur. |

## Questions dont je doute

1. **b04** (« combien d'étoiles ? », mauvaises réponses Sept, Dix, Douze…) : un nombre faux dans ce que Youssouf a vu. Je le classe « détail neutre » (comme un vrai-faux « faux » permis), mais 12:4 est une parole de Youssouf : **au comité**. Si refusée, la retirer sans la remplacer.
2. **b06** (« annonçait un haut rang ») : tafsir d'as-Sa'di, plus abstrait ; difficulté 3.
3. **b10-b11** : un mauvais rêve, dit simplement, sans contenu ; les retours ramènent au geste qui rassure.

## Vérification par script

Même script que `croire-les-livres/notes.md` : tout passe ; « ne raconte pas ta vision à tes frères » trouvé mot pour mot dans Hamidullah. Répétitions : **aucune**, réécritures comprises (la plus proche : b01 / b05, 0,42). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Réécritures de `#q`, `#r1` et `#r2` (le vrai-faux « faux » sur Ya'qoub).
- [ ] b04 (combien d'étoiles) : nombre faux en mauvaise réponse sur la vision d'un prophète.
- [ ] Histoire : « au matin », « une nuit », « un jeune garçon » (absents de 12:4-6) ; typographie de la citation de 12:5.
- [ ] as-Sa'di : 12:4 et non 12:6.
- [ ] Traductions de sens des hadiths et d'as-Sa'di écrites par l'agent.
