# Banque, étape 5 : lot « Ayyoub le patient » (`coran-ayyoub`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4. Fichiers : `faits.json` (18 faits : 17 `verifie`, 1 `a_verifier`), `questions.json` (12 questions de révision, b01 à b12 ; `#q`, `#r1`, `#r2` rattachées).*

**Règle suivie :** la maladie sans aucun détail qui fait peur. Elle est dite une fois (fait 04, `sensible`) et n'est jamais questionnée pour elle-même : ni plaies, ni corps, ni durée chiffrée, ni la mort des siens (as-Sa'di), ni « le Diable m'a infligé… » (38:41), ni récit non authentique. Les questions portent sur la patience, l'invocation, la réponse d'Allah et la guérison.

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| al-Anbiya 21:83-84 | Hamidullah : « Et Job, quand il implora son Seigneur : "Le mal m’a touché. Mais Toi, tu es le plus miséricordieux des miséricordieux  !" » ; « Nous l’exauçâmes, enlevâmes le mal qu’il avait, lui rendîmes les siens et autant qu’eux avec eux… » | Conforme (Hamidullah a deux espaces avant « ! ») |
| as-Sa'di sur 21:83-84 | [sura21-aya83](https://quran.ksu.edu.sa/tafseer/saadi/sura21-aya83.html) : « ابتلاه، ببلاء شديد، فوجده صابرا راضيا عنه » ; « ومكث مدة طويلة » ; [sura21-aya84](https://quran.ksu.edu.sa/tafseer/saadi/sura21-aya84.html) : « فاستجاب الله له » ; « رددنا عليه أهله وماله » | Appuie « pendant longtemps », « resté patient », « une famille et beaucoup de biens ». As-Sa'di décrit aussi la maladie et la mort des siens : **jamais repris** |
| Sad 38:41-44 | « Et rappelle-toi Job, Notre serviteur… » ; « Frappe [la terre] de ton pied: voici une eau fraîche pour te laver et voici de quoi boire. » ; « Et Nous lui rendîmes sa famille et la fîmes deux fois plus nombreuse… » ; « Oui, Nous l’avons trouvé vraiment endurant. Quel bon serviteur ! » | Conforme |
| as-Sa'di sur 38:42-44 | [sura38-aya42](https://quran.ksu.edu.sa/tafseer/saadi/sura38-aya42.html) : « لينبع لك منها عين تغتسل منها وتشرب » ; « فذهب عنه الضر، وشفاه اللّه تعالى » ; sur 38:44 : « ابتليناه بالضر العظيم، فصبر لوجه اللّه تعالى » | « Une source a jailli » et « il a guéri » : conformes |
| Sahih al-Bukhari 5641 | [sunnah.com/bukhari:5641](https://sunnah.com/bukhari:5641) : une seule page pour 5641 et 5642 ; Kitab al-Marda, livre 75 hadith 2 ; Abu Sa'id al-Khudri et Abu Hurayra. « حَتَّى الشَّوْكَةِ يُشَاكُهَا، إِلاَّ كَفَّرَ اللَّهُ بِهَا مِنْ خَطَايَاهُ » | Exact |

## Références de la leçon à corriger

1. **« Ayyoub était un prophète. »** : aucune source de la leçon ne le dit (21:83 et 38:41 l'appellent « Notre serviteur »). Ajouter an-Nisa 4:163 ou al-An'am 6:84 (traduction Hamidullah à récupérer par `tools/sources_coran.py`). Fait 02 `a_verifier`.
2. **« Il a perdu beaucoup de choses. »** et **« pendant longtemps »** : ajouter « sens selon as-Sa'di sur 21:83 » à la note de 21:83-84.
3. **« Une source d'eau fraîche a jailli ! »** : Hamidullah dit « voici une eau fraîche » ; « source » (عين) vient d'as-Sa'di sur 38:42 : l'ajouter à la note.
4. **Al-Bukhari 5641** : écrire « 5641-5642 (une seule page sur sunnah.com ; livre 75 hadith 2) ».
5. Citation de 21:83 dans l'histoire : apostrophe droite (« m'a ») au lieu de « m’a » : typographie, au comité.

## Choix faits pour les faits

- 12 faits de Coran et de tafsir : « Notre serviteur », prophète (à vérifier), famille et biens d'avant, très malade longtemps (`sensible`, jamais questionné seul), patient, l'invocation (mot pour mot), Allah a répondu, frapper la terre du pied, la source pour se laver et boire, la guérison, la famille rendue et encore autant, « vraiment endurant. Quel bon serviteur ! ».
- 1 fait de hadith (l'épine, conseil aux parents) ; 2 faits de vocabulaire (endurant, sabr) ; 3 faits de conduite (malade à la maison, la mission, une sortie annulée).
- **Non retenus** : 38:41 2e partie (le Diable), 38:44 début (le faisceau et le serment), ce que dit as-Sa'di de la maladie, « قيل » sur la famille ramenée.

## Questions (12)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02 | b03, b04, b05, b06 | b07, b08, b09 | 9 (75 %) |
| situation | b11 | b12 |  | 2 |
| sens |  | b10 |  | 1 |
| **Total** | **3** | **6** | **3** | **12** |

- Les 9 vrai/faux sont « vrai ». Aucune question à choix sur ce qu'a vécu ou fait Ayyoub, ni sur ce qu'Allah a fait jaillir.
- Le sens (b10) porte sur le mot « endurant », sans l'attribuer à quelqu'un dans l'énoncé ; mauvaises réponses neutres (« Très rapide », « Très grand »…).
- La question « Que veut dire sabr ? » n'est pas écrite : elle existe déjà dans `coran-nouh-arche#b14`. Une situation « puzzle » a été changée (vélo) : trop proche de `coran-nouh-arche#b12`.
- Rattachées : `#q` → faits 16, 06 (`situation`) ; `#r1` → faits 09, 08 (`quoi`) ; `#r2` → faits 12, 05 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** (« Tu es malade… Que fais-tu, comme Ayyoub ? ») : gardée. Les mauvais choix sont des gestes d'enfant ; « Je refuse mon médicament » reste simple, sans discussion médicale.

**`#r1`** : ses mauvaises réponses (« Un arbre plein de fruits », « Un coffre plein d'or ») changent ce qu'Allah a fait jaillir pour un prophète. Proposition, vraie :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Une source d'eau fraîche a jailli pour Ayyoub. Il s'y est lavé, et il en a bu.",
  "vrai": true,
  "feedback": "C'est vrai. Et Ayyoub a guéri."
}
```

Fait 09 (et 08), type `vrai-faux`. Aucune question b n'a cette clé : **rien à retirer**. Ressemblance avec b05 (« frapper la terre de son pied ») : sous 0,45.

**`#r2`** (« Nous l'avons trouvé vraiment endurant ») : gardée ; citation exacte, apostrophe droite au lieu de « l’avons » (typographie).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'est-ce qui a jailli ? » / « Avec quoi a-t-il frappé ? » (quoi) | Miracle changé en mauvaise réponse. |
| « Combien de temps a-t-il été malade ? » | Aucune durée dans les textes ; peur. |
| Toute question sur la maladie, ce qu'il a perdu, sa famille disparue | Peur. |
| « Qu'a dit Ayyoub à Allah ? » (parole) | Invocations fausses prêtées à un prophète. |
| « Que peux-tu dire à Allah quand tu es malade ? » (situation) | Mauvais choix = paroles adressées à Allah. |
| « Que veut dire sabr ? » | Déjà dans `coran-nouh-arche`. |

## Questions dont je doute

1. **b03** : l'invocation complète (17 mots en deux phrases, chacune sous 15) ; difficulté 2.
2. **b09** (l'épine efface des fautes) : du conseil aux parents ; rassure, ne parle pas de punition.
3. **b10** (« endurant ») : mot de l'histoire ; « Très pressé » est presque le contraire (retour qui le dit).

## Vérification par script

Même script que `croire-rahman-rahim/notes.md` (hors dépôt) : tout passe ; l'invocation et 38:44 trouvées mot pour mot dans Hamidullah (deux espaces réduites à une avant « ! »). Répétitions : **aucune**, réécriture comprise. Les plus proches : b10 / `coran-ibrahim-pere#b10` (0,60, réponses différentes), b11 / `coran-nouh-arche#b11` (0,51, réponses différentes). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Fait 02 (`a_verifier`) : source de « Ayyoub était un prophète » (4:163 ou 6:84) à ajouter.
- [ ] Fait 04 `sensible` : la maladie dite une fois, jamais questionnée seule.
- [ ] Réécriture de `#r1`.
- [ ] Typographie des citations (« m’a », « l’avons »).
- [ ] Traductions de sens d'as-Sa'di et du hadith écrites par l'agent.
