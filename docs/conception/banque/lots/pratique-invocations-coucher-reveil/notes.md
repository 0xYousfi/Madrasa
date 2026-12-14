# Lot « Les invocations du coucher et du réveil » (pratique-invocations-coucher-reveil, niveau 2 · pousse)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (8, tous `verifie`). Questions : `questions.json` (9 nouvelles, b01 à b09) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Main sous la joue | [sunnah.com/bukhari:6314](https://sunnah.com/bukhari:6314) : livre 80 hadith 11, Hudhayfa | Exact : « إِذَا أَخَذَ مَضْجَعَهُ مِنَ اللَّيْلِ وَضَعَ يَدَهُ تَحْتَ خَدِّهِ ». « Main droite, joue droite » n'est que dans le **titre du chapitre**, pas dans le hadith. Formule du soir ici : « اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا » |
| « Bismika Allahoumma » (ordre des mots de la leçon) | [sunnah.com/bukhari:6324](https://sunnah.com/bukhari:6324) : livre 80 hadith 21, Hudhayfa | Exact : « بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا » ; réveil : « الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا، وَإِلَيْهِ النُّشُورُ » |
| Autres versions | [bukhari:6312](https://sunnah.com/bukhari:6312) (Hudhayfa, livre 80 hadith 9 : « بِاسْمِكَ أَمُوتُ وَأَحْيَا », sans « Allahoumma ») ; [bukhari:6325](https://sunnah.com/bukhari:6325) (Abu Dharr : « اللَّهُمَّ بِاسْمِكَ ») | Les trois formes sont authentiques ; la leçon suit 6324 |
| Az-Zumar 39:42 | `traduction_fr.json` (Hamidullah) ; as-Sa'di relu (quran.ksu.edu.sa) : le sommeil, « الموتة الصغرى » | Exact, mais **non questionné** (voir sensibilités) |

**Invocations en arabe** : seulement les deux formules de la leçon, dans son orthographe (« Bismika Allahoumma amoutou wa ahya », « al-hamdou lillahi lladhi ahyana »). Le « … » de la leçon est gardé : la fin (« ba'da ma amatana wa ilayhi n-nouchour ») n'est pas questionnée.

## Sensibilités
- **Mort et sommeil** : « le sommeil ressemble à une petite mort » (39:42), « je meurs », « après nous avoir fait mourir », « an-nouchour » (la résurrection) ne sont jamais des réponses ni des énoncés : questions vues au coucher par des 6-7 ans. Le sens questionné (b04) s'arrête à « avec Ton nom, ô Allah ».
- **Autres invocations du coucher** (Bismika rabbi, Allahou akbar 34 fois, Soubhan Allah, al-hamdou lillah 33 fois…) : jamais des mauvaises réponses (à moitié vraies).
- **Main droite** : aucune question « quelle main ? » (pas dans le texte).

## Références de la leçon à corriger
1. Remplacer « Sahih al-Bukhari, hadith de Hudhayfa … Numéro (6314) à vérifier » par : « Sahih al-Bukhari 6314 (main sous la joue) ; Sahih al-Bukhari 6324 (formule « Bismika Allahoumma… ») ; Hudhayfa ». La note cite « Bismika Allahumma » : c'est le texte de 6324 ; 6314 dit « Allahumma bismika ».
2. Az-Zumar 39:42 : rien à changer ; signaler au Pédagogue que la phrase « Le sommeil ressemble à une petite mort » peut inquiéter au coucher (non questionnée ici).

## Questions existantes
- `#q` (parole) : fait 07 (conduite du réveil) + 04, 05. Conforme.
- `#r1` (ou-quand) : fait 01. Mauvaises réponses « Sur son cœur », « Sur son front » : gestes prêtés au Prophète ﷺ, mais détails neutres (ni parole ni enseignement) : gardée ; à signaler à l'administrateur.
- `#r2` (vrai-faux) : fait 02. Conforme.
- Aucune réécriture à proposer.

## Refus
Toute question « Quand le Prophète ﷺ disait-il… ? » ou « Qu'a dit le Prophète ﷺ au réveil ? » en choix (mauvaises réponses = paroles ou moments faux prêtés au Prophète ﷺ) : remplacées par des « Quand dit-on… ? » et « Le soir, tu dis… » (conduite de l'enfant) ; un vrai/faux « Au réveil, le Prophète ﷺ disait… » (répète `#r2` : énoncé proche, même réponse « vrai ») ; une situation « Tu te réveilles, que dis-tu ? » (même bonne réponse que `#q`) ; une situation « main sous la joue » (même réponse que `#r1`) ; « Qui a rapporté ces invocations ? » (Hudhayfa n'est pas dans l'histoire) ; « Bismillah » ou « Allahou akbar » comme mauvaises réponses au coucher (voir sensibilités) ; une question sur la sieste (le texte dit « la nuit »).

## Répartition (9 questions de révision)
complete 2, sens 2, ou-quand 2, vrai-faux 2 (1 vrai, 1 faux sur une conduite), situation 1 : aucun type au-dessus de 25 % · difficulté 1 : 3, 2 : 3, 3 : 3.

## Vérification par script
`verifier.py` (hors dépôt) : **OK** (mêmes contrôles que les autres lots, répétitions comprises). Plus proches, non bloquants : b07 ~ b09 (énoncé 0,73, réponses « Le soir, en se couchant » / « faux ») ; b05 ~ `pratique-invocation-repas#b09` (énoncé 0,60, réponse 0,38) ; b04 ~ `pratique-bismillah#r1` (énoncé 0,58, réponse 0,42). Versement testé hors dépôt : 8 faits, 9 questions, 3 rattachées.

## Points pour le comité
- [ ] Traductions de sens des deux formules (« avec Ton nom, ô Allah », « louange à Allah, qui nous a rendu la vie ») : celles de la leçon, à fixer.
- [ ] Fait 05 : la leçon traduit « بَعْدَ مَا أَمَاتَنَا » par « après le sommeil » : choix pour l'âge, à valider (non questionné).
- [ ] « Dhikr = se souvenir d'Allah » (fait 08) et prononciations : Enseignant d'arabe.
- [ ] `#r1` : gestes faux (cœur, front) prêtés au Prophète ﷺ comme mauvaises réponses : acceptables ?
