# Lot de révision : « Le soukoun et la chadda » (`arabe-soukoun-chadda`)

*Enseignant d'arabe (rôles Sources et Pédagogue), 15 décembre 2026. Niveau 4 (arbre en fleurs), dernière leçon d'arabe du niveau : les 28 lettres, fatha, kasra, damma, les formes liées, les syllabes ; **le soukoun et la chadda arrivent ici**. 15 faits, 19 questions (b01 à b19). `#q` (quoi, fait 07), `#r1` (quoi, fait 01), `#r2` (vrai-faux, fait 10) rattachées.*

## Vérifications

- Soukoun (pas de voyelle) et chadda (lettre doublée, appuyée) : justes pour l'enfant. قُلْ (qoul, dis !), أُمّ (oumm, maman), مُحَمَّد : voyelles exactes.
- **قُلْ, premier mot d'al-Ikhlas** : vérifié dans `assets/quran/112.json` (« قُلۡ هُوَ ٱللَّهُ أَحَدٌ »). Seulement en vrai-faux VRAI (b06). Une question « De quelle sourate… ? » est refusée : al-Kafirun, al-Falaq et an-Nas commencent aussi par قُلْ, et aucune autre sourate ne doit sembler fausse.
- Lire avec le soukoun (b07 à b10) : رَمْل (raml), بِنْت (bint), أَرْنَب (arnab), mots de `mots.json` (« dit »), et قُلْ. Les mauvais choix ajoutent une voyelle à la lettre au soukoun, en changent une, ou lisent à l'envers. Aucun choix ne finit par « -a » contre une fin sans voyelle (« raml » / « ramla ») : la voix française ajoute souvent un petit « e » final, les deux s'entendraient pareil.
- b18 et b19 : chaque mot proposé n'a qu'un seul des deux signes (vérifié lettre par lettre).

## Répartition

quoi 4, vrai-faux 4 (3 vrais, 1 faux), lis 4, qui 2, pourquoi 2, situation 1, complete 1, combien 1. Difficultés 6 / 8 / 5.
- `pourquoi` (b11, b12) : la raison est la règle de la leçon (« la lettre se dit deux fois », « se repose, sans voyelle »), vue sur ses propres mots.
- `lis` : 21 %, accepté (décision du 14 décembre : « lis » dans les leçons où lire est le sujet).

## Ce qui n'est pas écrit, et pourquoi

- « Que veut dire قُلْ ? » : déjà `arabe-mots-coran#r1` (répétition, retirée). « Que veut dire أُمّ ? » : déjà dans arabe-01-lettre-alif (fait 08 gardé, sans question).
- « À quoi ressemble la chadda ? » : trop proche de `#r1` (« À quoi ressemble le soukoun ? », réponses « À un petit… ») ; écrite en devinette (b02).
- Vrai-faux « Le soukoun est un petit trait sous la lettre » : répétait arabe-voyelles b10 (« La damma est un petit trait sous la lettre », faux) ; remplacé par b15.
- Lire شَمْس : trop proche de arabe-lettres-ra-zay-sin-shin b24 (même mot, même réponse « chams ») ; remplacé par رَمْل.
- « Dans ce mot, vois-tu un soukoun ou une chadda ? », « Quelle lettre porte la chadda ? » : modèles fabriqués de l'atelier a13 (« soukoun-chadda », « qui-signe »). b18 et b19 font l'inverse (choisir le mot parmi six) : **au Pédagogue**, à garder ou à laisser à l'atelier.
- مُحَمَّد : rien de plus que `#r2` (une question à choix sur « quel mim est doublé » n'aurait pas cinq mauvaises réponses honnêtes).

## Questions existantes

- **`#r2` à réécrire** (ﷺ manque après le nom du Prophète) :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 3,
    "prompt": "Dans مُحَمَّد (Mouhammad ﷺ), le mim est doublé.",
    "vrai": true,
    "feedback": "C'est vrai : il porte une chadda."
  }
  ```
  Même ajout dans l'histoire : « Et dans مُحَمَّد (Mouhammad ﷺ), le mim est doublé. »
- `#q`, `#r1` : conformes.

## Au comité et au Scénario

- **La forme du soukoun dans le mushaf.** Dans le mushaf de Médine (écriture uthmani, `assets/quran/112.json`), le soukoun de قُلۡ n'est pas un petit rond : c'est une petite tête de خ sans point (ۡ). Or la situation dit « dans ton Coran, tu vois un petit rond », et la mission demande de chercher un soukoun dans al-Ikhlas. Proposé, dans l'histoire : « Dans ton Coran, il a parfois la forme d'une toute petite tête de خ. » Aucune question de ce lot ne porte sur le soukoun du mushaf.
- Conseil aux parents : « Dans اللَّه, la chadda est sur le lam » (juste) ; jamais questionné, c'est pour le parent.

## Pour l'Architecte

- `sens_revises` : rien à ajouter (aucune question de sens dans ce lot).

## Voix arabe (en attente, non écrites)

- **La chadda ne s'entend pas avec la voix française** : « oumm » et « oum », « rabbi » et « rabi » sont dits pareil. En attente : lire un mot à chadda (أُمّ, دُبّ, جَدّ, رُمَّان, سُكَّر, تُفَّاح) contre sa lecture sans chadda, et toute écoute « soukoun ou chadda ? ». b11 (« Pourquoi dit-on oumm, avec deux m ? ») se lit des yeux : la réponse est dans le signe, pas dans le son.
- قُلْ : ق est dit « k » par la voix française ; aucun choix ne joue sur ق / ك.
- `#q` et l'histoire (« oumm », « Mouhammad ») : à réenregistrer avec la voix arabe.

## Vérification par script

Comme les deux autres lots du niveau : JSON, phrases de 15 mots au plus, clés uniques, 5 ou 6 mauvaises réponses avec retour, faits `verifie` de niveau 4, aucun vrai-faux FAUX sur le Coran, mots arabes tous dans `mots.json` (ou de la leçon), ressemblance par PostgreSQL (pg_trgm, `normaliser`) contre toute la banque connue : aucune répétition. Deux paires proches sous le seuil, gardées : b06 ~ coran-al-ikhlas b04 (énoncé 0,40, autre fait), b13 ~ atelier a16-19 (énoncé 0,40, réponse 0,50 : « Deux fois » / « Deux »). Versement essayé hors du dépôt : sans erreur.
