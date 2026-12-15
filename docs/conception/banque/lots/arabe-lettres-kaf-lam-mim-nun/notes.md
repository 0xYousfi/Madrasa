# Lot de révision : « Les lettres ك ل م ن » (`arabe-lettres-kaf-lam-mim-nun`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 3 (jeune arbre), 18e étape : 25 lettres connues (toutes sauf ه و ي), fatha, kasra, damma. 19 faits, 27 questions (b01 à b27). `#q` (sens, fait 11), `#r1` (sens, fait 02), `#r2` (vrai-faux, fait 04) rattachées.*

## Vérifications

- Formes : ك un grand trait avec une petite vague dedans ; ل grande, avec un crochet en bas ; م une petite tête ronde et une queue ; ن un bol avec un point au-dessus. Points et places comme `lettres.json`.
- كِتَاب, لَيْمُون, مَوْز, نَحْلَة : voyelles relues, sens sûrs. نَحْلَة n'est pas dans `mots.json` (mot en ة) : à ajouter si l'atelier doit l'utiliser.
- **Fait 14** (كِتَاب se lit « kitab ») : lecture donnée par l'histoire ; le ا long n'est jamais questionné à part.
- **Faits 15 à 18** (syllabes de ك ل م ن) et **fait 19** (م se lie, visible dans مَوْز) : pas dits dans l'histoire. **Au comité**, comme au niveau 2.
- Conseil aux parents (jamais questionné) : « ل est la plus grande lettre après l'alif » se discute (dans beaucoup d'écritures, ل monte plus haut que l'alif). Au Scénario : « ل est grande, comme l'alif ».

## Répartition

quoi 6 (22 %), vrai-faux 6 (22 % ; 3 vrais, 3 faux), lis 5, qui 4, situation 3, sens 2, complete 1. Difficultés 10 / 9 / 8.
- `lis` : كِتَاب (« kitab ») et les syllabes de ك ل م ن lues de droite à gauche (le piège : l'ordre et le signe). Sons k, l, m, n : bien dits par la voix française.
- Choix de lettres : seulement les 25 lettres vues (ni ه, ni و, ni ي, même si لَيْمُون et مَوْز les contiennent).
- م et ف : la devinette de م dit « aucun point », car `lettres.json` décrit aussi ف comme « une petite tête ronde ».

## Ce qui n'est pas écrit, et pourquoi

- Fabriqué en atelier a09 : points, nom, devinette, jumelles, intruse, ordre de l'alphabet.
- Réécrite au calcul des répétitions : b04 (« Comment se lit ce mot ? » + كِتَاب, trop proche de a18-04 كِتَابًا).
- « Combien de lam dans اللَّه ? » : seulement dans le conseil aux parents, et la chadda arrive au niveau 4.
- Pas de « pourquoi » : la leçon ne donne pas de raison (ن et ب ne se distinguent pas seulement par le point).

## Questions existantes

`#q`, `#r1`, `#r2` : conformes, rien à réécrire.

## Pour l'Architecte

- `ateliers.json`, `sens_revises` : ajouter لَيْمُون et مَوْز (b07 et b12). كِتَاب y est déjà.
- `lettres.json`, `forme` : ك « un grand coin avec un petit signe dedans » (leçon : « un grand trait, avec une petite vague dedans ») ; م « une petite boule avec une queue tout droit » (leçon : « une petite tête ronde, et une queue »).

## Voix arabe (en attente, non écrites)

- نَحْلَة : le ح est dit « a » par la voix française. En attente : lire نَحْلَة, l'écouter. Les questions sur نَحْلَة sont à l'œil ; `#q` est à réenregistrer.
- لَيْمُون et مَوْز : la voix française risque « lémoun » et « mavz ». Pas de `lis` sur ces mots tant que la voix arabe manque.
- Écoute ك / ق (`lettres.json` les dit tous deux « ka, ki, kou ») : en attente.

## Vérification par script

JSON valides ; phrases de 15 mots au plus (faits, énoncés, choix, retours) ; clés (fait principal, type) uniques dans toute la banque, `rattacher` compris ; 1 bonne et 5 ou 6 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; lettres proposées en choix toutes déjà vues à cette étape (`assets/path.json`) ; ressemblance calculée comme la base (pg_trgm, `normaliser`, énoncé + affiche ≥ 0,45 **et** réponse ≥ 0,5) contre tous les lots, toutes les leçons et `assets/arabe/questions.json` : aucune répétition. Versement essayé hors du dépôt (`verser_lot.py`, sortie dans un dossier de travail) : sans erreur.
