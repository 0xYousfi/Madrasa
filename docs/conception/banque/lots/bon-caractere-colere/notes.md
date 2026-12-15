# Lot « Calmer sa colère » (bon-caractere-colere, niveau 4 · arbre en fleurs)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (19, tous `verifie` : 8 de fond, 2 de valeur, 9 de conduite). Questions : `questions.json` (18 nouvelles, b01 à b18) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| al-Bukhari 6116 | [sunnah.com/bukhari:6116](https://sunnah.com/bukhari:6116) : livre 78 hadith 143, Abu Hurayra | « أَوْصِنِي. قَالَ لاَ تَغْضَبْ. فَرَدَّدَ مِرَارًا، قَالَ لاَ تَغْضَبْ ». Exact |
| al-Bukhari 6114 | [sunnah.com/bukhari:6114](https://sunnah.com/bukhari:6114) : livre 78 hadith 141 | « لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِي يَمْلِكُ نَفْسَهُ عِنْدَ الْغَضَبِ ». Exact |
| al-Bukhari 6115 | [sunnah.com/bukhari:6115](https://sunnah.com/bukhari:6115) : livre 78 hadith 142, Sulayman ibn Surad | La formule est complète : « أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ » ; l'un des deux hommes « قَدِ احْمَرَّ وَجْهُهُ » (non questionné) |
| Abu Dawud 4782 | [sunnah.com/abudawud:4782](https://sunnah.com/abudawud:4782) : livre 43 hadith 10, Abu Dharr ; sahih (al-Albani, affiché) | « إِذَا غَضِبَ أَحَدُكُمْ وَهُوَ قَائِمٌ فَلْيَجْلِسْ فَإِنْ ذَهَبَ عَنْهُ الْغَضَبُ وَإِلاَّ فَلْيَضْطَجِعْ » |

Formule : écrite partout comme dans la leçon, « a'oudhou billahi mina ch-chaytani r-rajim ».

## Références de la leçon à corriger
1. Préciser les livres et numéros internes (al-Bukhari : livre 78, hadiths 141-143 ; Abu Dawud : livre 43 hadith 10). Rien d'autre : les quatre références sont justes.
2. Le sens de la formule (fait 07, b06) vient de la note de la source 6115 (« demander la protection d'Allah contre le Chaytane ») : l'histoire ne le dit pas. Au comité.

## Sensibilités
- **Ressentir la colère n'est pas une faute** (conseil aux parents) : aucune question ne culpabilise ; les situations montrent la colère qui monte, et ce qu'on en fait.
- **Sécurité** : si quelqu'un fait du mal à l'enfant, il ne tape pas et le dit à Papa ou Maman (faits 16, 17 ; b14, b15, b18). Aucune question ne lui demande de cacher un mal subi ; « Je garde ça pour moi » et « La cacher à tout le monde » sont des mauvaises réponses. Rien ne contredit `bon-caractere-garder-secret#b09` (même idée, b15 écrit pour ne pas le répéter).
- Les deux hommes qui s'insultent et le visage rouge (6115), « s'allonger » (4782) : non questionnés.
- Famille : `#q` dit « ton cousin » (choix du niveau 2, `docs/histoire/famille.md`) ; les questions b n'emploient que Papa, Maman, Papi, Mamie et « un copain ».

## Questions existantes
- `#q` (situation) : faits 11, 06, 08. Conforme.
- `#r1` : type deviné « qui », corrigé en **`quoi`** (la réponse est une conduite), faits 05, 04. **À réécrire** : « Qui est le vrai fort, d'après le Prophète ﷺ ? » ; les mauvaises réponses (« Celui qui gagne à la bagarre », « Celui qui crie le plus fort ») deviennent des enseignements faux prêtés au Prophète ﷺ (règle du 14 décembre ; précédent : pilote b10). Proposition :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 2,
    "prompt": "Le Prophète ﷺ a dit que le vrai fort se maîtrise quand il est en colère.",
    "vrai": true,
    "feedback": "C'est vrai ! Ce n'est pas celui qui gagne à la bagarre."
  }
  ```
  Si elle est acceptée : `rattacher` → faits 05, 04, `vrai-faux` (clé libre ; b03 est une situation sur le fait 05).
- `#r2` (vrai-faux) : faits 08, 06. Conforme.

## Refus
« Qui a demandé un conseil ? » (homme non nommé). « Combien de fois a-t-il redemandé ? » (pas de nombre). Un vrai/faux négatif « le fort n'est pas celui qui gagne à la bagarre » (négation). Toute situation « tu as tapé / tu as crié » (culpabilisante). « Bismillah » contre la colère comme bonne réponse (pas dans le texte). La première version de b15 (« Un enfant te fait mal à la récré… ») répétait `bon-caractere-garder-secret#b09` (0,55) : réécrite.

## Répartition (18 questions de révision)
situation 9 (50 %), vrai-faux 5 (28 % ; 3 VRAI, 2 FAUX sur des conduites), sens 2, quoi 1, complète 1 · difficulté 1 : 6, 2 : 7, 3 : 5. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot4pb/verifier.py` : **OK** (répétitions comprises, avec la réécriture proposée de `#r1`). Versement testé hors dépôt (19 faits, 18 questions, 3 rattachées).

## Points pour le comité
- [ ] `#r1` : réécriture en vrai/faux VRAI.
- [ ] Fait 07 et b06 : sens de « a'oudhou billah » pris dans la note de la source.
- [ ] Faits 16-17 et b14, b15, b18 : « le dire à Papa ou Maman » (mission ; sécurité de l'enfant).
- [ ] Traductions de sens (agent Sources).
