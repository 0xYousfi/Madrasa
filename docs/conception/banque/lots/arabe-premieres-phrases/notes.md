# Lot de révision : « Mes premières phrases arabes » (`arabe-premieres-phrases`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 2, 27e étape : 13 lettres connues (dont ش et س). Leçon à l'oreille. 8 faits, 15 questions (b01 à b15). `#q` (quoi, fait 04), `#r1` (**situation**, fait 05 : type corrigé, « Tu quittes la maison du voisin… »), `#r2` (vrai-faux, fait 02) rattachées.*

## Vérifications

- السَّلَامُ عَلَيْكُمْ، وَعَلَيْكُمُ السَّلَامُ، اِسْمِي، شُكْرًا، مَعَ السَّلَامَةِ : voyelles relues, comme `mots.json` (thème phrases).
- 4:86 : texte Hamidullah dans `traduction_fr.json` (« Et si on vous fait une salutation, alors rendez-la d'une façon meilleure; ou bien rendez-la (simplement). »). Il n'est que dans le conseil aux parents : **jamais questionné**. La note de la leçon (« répondez par une salutation meilleure ou égale ») est une paraphrase, sans guillemets : conforme. Proposé (Scénario) : citer la traduction Hamidullah dans la note.
- Conséquence de 4:86 : rendre « as-salamou 'alaykoum » n'est jamais une mauvaise réponse à « Que réponds-tu ? » (à moitié vrai).

## Répartition

situation 5 (33 %), vrai-faux 4 (26 % ; 2 vrais, 2 faux), sens 3, quoi 2, complete 1. Difficultés 5 / 5 / 5. Les situations font agir l'enfant (dire bonjour, répondre, remercier) : c'est le but de la leçon.
- Fait 06 (mission, `lecon`) : « dire choukran à chaque service », appuyé par le fait 04.
- Fait 07 : شُكْرًا commence par ش (lettre vue à l'étape 22).
- Mauvaises réponses : les phrases de la leçon, plus أَنَا بِخَيْرٍ et صَبَاحُ الْخَيْرِ (`mots.json`), jamais une phrase avec le nom d'Allah.

## Ce qui n'est pas écrit, et pourquoi

- « Qu'avais-tu dit avant wa 'alaykoumou s-salam ? » : retirée, trop proche de b03 au calcul de la base.
- Le sens mot à mot (« la paix sur vous », « mon nom ») : absent de l'histoire.
- Remettre un petit dialogue dans l'ordre : `ordre` en cartes texte seulement au niveau 6.

## Voix arabe

Leçon à l'oreille : la voix française lit mal 'alaykoum et ma'a (ع), bikhayr et khayr (خ). **En attente** : « Je dis » de chaque phrase, « Écoute et choisis la phrase », « Le voisin dit… (son) : que réponds-tu ? ». Les énoncés et choix lus seront à réenregistrer.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
