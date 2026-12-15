# Lot « Ne pas se moquer » (bon-caractere-ne-pas-se-moquer, niveau 3 · jeune arbre)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (17 : 16 `verifie`, 1 `a_verifier`). Questions : `questions.json` (14 nouvelles, b01 à b14) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Ibn Mas'ud et le siwak | **sunnah.com/ahmad:3991 illisible ici** (erreur du site). Texte et jugement relus sur [tohed.com, Musnad Ahmad 3991](https://en.tohed.com/hadith/musnad-ahmad/3991) | « أَنَّهُ كَانَ يَجْتَنِي سِوَاكًا مِنَ الْأَرَاكِ وَكَانَ دَقِيقَ السَّاقَيْنِ، فَجَعَلَتِ الرِّيحُ تَكْفَؤُهُ، فَضَحِكَ الْقَوْمُ مِنْهُ … وَالَّذِي نَفْسِي بِيَدِهِ، لَهُمَا أَثْقَلُ فِي الْمِيزَانِ مِنْ أُحُدٍ ». Jugement (Dar as-Salam) : sahih li-ghayrihi, isnad hasan, appui : Ahmad 920 ('Ali). Ibn 'Uthaymin : « ثابت » ([dorar](https://dorar.net/h/Ptt4lsGl)) |
| Allah regarde les cœurs | [muslim:2564b](https://sunnah.com/muslim:2564b) et [2564c](https://sunnah.com/muslim:2564c) (livre 45 hadith 41-42) | 2564b : « لاَ يَنْظُرُ إِلَى أَجْسَادِكُمْ وَلاَ إِلَى صُوَرِكُمْ وَلَكِنْ يَنْظُرُ إِلَى قُلُوبِكُمْ » ; 2564c : « … قُلُوبِكُمْ وَأَعْمَالِكُمْ ». La phrase de la leçon réunit les deux |
| Al-Hujurat 49:11 | `traduction_fr.json` (Hamidullah) | « Qu'un groupe ne se raille pas d'un autre groupe : ceux-ci sont peut-être meilleurs qu'eux … ne vous lancez pas mutuellement des sobriquets (injurieux) » |

## Références de la leçon à corriger
1. Ahmad 3991 : la note dit « vérifié sur sunnah.com » et « sahih li ghayrihi par Chu'ayb al-Arna'out » ; relu ici sur une autre copie (édition Dar as-Salam, même jugement). Préciser l'édition (al-Risala / Dar as-Salam) et le comité relit sunnah.com.
2. Muslim 2564 → « Muslim 2564b (corps) et 2564c (actes) ».
3. « Auprès d'Allah » pour « dans la Balance » (فِي الْمِيزَانِ) : choix pour l'âge, à valider.

## Sensibilités
- **Description physique d'un compagnon** (« des jambes très fines ») : dans l'histoire, mais jamais une réponse ni un énoncé de question ici. b12 évite tout lien entre le corps du camarade et Ibn Mas'ud.
- « La Balance », le serment : non redits, non questionnés.
- Aucune culpabilisation : aucune situation où l'enfant s'est moqué ; il voit, il refuse, il console.

## Questions existantes
- `#q` (situation) : fait 11 + 13, 07. Conforme.
- `#r1` (quoi) : fait 05 + 06. **À réécrire** : la question demande le contenu d'une parole du Prophète ﷺ ; les mauvaises réponses (« le plus gros rocher », « un grand palmier ») lui prêtent une parole fausse (règle du 14 décembre ; précédent : `bon-caractere-respecter-parents#r1` au niveau 2). Proposition :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 2,
    "prompt": "Des gens ont ri de 'Abdallah ibn Mas'oud. Le Prophète ﷺ a dit : auprès d'Allah, ses jambes pèsent plus lourd qu'Ouhoud.",
    "vrai": true,
    "feedback": "C'est vrai ! Allah regarde nos cœurs et nos actions, pas nos corps."
  }
  ```
  Si elle est acceptée : `rattacher` → faits 05, 06, `vrai-faux` (clé libre). Le plus proche : b10 (0,42, sous le seuil).
- `#r2` (vrai-faux) : fait 07. Conforme.

## Refus
« Plus lourd que quoi ? » et toute « complète » sur la parole du Prophète ﷺ ou sur « Allah regarde nos… » (mauvaises réponses = paroles fausses) ; « Qu'est-ce qu'un siwak ? » (déjà `pratique-proprete#b03`) ; « Pourquoi des gens ont-ils ri ? » (la réponse serait la description physique) ; un vrai/faux « Allah ne regarde pas nos corps… » (c'est `#r2` mot pour mot) ; « Complète : je ne me moque de… » (pas de mauvaise réponse correcte en français) ; une situation « Hier, tu as ri d'un camarade » (culpabilisante) ; fait 10 (« ils sont peut-être meilleurs que nous ») : `a_verifier`, pas de question.

## Répartition (14 questions de révision)
vrai-faux 7 (50 % ; 6 vrai, b14 faux sur une conduite), situation 4 (28 %), qui, quoi, sens 1 chacun · difficulté 1 : 4, 2 : 6, 3 : 4. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot3p/verifier.py` : **OK** (répétitions comprises). Plus proches, sous le seuil (énoncé 0,41-0,44, réponse « vrai ») : b02 ~ `sira-04-al-amin#b01`, `bon-caractere-respecter-parents#b10`, b08 ; b08 ~ `bon-caractere-merci#b08` ; b10 ~ `#r1` proposée. Versement testé hors dépôt (17 faits, 14 questions, 3 rattachées).

## Points pour le comité
- [ ] Ahmad 3991 : jugement et édition (voir plus haut) ; sunnah.com à relire.
- [ ] Fait 09 et b08 : les surnoms qui blessent (49:11) viennent d'un retour de la question de la leçon, pas de l'histoire.
- [ ] Fait 10 (`a_verifier`) : « ceux dont on se moque sont peut-être meilleurs » (49:11) : le garder pour la révision ?
- [ ] « Jambes très fines » dans l'histoire : description physique d'un compagnon (règle « aucun visage ni description physique »).
- [ ] `#r1` : réécriture proposée ci-dessus. Traductions de sens (agent Sources).
