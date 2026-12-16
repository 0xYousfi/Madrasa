# Banque, étape 5 : lot « Les 6 piliers de la foi » (`croire-six-piliers`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (13 faits, tous `verifie`), `questions.json` (12 questions de révision, b01 à b12 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| Sahih Muslim 8 | [sunnah.com/muslim:8a](https://sunnah.com/muslim:8a) : Kitab al-Iman, livre 1 hadith 1, 'Umar ibn al-Khattab. Arabe relu : « رَجُلٌ شَدِيدُ بَيَاضِ الثِّيَابِ شَدِيدُ سَوَادِ الشَّعَرِ » ; « وَلاَ يَعْرِفُهُ مِنَّا أَحَدٌ » ; « فَأَسْنَدَ رُكْبَتَيْهِ إِلَى رُكْبَتَيْهِ » ; « أَنْ تُؤْمِنَ بِاللَّهِ وَمَلاَئِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ وَالْيَوْمِ الآخِرِ وَتُؤْمِنَ بِالْقَدَرِ خَيْرِهِ وَشَرِّهِ » ; « فَإِنَّهُ جِبْرِيلُ أَتَاكُمْ يُعَلِّمُكُمْ دِينَكُمْ » | Exact. Écrire **8a** (sunnah.com), livre 1 hadith 1 |
| al-Baqara 2:285 | Hamidullah (`traduction_fr.json`) : « tous ont cru en Allah, en Ses Anges, à Ses Livres et en Ses Messagers (en disant): “Nous ne faisons aucune distinction entre Ses Messagers.” » | Conforme. Sens d'as-Sa'di non relu ici |

## Références de la leçon à corriger

1. Muslim 8 : écrire « Sahih Muslim 8a (sunnah.com ; Kitab al-Iman, livre 1 hadith 1) ».
2. 2:285 : la note dit « Sens selon as-Sa'di » ; passage d'as-Sa'di non relu dans ce lot (au comité, ou à relever).
3. Histoire : « Il s'est assis tout près du Prophète ﷺ » est fidèle (« ses genoux contre ses genoux »). Rien d'autre à corriger.

## Choix faits pour les faits

- 10 faits du hadith de Jibril (six piliers, la liste, le destin pilier, le visiteur, personne ne le connaissait, assis tout près, sa question sur la foi, c'était Jibril, venu apprendre la religion, islam 5 / foi 6) ; 2 faits de 2:285 ; 1 fait de vocabulaire (iman).
- **Non retenus** : les questions sur l'ihsan et sur l'Heure (pas dans la leçon ; l'Heure peut inquiéter) ; « aucune trace de voyage » ; le nom de 'Umar (absent de l'histoire) ; « le bien comme le mal » du destin (laissé à `croire-destin`, jamais questionné).
- Fait 12 (« aucune distinction entre les messagers ») : texte complet du verset cité ; `ne_dit_pas` bloque l'idée « tous au même rang » (2:253).

## Questions (12)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b03, b04 | b06, b07, b10 | b05, b08, b11 | 9 (75 %) |
| intrus |  | b02 |  | 1 |
| situation |  | b09 |  | 1 |
| sens | b12 |  |  | 1 |
| **Total** | **4** | **5** | **3** | **12** |

- Les 9 vrai/faux sont « vrai ». L'intrus b02 : la bonne réponse est « Faire la prière » (pilier de l'islam) ; les six mauvaises sont les vrais piliers de la foi, avec le retour « C'est bien un pilier de la foi » : aucune phrase fausse.
- b09 : les mauvaises réponses sont des nombres faux dits par un copain, pas par Allah ni par le Prophète ﷺ.
- Rattachées : `#q` → faits 01, 02 (`combien`) ; `#r1` → fait 08 (`qui`) ; `#r2` → fait 06 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** (« Combien y a-t-il de piliers de la foi ? ») : gardée. « Cinq » et « Trois » sont des nombres faux, mais ne sont prêtés ni à Allah ni au Prophète ﷺ ; le retour de « Cinq » fait la différence avec l'islam.

**`#r1`** (« Qui était l'homme aux habits très blancs ? ») : gardée (un marchand, Abou Bakr : rien d'indigne, retours qui guident).

**`#r2`** : vrai/faux **faux** qui prête à Jibril un geste qu'il n'a pas fait (« s'est assis loin… au fond »). Proposition, vraie :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "L'homme aux habits très blancs s'est assis tout près du Prophète ﷺ.",
  "vrai": true,
  "feedback": "C'est vrai : genoux contre genoux, pour lui poser ses questions."
}
```

Fait 06, type `vrai-faux` (inchangé). Aucune question b n'a cette clé : **rien à retirer**.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| Un vrai/faux par pilier (« Croire aux anges est un pilier… ») | Six énoncés presque pareils, même réponse : répétitions. Remplacés par l'intrus b02. |
| « Quel est le sixième pilier de la foi ? » | Laissé au lot `croire-destin` (son histoire le dit). |
| « Complète : en Ses anges, en Ses livres, en Ses … » | Parole du Prophète ﷺ complétée par un mot faux. |
| « Qu'est venu faire Jibril ? » (quoi) | Mauvaises réponses = actes prêtés à un ange ; écrit en vrai/faux (b06). |
| Questions sur l'Heure, l'ihsan, le « mal » du destin | Hors leçon ; peur ou débat. |

## Questions dont je doute

1. **b05** (habits et cheveux) : description d'un ange sous forme humaine ; elle est dans le hadith et dans l'histoire, mais à regarder (règle « aucune description »).
2. **b11** (« aucune distinction ») : sens d'as-Sa'di à relire ; mot « distinction » un peu difficile au niveau 5.
3. **b12** proche de `sira-jeune-berger#b04` par l'énoncé (« Que veut dire le mot… », 0,71), réponses différentes.

## Vérification par script

Script hors dépôt (`/home/claude/build5/verif.py`, même contrôle que les niveaux 1 à 4) : JSON valide, 15 mots au plus, ﷺ, citations dans Hamidullah, clés uniques (réécriture comprise), 1 bonne et 5-6 mauvaises, faits `verifie`. Répétitions contre tous les lots présents (niveau 5 compris), le pilote, toutes les leçons et `assets/arabe/questions.json` : **aucune** (b03/b05 se répétaient au premier jet : réécrites).

## Points pour le comité

- [ ] Réécriture de `#r2` (faux → vrai).
- [ ] Fait 04 / b05 : description du visiteur (Jibril) gardée ?
- [ ] Fait 12 : « aucune distinction entre les messagers » (sens d'as-Sa'di sur 2:285 à relire).
- [ ] Traductions de sens du hadith écrites par l'agent.
