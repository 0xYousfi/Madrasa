# Banque, étape 5 (pilote) : questions de révision de « Dire la vérité »

*Agents Scénario et Pédagogue, 14 décembre 2026. Leçon `bon-caractere-03-verite`. Questions : `questions.json` (24 questions, réserve « révision », ids b01 à b24). La question de la leçon (`#q`) et les deux révisions déjà dans la leçon (`#r1`, `#r2`) sont rattachées à leurs faits, sans changement de texte.*

## Répartition

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total | Part |
| --- | --- | --- | --- | --- | --- |
| vrai-faux | 3 (b01, b03, b08) | 2 (b15, b16) | 4 (b21-b24) | 9 | 38 % |
| situation | 2 (b04, b05) | 4 (b12, b13, b14, b20) | 2 (b18, b19) | 8 | 33 % |
| quoi | 2 (b06, b07) | 1 (b11) | 1 (b17) | 4 | 17 % |
| qui | 1 (b02) | | | 1 | 4 % |
| sens | | 1 (b09) | | 1 | 4 % |
| parole | | | 1 (b10) | 1 | 4 % |
| **Total** | **8** | **8** | **8** | **24** | |

- Vrai-faux : 3 « vrai », 6 « faux ». Les 6 « faux » portent tous sur une conduite d'enfant, jamais sur Allah ni sur le Prophète ﷺ.
- Faits utilisés comme fait principal : 01, 04, 07, 08, 09, 10, 11, 12, 13, 14, 16, 17, 18, 19. Fait 04 ajouté comme appui aux situations et aux « quoi » de conduite ; fait 02 ajouté à b01 (son retour dit « le digne de confiance »).
- Chaque question à choix : 1 bonne réponse et 5 mauvaises (6 pour b17).
- Vérifié par script : JSON valide, 15 mots au plus par phrase (élisions comptées comme deux mots), clés (fait, type) uniques et différentes de `#q`, `#r1`, `#r2`, faits tous `verifie` (aucun 05, 06, 15), ids dans l'ordre.

## La règle des 25 % : impossible à tenir ici (au-delà de 12 questions)

Vrai-faux (38 %) et situation (33 %) dépassent 25 %. Cause : 12 faits sur les 16 utilisables sont des **conduites**. Une conduite se questionne honnêtement en situation, en vrai-faux, ou en « quoi » (la règle redite), mais pas en « qui », « parole », « où », « combien ». Pour une même conduite, situation et « quoi » auraient la même bonne réponse : c'est une répétition, donc un seul des deux par fait. Les faits de fond (01, 02, 03, 04, 07) ne donnent que 3 questions sûres hors vrai-faux (b02, b09, b10, plus b17).

Avec trois grands types et seulement 3 ou 4 questions d'autres types, le plafond de 25 % limite le lot à **12 questions** environ. Deux voies pour le porteur du projet :
1. **Accepter l'exception** pour les thèmes de conduite (bon caractère) : je la recommande, la variété vient des 14 faits différents.
2. **Garder un sous-lot conforme de 12** : b01, b15, b21 (vrai-faux) ; b05, b12, b18 (situation) ; b06, b11, b17 (quoi) ; b02 (qui), b09 (sens), b10 (parole). Chaque type à 25 % au plus ; diff. 1 : 4, diff. 2 : 4, diff. 3 : 4.

Je n'ai pas étiqueté des « Que réponds-tu ? » en « parole » pour faire baisser les chiffres : ce serait une situation déguisée.

## Ce que j'ai refusé d'écrire, et pourquoi

