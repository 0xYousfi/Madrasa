# Lot « Respecter ses parents » (bon-caractere-respecter-parents, niveau 2 · pousse)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (17 : 16 `verifie`, 1 `a_verifier` ; 9 de fond, 8 de conduite). Questions : `questions.json` (13 nouvelles, b01 à b13) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 5971 | [sunnah.com/bukhari:5971](https://sunnah.com/bukhari:5971) : livre 78 hadith 2, Abu Hurayra, chapitre « مَنْ أَحَقُّ النَّاسِ بِحُسْنِ الصُّحْبَةِ » | Exact : « مَنْ أَحَقُّ النَّاسِ بِحُسْنِ صَحَابَتِي » ; « أُمُّكَ » trois fois, puis « ثُمَّ أَبُوكَ » |
| Sahih Muslim 2548 | [sunnah.com/muslim:2548a](https://sunnah.com/muslim:2548a) : livre 45 hadith 1, chapitre « بِرِّ الْوَالِدَيْنِ » | Exact ; écrire **2548a** (sunnah.com) ou 2548 ('Abd al-Baqi) |
| Al-Isra 17:23-24 | `traduction_fr.json` (Hamidullah) | « (marquez) de la bonté envers les père et mère … ne leur dis point : “Fi ! ” Et ne les brusque pas, mais adresse-leur des paroles affectueuses. » |
| As-Sa'di sur 17:23 | quran.ksu.edu.sa (tafsir as-Sa'di) | « وهذا أدنى مراتب الأذى نبه به على ما سواه » (« ouf » = le plus bas degré du tort) ; paroles affectueuses : « بلفظ يحبانه … بكلام لين حسن » |

## La famille (consigne)
- Aucune question, réponse ni retour ne dit « tes deux parents » : les situations mettent en scène **Papa ou Maman, un à la fois**. Le hadith (« ta mère… ton père ») est questionné comme un récit, jamais comme la famille de l'enfant.
- **Papi et Mamie** : le verset et le hadith parlent du père et de la mère. L'extension aux grands-parents est un avis de savants, pas le texte : fait 17 (« On est doux aussi avec Papi et Mamie ») mis `a_verifier`, sans question. Si le comité l'accepte, deux situations sont prêtes : « Papi raconte une histoire que tu connais déjà. Que fais-tu ? » (« Je l'écoute gentiment jusqu'au bout ») ; « Mamie te demande de lui apporter son verre d'eau, en plein jeu. Que fais-tu ? » (« Je lui apporte avec le sourire »).
- **Pas de culpabilisation** : un « pfff » échappé se répare (b07 : « Ça arrive. Dire pardon, ça répare. ») ; les retours ne parlent ni de punition ni de Maman fâchée.

## Références de la leçon à corriger
1. « Numéros (Bukhari 5971, Muslim 2548) à vérifier » : retirer ; écrire « Sahih al-Bukhari 5971 ; Sahih Muslim 2548a ».
2. 17:23-24 : rien de neuf ; point « ouf » / « Fi ! » déjà ouvert (la leçon garde la transcription du mot arabe أُفّ).

## Questions existantes : réécriture proposée (non modifiée)
**`#r1`** : « Combien de fois le Prophète ﷺ a-t-il dit « ta mère » ? » (« Une fois », « Dix fois »). Les mauvaises réponses prêtent au Prophète ﷺ une parole fausse, et « une fois » changerait l'enseignement (la mère au même rang que le père) ; « dix fois » est absurde. Proposition (format de la leçon), même fait (02), type `combien` inchangé :
```json
{
  "type": "choix",
  "difficulte": 2,
  "prompt": "Dans la phrase à retenir de « Respecter ses parents », combien de fois dit-on « ta mère » ?",
  "choices": [
    {"text": "Trois fois", "correct": true, "feedback": "Oui ! Ta mère, ta mère, ta mère, puis ton père."},
    {"text": "Une fois", "correct": false, "feedback": "Plus que ça ! Redis doucement la phrase à retenir."},
    {"text": "Deux fois", "correct": false, "feedback": "Un peu plus ! Redis doucement la phrase à retenir."}
  ]
}
```
(Ressemblance avec l'actuel `#r1` : énoncé 0,37. Les autres questions existantes sont conformes : `#q` (quoi, fait 05), `#r2` (vrai-faux, fait 03).)

## Refus
« La quatrième fois, qu'a répondu le Prophète ﷺ ? » en choix (« ton frère », « ton maître »… = paroles fausses prêtées au Prophète ﷺ) ; « Le Coran dit de ne pas les… ? » à compléter (mauvaises réponses = phrases fausses prêtées au Coran) ; vrai/faux « faux » sur le verset ou le hadith ; un 2e vrai/faux sur « trois fois ta mère » (répète `#r2` et la réécriture de `#r1`) ; l'invocation de 17:24 (« Fais-leur, à tous deux, miséricorde ») : belle, mais hors histoire et « à tous deux » : proposée au comité pour une autre leçon ; « Il faut obéir en tout » (faux : pas d'obéissance dans ce qui déplaît à Allah) ; « On peut soupirer quand on est fatigué » comme mauvaise réponse nouvelle (soupirer seul n'est pas un « ouf » : à moitié vrai).

## Répartition (13 questions de révision)
situation 7 (53 %), vrai-faux 3 (23 %, tous « vrai »), sens 2, qui 1 · difficulté 1 : 5, 2 : 4, 3 : 4. Plus de 25 % accepté pour les leçons de conduite.

## Vérification par script
`verifier.py` (hors dépôt) : **OK**. Plus proches, non bloquants : b07 ~ `bon-caractere-merci#b04` (énoncé 0,38, réponse 0,56) ; b09 ~ `sira-04-al-amin#b01` (énoncé 0,38, « vrai ») ; b09 ~ b10 (énoncé 0,35, « vrai »). Versement testé hors dépôt : 17 faits, 13 questions, 3 rattachées.

## Points pour le comité
- [ ] Fait 17 (`a_verifier`) : Papi et Mamie dans birr al-walidayn ? Deux situations prêtes (ci-dessus).
- [ ] « ouf » (transcription de أُفّ) contre « Fi ! » (Hamidullah) : faits 05, 06 et b13.
- [ ] Fait 06 (b13) : « le plus petit mot qui fait de la peine » vient d'as-Sa'di, pas de l'histoire (qui dit « même un petit soupir »).
- [ ] Faits 07, 08 (b10, b11) : « ne pas brusquer », « paroles affectueuses » viennent du texte complet du verset déjà cité.
- [ ] Réécriture de `#r1` (ci-dessus).
- [ ] Traduction de sens de « حُسْنِ صَحَابَتِي » (« sa bonté », dit la leçon ; « bonne compagnie » mot à mot).
