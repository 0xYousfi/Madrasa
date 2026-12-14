# Lot de révision : « La lettre ت (ta) » (`arabe-lettre-ta`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 14 décembre 2026. Niveau 1, 20e étape : lettres connues ا ب ت. 10 faits, 11 questions (b01 à b11). `#q`, `#r1` (type `complete` gardé), `#r2` rattachées.*

## Vérifications

- 95:1 relu dans `assets/quran/95.json` (« وَٱلتِّينِ وَٱلزَّيۡتُونِ », sourate « At-Tin », التين) ; Hamidullah : « Par le figuier et l'olivier ! ». Fait 9 : `source_type` « coran ».
- تِين : la figue et le figuier. La leçon dit « la figue » : gardé. « L'olive » n'est jamais une mauvaise réponse (même verset).
- تَمْر : nom collectif (« les dattes » dans `mots.json`, « la datte » dans la leçon) : à harmoniser ; « les dattes » n'est jamais une mauvaise réponse.
- Transcription : la leçon écrit « tin », `mots.json` « tine » (pour la voix) : on garde « tin ».

## Répartition

vrai-faux 5 (45 % ; 3 vrais, 2 faux), sens 2, situation 2, quoi 2. Difficultés 3 / 5 / 3. Aucun « faux » sur la sourate ni sur le Coran.

## Ce qui n'est pas écrit

- Fabriqué : nom et écoute de ت, nombre et place des points, « par quelle lettre commence تَمْر » (`#q`).
- « ت a plus de points que ب » : trop proche de a02-21 (« ث a plus de points que ت », vrai). Remplacé par b02 (« ب et ت ont le même nombre de points », faux).
- **Devinette à proposer** : « Je suis une barque avec deux points dessus. Qui suis-je ? » (ت) : 2 mauvaises réponses connues seulement (ب, ا). Déjà fabriquée dans l'atelier a02.

## Points pour le comité

1. `sens_revises` : ajouter تَمْر et تِين (`#r2` demande déjà تِين).
2. b07 : « La datte » est une mauvaise réponse plausible (elle commence aussi par ت) ; son retour l'explique.

## Voix arabe

Rien ne dépend d'un son mal dit (ta, tamr, tin : bien dits). En attente : « Écoute : تَمْر ou تِين ? ».