| Question écartée | Raison |
| --- | --- |
| Faits 05, 06, 15 | Consigne (Paradis au comité ; siddiq et rapportage à vérifier). |
| « Qui a dit que le Prophète ﷺ n'avait jamais menti ? » (03, qui) | Mauvaises réponses à moitié vraies : Khadija a dit qu'il disait vrai ; un roi lointain (Héraclius) a entendu Abou Soufyan dire qu'il ne mentait pas. |
| « Qu'ont dit les gens de sa tribu ? » (03, parole) ; « Qu'est-ce qu'ils ne l'avaient jamais vu faire ? » (03, quoi) | Impossible de trouver 5 mauvaises réponses ni indignes, ni à moitié vraies, ni absurdes (« le plus riche », « le plus fort » : inventions sur le Prophète ﷺ). |
| « Quel surnom avait le Prophète ﷺ ? » (01 ou 02, quoi) | Les autres surnoms possibles sont à moitié vrais : « siddiq » (dit de prophètes dans le Coran), « amin » (dit de Moussa, Youssouf, des messagers, de Jibril, d'Abou 'Oubayda). |
| « Al-Amin veut dire le plus fort » (02, vrai-faux « faux ») | Phrase fausse sur le surnom du Prophète ﷺ ; et (02, sens) est déjà pris par `#r1`. |
| « Qui a enseigné que dire la vérité mène au bien ? » (04, qui) | Les autres prophètes ont aussi enseigné la vérité : mauvaises réponses défendables. |
| Mauvaise réponse « Vers la richesse », « Vers la tranquillité », « Vers la joie » (b10) | Défendables par d'autres hadiths (vente bénie des marchands sincères ; « la vérité est tranquillité », at-Tirmidhi) ou par le Paradis (fait 05). |
| « Sidq » contre « Tawba » ou « Amana » (b17) | Trop proches du sens (reconnaître son erreur ; la confiance) : discutables au comité. |
| « J'attends de ne plus avoir peur » (b04), « C'est presque rangé » (b19), « Je dis que je suis fatigué » (b20) | Peuvent être vraies ou justes : à moitié vraies. |
| « Complète : je dis la vérité, même quand j'ai… » | Type « complete » : niveau 2 et plus, évité comme demandé. |
| Une 2e question par fait de conduite en « quoi » | Même bonne réponse que la situation du même fait : répétition. |

## Questions dont je doute

1. **b02 (qui, al-Amin)** : sans doute facile ; les mauvaises réponses (maman, grand-père, oncle du Prophète ﷺ, Halima, son mari) supposent les leçons sira de la graine. « L'oncle » n'arrive qu'après cette leçon sur le chemin (`sira-01-orphelin`).
2. **b01 (vrai-faux al-Amin)** : énoncé très proche du début de `#r1` (« Le Prophète ﷺ était surnommé « al-Amin ». Que veut dire ce surnom ? »). La bonne réponse diffère (vrai / « le digne de confiance ») : pas une répétition au sens de la base, mais à regarder.
3. **b10 (parole, « vers le bien »)** : les mauvaises réponses prêtent au Prophète ﷺ un enseignement faux (« vers la force »). Rien d'indigne, mais à signaler au comité (règle du 10 décembre, point 4, par analogie).
4. **b07 (message de Papa pour Maman)** : reprend le fait 18 tel quel ; il ne suppose pas que l'enfant vit avec ses deux parents (un message passe aussi entre deux maisons), mais à vérifier avec `docs/histoire/famille.md`. Mauvaise réponse « On le garde pour soi » : pas un mensonge, plutôt un oubli ; gardée car clairement fausse.
5. **b18 (tache sur le canapé)** : « Je frotte la tache sans rien dire » est très tentante (frotter est bien) ; le retour le reconnaît. « Je le dirai si Maman me le demande » : fausse seulement par le fait 11 (« sans attendre qu'on le découvre »).
6. **b20 (faux malade)** : la bonne réponse se repère (toutes les autres parlent d'avoir mal) ; mise en difficulté 2.
7. **b08 (vrai-faux peinture)** : redit presque la situation b13 ; même fait sous une autre forme, comme prévu par la répétition espacée.
8. **b21** : « on peut mentir » est cadré (« peur de se faire gronder ») pour ne pas dire « on ne ment jamais » (mensonge pour réconcilier permis, al-Bukhari 2692).
9. **Niveau** : la consigne dit niveau 1 (« graine »), mais `assets/path.json` place la leçon dans « la pousse ». Rien ne change pour ces questions (types de niveau 1, 2 mauvaises réponses tirées), mais à corriger quelque part.
10. Toutes les traductions de sens (al-Amin, sidq, « mène vers le bien ») restent à fixer par le comité ; si elles changent, ces questions passent en « à revoir ».
