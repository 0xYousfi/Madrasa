# Lot de révision : « La lettre ا (alif) » (`arabe-01-lettre-alif`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 14 décembre 2026. Niveau 1 (graine), 3e étape du chemin : seule lettre connue, ا (avec le signe ء montré par la leçon). 14 faits, 16 questions (réserve révision, b01 à b16). `#q`, `#r1`, `#r2` rattachées sans changement de texte.*

## Vérifications (rôle Sources)

- Faits de langue relus sur la leçon et sur `assets/arabe/lettres.json` (alif : 0 point, « un bâton tout droit ») et `mots.json` (أَسَد « le lion », أُمّ « maman »). Voyelles relues : أَسَد, أُمّ (chadda), الله.
- La leçon demande « prononciation et voyelles à faire vérifier » : vérifié, rien à corriger. La note de la source peut le dire.
- Fait 14 (« l'arabe est la langue du Coran ») vient de la valeur de la leçon, pas de l'histoire. Appui possible (non cité dans la leçon, donc pas utilisé) : sourate Yusuf (12), verset 2.
- Fait 13 (tracer de haut en bas) vient de la mission.

## Répartition

| Type | d1 | d2 | d3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux (4 vrais, 4 faux) | b02, b06, b16 | b04, b08, b10 | b12, b14 | 8 (50 %) |
| quoi | b01, b15 | b03, b11, b13 | | 5 (31 %) |
| sens | b07, b09 | | | 2 |
| situation | | b05 | | 1 |

Plus de 25 % de vrai-faux : à ce point du chemin, l'enfant ne connaît qu'une lettre. Toute question à choix de lettres (devinette « Qui suis-je ? ») demanderait 5 lettres pas encore vues. Les « faux » portent sur l'alif, un mot ou un son, jamais sur Allah ni sur le Coran.

## Ce qui n'est pas écrit

- **Fabriqué par le moteur** (pas à écrire) : le nom de l'alif, l'écoute de la lettre, « par quelle lettre commence أَسَد » (c'est aussi `#q`), les points.
- « Le nom Allah commence par quelle lettre ? » : déjà l'atelier a01-13. b06 en fait un vrai-faux (autre réponse).
- « L'alif est la première lettre » en vrai-faux : déjà a01-08. b01 la demande en « quoi » (« la première »).
- Toute question qui nomme ب, la fatha ou la damma : pas encore vues.

## Doutes et points pour le comité

1. **Mots dont le sens est demandé en révision** (b07, b09 : أَسَد, أُمّ) : à ajouter à `sens_revises` dans `assets/arabe/ateliers.json` (fichier de l'Architecte), pour que l'atelier ne les tire plus en « sens ».
2. b12 (« Avec la hamza sur l'alif, on entend l'alif ») reprend la phrase de la leçon ; elle est juste pour l'enfant, mais un enseignant dirait plutôt « la hamza donne un son à l'alif ». Si la leçon change, b12 passe « à revoir ».
3. b13, b14 : le son de l'alif dans un mot entendu dans la leçon, sans nommer la fatha ni la damma (pas encore vues).
4. b03 : « Du milieu vers les bords », « Des bords vers le milieu » sont peu plausibles, mais il n'existe que quatre sens de lecture.

## Voix arabe

Aucune question ne dépend d'un son mal dit par la voix française (seulement « a » et « ou »). **En attente des enregistrements** (non écrites) : « Écoute ce mot : quel son fait l'alif ? » avec أَسَد / أُمّ / إِ récités.
