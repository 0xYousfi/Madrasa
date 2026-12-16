# Lot de révision : « Lire des mots du Coran » (`arabe-mots-coran`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 5 (arbre en fruits), après « Les voyelles longues » sur le chemin : l'enfant connaît les 28 lettres, les trois voyelles, le soukoun, la chadda et les voyelles longues. 14 faits, 19 questions (b01 à b19). `#q` (quoi, fait 04), `#r1` (sens, fait 01), `#r2` (vrai-faux, fait 05) rattachées.*

## Vérifications

- **Texte du mushaf** (`assets/quran/114.json`, `1.json`) : قُلۡ (114:1, soukoun en petite tête de خ), بِرَبِّ (114:1) et رَبِّ seul (1:2), مَلِكِ (114:2). Les questions affichent ces formes exactes ; l'histoire, elle, écrit قُلْ (écriture d'école).
- **Sens, traduction Hamidullah** (`assets/quran/cites/traduction_fr.json`) : 114:1 « Dis : "Je cherche protection auprès du Seigneur des hommes. » ; 114:2 « Le Souverain des hommes, ». قُلۡ = « Dis », رَبِّ = « Seigneur » : conformes. **مَلِكِ = « le Souverain »** chez Hamidullah, « Roi » dans l'histoire : les faits et les questions disent « le Souverain, le Roi » (voir « Questions existantes »).
- **Aucun faux sens prêté à un mot du Coran** : les questions de sens font choisir le mot (b01, b02 : رَبِّ, مَلِكِ parmi des mots vus, chaque retour donne le vrai sens de l'autre mot) ou sont des vrai-faux VRAIS (b03 à b05). Aucun vrai-faux FAUX sur un mot du Coran.
- **Ne pas confondre** مَلِكِ (114:2, ma-li-ki, « le Souverain ») et مَٰلِكِ (1:4, avec un petit alif, « Maître ») : aucune question ne parle de la Fatiha pour مَلِكِ ; « maaliki » n'est jamais proposé en choix.
- Faits 06 et 07 (an-Nas commence par قُلۡ ; رَبِّ y est écrit بِرَبِّ) : texte complet de la source déjà citée (114:1-2). Ils précisent la mission (trouver les mots dans le mushaf). Le sens de بِ seul n'est jamais demandé.

## Répartition

vrai-faux 6 (32 %, tous vrais), quoi 4, sens 2, lis 2, combien 2, pourquoi 2, situation 1. Difficultés 8 / 6 / 5.
- vrai-faux dépasse 25 % : accepté pour le Coran (décisions du 14 décembre et des niveaux 2 et 3), c'est la forme sûre pour un sens.
- 19 questions, pas plus : la leçon n'apprend que trois mots. Le reste serait une répétition ou un nouveau mot.

## Ce qui n'est pas écrit, et pourquoi

- « Que veut dire مَلِكِ / رَبِّ ? » avec des sens en mauvais choix : refusé (consigne : jamais un faux sens pour un mot du Coran, même en mauvais choix). Remplacé par « Quel mot veut dire… ? ».
- Lire قُلۡ, « Pourquoi qoul et pas qoulou ? », « قُلۡ est le premier mot d'al-Ikhlas » : déjà dans arabe-soukoun-chadda (b06, b07, b12).
- « Quelle sourate commence par قُلۡ ? » : al-Ikhlas, al-Kafirun, al-Falaq et an-Nas commencent toutes par قُلۡ.
- Intrus « Quel mot n'est pas dans an-Nas ? » : la leçon n'a que trois mots d'an-Nas, pas assez de mauvais choix honnêtes.
- Complète « Lettre par lettre, je … le Coran » : répétait arabe-syllabes b14 (« Syllabe par syllabe, je… l'arabe », réponse « Lis ») ; remplacé par b17 (« Comment le lis-tu ? » → « Lettre par lettre »).
- Une question sur ce qu'on voit dans le mushaf avec des formes fausses (« رَبِّ sans sa chadda ») : retirée, trop proche d'un texte du Coran modifié. Seul le vrai-faux VRAI b15 reste.
- Rien sur أَعُوذُ, إِلَٰهِ, ٱلنَّاسِ : pas dans la leçon (voir « Au Scénario »).

## Questions existantes

- **`#r1` à réécrire** (mushaf, Hamidullah, et le retour parle d'al-Ikhlas dans une leçon sur an-Nas) :
  ```json
  {
    "type": "choix",
    "difficulte": 2,
    "prompt": "Que veut dire قُلۡ (qoul) ?",
    "choices": [
      { "text": "Dis !", "correct": true, "feedback": "Oui ! Le premier mot de la sourate an-Nas." },
      { "text": "Seigneur", "correct": false, "feedback": "Seigneur, c'est رَبِّ ! Et قُلۡ ?" },
      { "text": "Le Souverain", "correct": false, "feedback": "Le Souverain, le Roi, c'est مَلِكِ ! Et قُلۡ ?" }
    ]
  }
  ```
- `#q`, `#r2` : conformes.

## Au Scénario et au comité

- **Histoire** : « **مَلِكِ** : ma-li-ki : Roi » → « **مَلِكِ** : ma-li-ki : le Souverain, le Roi » (Hamidullah 114:2 : « Le Souverain des hommes »). Même correction dans `mots.json` (sens de مَلِكِ : « le Souverain, le Roi »).
- **Conseil aux parents faux depuis le nouveau chemin** : « Le mot « an-Nas » utilise l'alif long, qui viendra plus tard. » Or « Les voyelles longues » vient maintenant **avant** cette leçon. Proposé : « Le mot « an-Nas » a un alif long, déjà vu. Son ال viendra au niveau suivant. »
- **Mission** : dans le mushaf, رَبِّ est écrit بِرَبِّ. Proposé d'ajouter au conseil : « Dans le mushaf, رَبِّ est collé à un petit بِ : بِرَبِّ. Et le soukoun de قُلۡ a la forme d'une petite tête de خ. »
- **Au comité** : la consigne « mots du Coran écrits comme dans le mushaf » et la décision « écriture d'école dans les leçons » se contredisent pour قُلۡ / قُلْ. Ce lot suit le mushaf ; l'histoire garde l'écriture d'école. À trancher.
- Possible ajout futur (nouveau mot, donc pas ici) : أَعُوذُ (114:1, « je cherche protection »), lisible avec la voyelle longue وُ ; ذ est dit « d » par la voix française.

## Pour l'Architecte

- `sens_revises` (`ateliers.json`) : ajouter **رَبِّ** et **مَلِكِ** (b01, b02 demandent leur sens), pour que l'atelier a15 ne les tire plus en « sens ».

## Voix arabe (en attente, non écrites)

- Le Coran ne passe jamais par la voix de synthèse : toute écoute d'an-Nas (« Écoute le verset : quel est le premier mot ? », « Quel mot entends-tu après قُلۡ ? ») attend la récitation humaine découpée verset par verset.
- **La chadda ne s'entend pas avec la voix française** (« rabbi » / « rabi ») : b06, b18, b19 se lisent des yeux ; aucun choix « rabi » n'est proposé.
- قُلۡ : ق est dit « k » ; aucun choix ne joue sur ق / ك. `#q`, l'histoire (« qoul », « rab-bi », « ma-li-ki ») : à réenregistrer avec la voix arabe.

## Vérification par script

Même script que « Les voyelles longues » : JSON, phrases de 15 mots au plus, clés uniques, 5 ou 6 mauvaises réponses avec retour, faits `verifie` de niveau 5, aucun vrai-faux FAUX sur le Coran, ressemblance par PostgreSQL contre toute la banque connue et à l'intérieur du lot : aucune répétition. Paire proche gardée : b05 ~ creation-fourmi-abeille b01 (énoncé 0,42, « veut dire », autre sourate, autre fait). Versement essayé hors du dépôt et chargé dans une base de test : sans erreur, 19 questions « à valider ».
