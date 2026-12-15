# Banque, étape 5 : lot « Les livres révélés » (`croire-les-livres`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (12 faits : 11 `verifie`, 1 `a_verifier`), `questions.json` (9 questions de révision, b01 à b09 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| al-Ma'ida 5:44-46 | `traduction_fr.json` : v. 44 « Nous avons fait descendre la Thora dans laquelle il y a guide et lumière. » ; v. 46 « Et Nous lui avons donné l’Évangile » (lui = « Jésus, fils de Marie »). as-Sa'di sur 5:44 (quran.ksu.edu.sa) : « على موسى بن عمران » | Conforme : le verset 44 ne nomme pas Moussa, c'est as-Sa'di |
| an-Nisa 4:163 | « et Nous avons donné les Psaumes (Az-Zabûr) à David. » | Conforme (citation de la note exacte) |
| ash-Shu'ara 26:192-194 | v. 193 « l’Esprit fidèle est descendu avec cela. » ; as-Sa'di sur 26:193 : « وهو جبريل عليه السلام » | Conforme |
| al-Isra 17:106 | « Et Nous l’avons fait descendre graduellement. » | Conforme |
| al-Hijr 15:9 | « …c'est Nous qui en sommes gardien . » ; as-Sa'di : « وحفظ الله ألفاظه من التغيير فيها والزيادة والنقص » | Conforme (« ni ajout ni perte » : bien dit par as-Sa'di) |
| Muslim, hadith de Jibril | [sunnah.com/muslim:8a](https://sunnah.com/muslim:8a) : livre 1, hadith 1, 'Umar. « أَنْ تُؤْمِنَ بِاللَّهِ وَمَلاَئِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ… » | Numéro **8** exact (8a sur sunnah.com) |

Les textes arabes et français des versets sont copiés par script depuis `assets/quran/cites/` ; hadiths relus sur sunnah.com, tafsir sur quran.ksu.edu.sa.

## Références de la leçon à corriger (`sources` du JSON)

1. Hadith de Jibril : écrire « Sahih Muslim 8 (8a sur sunnah.com, livre 1 hadith 1) » et retirer « à vérifier par le comité ».
2. « Le Coran, le dernier livre » : aucune source de la leçon ne le porte. `docs/verification/croire-les-livres.md` renvoie à al-Ahzab 33:40 (« le dernier des Prophètes »), absente des `sources`. Ajouter 33:40 (ou le texte choisi par le comité).
3. Note de 5:44-46 : préciser que le nom de Moussa vient d'as-Sa'di (« على موسى بن عمران »), le verset dit « Nous avons fait descendre la Thora ».
4. `docs/verification/croire-les-livres.md`, phrase 9 : elle cite « Et Allah a dit : c'est Nous qui le gardons. » ; l'histoire dit maintenant « Et Allah dit dans le Coran que c'est Lui qui le garde. » Mettre la fiche à jour.

## Choix faits pour les faits

- 10 faits de fond : les quatre paires livre-prophète (01-04), Jibril (06, tafsir), « petit à petit » (07), Allah garde le Coran (08), protégé de tout changement (09, as-Sa'di), la foi aux livres (10), « à certains, un livre » (11).
- Fait 05 « le Coran est le dernier livre » : **`a_verifier`** (déduction de 33:40, source absente de la leçon) ; aucune question écrite dessus.
- 1 fait de conduite (12) : ranger le Coran avec soin (conseil aux parents), sans rien sur les ablutions pour le toucher (fiqh).
- **Non retenus** : « guide et lumière » (5:44, 46 : pas dans l'histoire) ; les feuillets d'Ibrahim et de Moussa ; ce que sont devenus les livres d'avant (point déjà ouvert au comité).

## Questions (9)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02, b04 | b03, b05, b07 | b06, b08 | 8 (89 %) |
| situation | b09 | | | 1 |
| **Total** | **4** | **3** | **2** | **9** |

- Les 8 vrai-faux sont « vrai ». **Aucune question à choix ne relie un livre à un prophète** : chaque mauvaise réponse donnerait un livre au mauvais prophète. D'où 89 % de vrai-faux (règle du 14 décembre).
- Rattachées : `#q` → fait 04 (`quoi`) ; `#r1` → fait 02 (type **`qui`**, au lieu de `quoi` : « Quel prophète… ? ») ; `#r2` → faits 07, 06 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** et **`#r1`** : leurs mauvaises réponses donnent un livre au mauvais prophète (« La Tawrat » pour le Prophète Muhammad ﷺ ; « Moussa », « 'Issa » pour le Zabour). Les retours corrigent tout de suite, mais la consigne est de n'en écrire aucune.

**`#q`** (question de la leçon). Toute question à choix sur « quel livre ? » garde ce défaut ; je propose une question à deux choix, vraie.

```json
{
  "prompt": "Allah a donné le Coran au Prophète Muhammad ﷺ. Est-ce vrai ?",
  "choices": [
    {"text": "C'est vrai", "correct": true, "feedback": "Oui ! Le Coran, le dernier livre, qu'Allah garde."},
    {"text": "C'est faux", "correct": false, "feedback": "Écoute encore l'histoire : quel livre le Prophète ﷺ a-t-il reçu ?"}
  ]
}
```

Fait 04, type `vrai-faux`. **Si elle est acceptée, retirer b04** (même clé). Réserve du Pédagogue : à deux choix, la question devient facile (critère « question évidente »). Autre voie, à trancher par l'administrateur : garder `#q` telle quelle (les mauvaises réponses sont de vrais livres, et chaque retour dit à qui il a été donné).

**`#r1`** : vrai/faux VRAI.

```json
{"type": "vrai_faux", "difficulte": 2, "prompt": "Allah a donné le Zabour à Dawoud.", "vrai": true,
 "feedback": "C'est vrai. À Dawoud le Zabour, à Moussa la Tawrat, à 'Issa l'Injil."}
```

Fait 02, type `vrai-faux`. **Si elle est acceptée, retirer b03** (même clé).

`#r2` (Jibril, petit à petit) : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Quel livre a reçu Moussa / 'Issa / Dawoud ? » (qui, quoi, associe) | Mauvaises réponses = un livre donné au mauvais prophète. |
| Vrai-faux « faux » : « Moussa a reçu l'Injil » | Phrase fausse sur un prophète et un livre. |
| « Qui apportait le Coran au Prophète ﷺ ? » | Déjà croire-les-anges b03 (répétition) ; autres anges en mauvaises réponses. |
| « Le Coran est descendu petit à petit » (vrai-faux) | Même savoir que `#r2`. |
| « Croire aux livres fait partie de notre foi » | Répétition avec croire-les-anges b02 ; réécrite (b07, « Un musulman croit aux livres… »). |
| « Quel est le dernier livre ? » / « Qui garde le Coran ? » (choix) | Mauvaises réponses fausses sur un livre ou sur Allah ; fait 05 `a_verifier`. |
| L'intrus (Tawrat, Zabour, Injil, Jibril) | Les mauvais choix diraient qu'un livre révélé n'en est pas un. |
| Situation « Ton cousin dit qu'un homme a écrit le Coran » | Phrase de mécréance dans un choix. |

## Questions dont je doute

1. **b06** (« Le Coran est protégé de tout changement. ») : tiré d'as-Sa'di sur 15:9 ; fidèle à « Personne ne peut le changer » (histoire).
2. **b09** (ranger le Coran) : conduite tirée du conseil aux parents, pas de l'histoire.

## Vérification par script

Script de travail hors dépôt (même contrôle que les lots du niveau 2, plus : ﷺ après « Muhammad », citations entre « » cherchées dans Hamidullah, énoncés « D'après… » refusés) : JSON valide, 15 mots au plus par phrase, clés (fait principal, type) uniques avec `#q`, `#r1`, `#r2`, 1 bonne et 5 mauvaises réponses avec retour, faits cités existants et `verifie`. Répétitions (trigrammes, énoncé ≥ 0,45 et réponse ≥ 0,5) contre tous les lots écrits, les questions et révisions de toutes les leçons et `assets/arabe/questions.json` : **aucune**. Les plus proches : b01 / b02 (0,41, deux paires différentes). Les réécritures proposées ont aussi été testées : aucune répétition. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Fait 05 (`a_verifier`) : source de « le Coran est le dernier livre » (33:40 ou autre), à ajouter à la leçon.
- [ ] Réécritures de `#q` (deux choix, ou garder) et `#r1` (vrai-faux).
- [ ] 89 % de vrai-faux (aucune autre forme sûre pour les paires livre-prophète).
- [ ] Fait 12 / b09 : ranger le Coran « à sa place, avec soin », sans parler des ablutions.
- [ ] Traductions de sens d'as-Sa'di et du hadith de Jibril écrites par l'agent.
