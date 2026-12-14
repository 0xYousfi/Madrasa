# Banque, étape 5 : écrire le lot d'une leçon

*Méthode tirée du pilote « Dire la vérité » (14 décembre 2026). Exemple complet : `docs/conception/banque/pilote/`.*

À lire d'abord : `agents/sources.md`, `agents/scenario.md`, `agents/pedagogue.md`, `docs/charte-pedagogique.md`, `docs/conception/banque/sources.md`, `docs/conception/banque/pedagogue.md`, `docs/decisions.md` (toutes les décisions, en particulier celles du 14 décembre sur la Sira et sur le pilote). Pour l'arabe : aussi `agents/enseignant-arabe.md` et `docs/conception/banque/arabe.md`.

## 1. Les faits (rôle Sources)

- On ne questionne l'enfant que sur **ce que la leçon lui a appris** : l'histoire, la valeur, la situation et la mission, et le texte complet des sources déjà citées quand il précise une idée enseignée. Pas de nouvel épisode, pas de nouvelle source (les proposer à part dans les notes).
- Un fait = une information vraie, phrase de 15 mots au plus (17 au niveau 6).
- Chaque numéro de hadith est vérifié sur sunnah.com (WebFetch) ; passage arabe court + traduction de sens ; numérotation indiquée. Coran : traduction Hamidullah mot pour mot (`assets/quran/cites/traduction_fr.json`). Un doute → statut `a_verifier` (ses questions ne seront pas écrites).
- Rien qui fait peur ne devient un fait questionnable (le noter dans `ne_dit_pas`). Pas de fait « jamais / toujours » qui dépasse le texte. Pas de fiqh discuté.
- Leçons de conduite : des **faits de conduite** (`source_type` `lecon`), un par situation concrète, appuyés par le texte de la valeur.
- Sira : règle du 14 décembre (parole faible retirée ; fait faible connu → jamais questionné).

## 2. Les questions (rôles Scénario et Pédagogue)

- Réserve **révision** seulement. La question « leçon » ne change pas.
- La bonne réponse se lit dans le fait principal ; rien d'ajouté, ni dans l'énoncé ni dans les retours.
- Clé unique **(fait principal, type)** dans toute la banque, y compris avec les questions existantes de la leçon (`<lecon>#q`, `#r1`… : leur type est dans `supabase/donnees/0001_existant.sql`, à corriger dans `rattacher` s'il est mal deviné).
- Pas de répétition : énoncé proche **et** même bonne réponse qu'une autre question (de cette leçon ou d'une autre).
- Choix : 1 bonne réponse et 5 ou 6 mauvaises, chacune avec son retour (une piste) ; plausibles, même nature, jamais à moitié vraies, jamais absurdes.
- **Jamais de mauvaise réponse qui prête au Prophète ﷺ, à un prophète ou à Allah une parole ou un enseignement faux**, ni rien d'indigne. Vrai/faux « faux » : seulement sur des conduites ou des détails neutres, jamais une phrase fausse sur Allah.
- Énoncé autonome ; 15 mots par phrase au plus (niveaux 1-5) ; tutoiement ; aucun accord de genre pour l'enfant ; famille = Papa, Maman, Papi, Mamie ; ﷺ après le nom du Prophète ; rien qui fait peur.
- Difficultés 1, 2, 3 à peu près par tiers. Types du niveau (tableau de `pedagogue.md`). Plus de 25 % d'un type accepté pour les leçons de conduite.
- Quantité : honnête. Conduite et Sira : 15 à 30. Coran, création, pratique : selon les faits. Arabe et vocabulaire : bien plus, si chaque question reste juste.

## 3. Les fichiers

Dans `docs/conception/banque/lots/<lecon>/` :
- `faits.json` : comme `pilote/faits.json` (id `fait-<lecon>-NN`) ;
- `questions.json` : comme `pilote/questions.json` (ids `<lecon>#b01`…, bloc `rattacher` pour les questions existantes) ;
- `notes.md` : vérifications, références de la leçon à corriger, ce qui a été refusé, doutes, points pour le comité.

Puis vérifier par un script : JSON valide, longueur des phrases, clés uniques, 5-6 mauvaises réponses, faits cités existants et `verifie`, répartition.

Versement : `python3 tools/banque/verser_lot.py docs/conception/banque/lots/<lecon> <nom>` (arrive « à valider »).
