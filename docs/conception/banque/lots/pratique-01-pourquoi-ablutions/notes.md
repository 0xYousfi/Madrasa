# Lot « Pourquoi faire les ablutions ? » (pratique-01-pourquoi-ablutions, niveau 2 · pousse)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (13 : 12 `verifie`, 1 `a_verifier`). Questions : `questions.json` (10 nouvelles, b01 à b10) ; `#q` et `#r1` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Ma'ida 5:6 | `assets/quran/cites/traduction_fr.json` (Hamidullah, relevé du 2026-12-14) | « lavez vos visages et vos mains jusqu'aux coudes; passez les mains mouillées sur vos têtes; et lavez-vous les pieds jusqu'aux chevilles » ; « Allah ne veut pas vous imposer quelque gêne, mais Il veut vous purifier ». Cité mot pour mot dans les faits |
| Sahih Muslim 244 | [sunnah.com/muslim:244](https://sunnah.com/muslim:244) : livre 2 (at-Tahara) hadith 44, Abu Hurayra, chapitre « خروج الخطايا مع ماء الوضوء » | Exact. Relu : « خَرَجَ مِنْ وَجْهِهِ كُلُّ خَطِيئَةٍ », « مَعَ الْمَاءِ », « حَتَّى يَخْرُجَ نَقِيًّا مِنَ الذُّنُوبِ ». Le texte dit « toute faute », pas « petites » |

## Fiqh : ce qui est tenu à l'écart (consigne : rien de discuté entre écoles)
- **L'ordre** (tartib) : obligatoire chez les chafiites et les hanbalites, sunna chez les hanafites et les malikites. Le fait 09 (« dans un ordre précis », phrase de la leçon) est `a_verifier` et `sensible` : **aucune question sur l'ordre**, ni « que lave-t-on en premier ? » (le verset commence par le visage, la Sunna et la situation de la leçon par les mains : réponses à moitié vraies). L'ordre reste dans le jeu « Les ablutions dans l'ordre ».
- **Gestes** : seulement ceux du verset, tels que la leçon les enseigne (visage ; mains et bras jusqu'aux coudes ; mains mouillées sur la tête ; pieds jusqu'aux chevilles). Rien sur la part de la tête, les oreilles, les coudes inclus ou non, la bouche et le nez, le nombre de fois, l'intention, ce qui annule les ablutions, les chaussettes.
- **Mauvaises réponses écartées car à moitié vraies** : « jusqu'aux épaules », « jusqu'aux genoux » (prolonger le lavage est rapporté d'Abu Hurayra) ; « on lave la tête sous l'eau » (suffisant ou non : discuté) ; « du sable », « de la terre » (tayammum) ; « le cou », « le menton », « les oreilles » ; les sourates an-Nisa' et al-Baqara (purification, tayammum).

## Références de la leçon à corriger
1. Sahih Muslim 244 : retirer « Numéro à vérifier par le comité » (vérifié : livre 2 hadith 44).
2. La situation dit « Papa se lave les mains, le visage, les bras et les pieds » : la tête (essuyée) manque. Omission permise (déjà notée dans `docs/verification`), mais la mission demande de « nommer chaque partie lavée » : proposer d'ajouter « et passe ses mains mouillées sur sa tête » ? (au Scénario).

## Questions existantes
- `#q` (pourquoi) : fait 11 (propre devant Allah) + 10. Conforme : la raison est dite mot pour mot dans l'histoire (« Ainsi, on se présente propre devant Allah »), donc type « pourquoi » accepté au niveau 2.
- `#r1` : type corrigé **quoi → sens** (« Comment appelle-t-on les ablutions en arabe ? » est une question de vocabulaire, comme `pratique-bismillah#r1`). Fait 01.
- Aucune réécriture à proposer.

## Refus
« Que lave-t-on en premier ? » et toute question d'ordre (fiqh, voir plus haut) ; « Qui a enseigné que les fautes partent avec l'eau ? » (les autres prophètes ont aussi enseigné la purification : à moitié vrai) ; « Quelles fautes partent ? » (« petites » = commentaire) ; une situation « Papa te demande pourquoi il fait ses ablutions » (même bonne réponse que `#q`) ; « Que veut dire tahara ? » (déjà `pratique-proprete#b06`) ; « Avec quoi fait-on les ablutions ? » en choix (mauvaises réponses absurdes, ou « sable » à moitié vrai : remplacé par le vrai/faux b01) ; un « intrus » des parties lavées (la tête est essuyée, pas lavée : deux bonnes réponses possibles).

## Répartition (10 questions de révision)
vrai-faux 5 (50 %, tous « vrai »), quoi 4 (40 %), situation 1 · difficulté 1 : 4, 2 : 3, 3 : 3. Plus de 25 % pour vrai-faux et quoi : leçon de gestes et de textes (verset, hadith), qu'on ne questionne honnêtement qu'en vrai/faux VRAI ou sur un geste du verset (comme `pratique-proprete`, accepté). Un lot à 25 % tomberait à 5 questions.

## Vérification par script
`verifier.py` (hors dépôt) : **OK**. JSON valides ; phrases de 15 mots au plus (élisions = 2 mots) dans les faits, énoncés, réponses et retours ; ids dans l'ordre ; clés (fait principal, type) uniques avec `#q`, `#r1` ; 5 mauvaises réponses par choix, chacune avec son retour ; aucun fait `a_verifier` cité ; ﷺ après « Prophète » ; aucune répétition (énoncé ≥ 0,45 et réponse ≥ 0,5) avec tous les lots écrits, les révisions de toutes les leçons et `assets/arabe/questions.json`. Plus proches, non bloquants : b10 ~ `#r1` (énoncé 0,62, réponse 0 : vrai/faux contre le mot), b07 ~ `creation-eau-vie#r2` (énoncé 0,43). Versement testé hors dépôt : 13 faits, 10 questions, 2 rattachées.

## Points pour le comité
- [ ] Fait 09 (`a_verifier`) : « dans un ordre précis » (tartib discuté) ; aucune question tant que ce n'est pas tranché.
- [ ] Fait 12 et b09 : « Il veut vous purifier » vient du texte complet du verset, pas de l'histoire (elle dit « propre devant Allah »).
- [ ] Fait 10 : proposer pour plus tard le détail du texte complet de Muslim 244 (fautes des yeux avec le visage, des mains, des pieds) ?
- [ ] Mot « wudu' » : prononciation (Enseignant d'arabe) ; traduction de sens de Muslim 244 (agent Sources).
