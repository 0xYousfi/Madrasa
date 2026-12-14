# Lot « Aider à la maison » (bon-caractere-aider-maison, niveau 2 · pousse)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (17, tous `verifie` : 7 de fond, 10 de conduite). Questions : `questions.json` (14 nouvelles, b01 à b14) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 676 | [sunnah.com/bukhari:676](https://sunnah.com/bukhari:676) : livre 10 hadith 70, al-Aswad interroge 'Aïcha | Exact : « سَأَلْتُ عَائِشَةَ مَا كَانَ النَّبِيُّ ﷺ يَصْنَعُ فِي بَيْتِهِ » ; « كَانَ يَكُونُ فِي مِهْنَةِ أَهْلِهِ ـ تَعْنِي خِدْمَةَ أَهْلِهِ ـ فَإِذَا حَضَرَتِ الصَّلاَةُ خَرَجَ إِلَى الصَّلاَةِ » |
| Sandales, vêtement (« Musnad d'Ahmad ») | [sunnah.com/adab:540](https://sunnah.com/adab:540) (al-Adab al-Mufrad, livre 30 hadith 3) : « يَخْصِفُ النَّعْلَ، وَيَرْقَعُ الثَّوْبَ، وَيَخِيطُ » (pas de jugement affiché). [dorar.net](https://dorar.net/h/T7EjTAdc) : « كان يخصف نعله ويخيط ثوبه ويعمل في بيته كما يعمل أحدكم في بيته », **sahih selon al-Albani** (Hidayat ar-Ruwat 5759) ; [dorar.net](https://dorar.net/h/lSCNtUbw) : sahih selon Shu'ayb al-Arna'ut (takhrij de Sahih Ibn Hibban, 6440) | Texte et jugement confirmés. **Numéro du Musnad d'Ahmad non relevé** |

## Références de la leçon à corriger
1. al-Bukhari 676 : retirer « Numéro (676) à vérifier » (vérifié).
2. Hadith des sandales : écrire « Musnad de l'imam Ahmad (numéro à relever) ; al-Adab al-Mufrad 540 ; jugé sahih par al-Albani (Hidayat ar-Ruwat 5759) et par Shu'ayb al-Arna'ut (Sahih Ibn Hibban) ». Retirer « Numéro et jugement à vérifier » pour le jugement.
3. L'histoire dit « 'Aïcha, sa femme » : vrai, mais 676 ne le dit pas ; aucun fait ni question ne porte dessus (pas de source relevée ici sans détail sensible).

## Questions existantes : réécritures proposées (non modifiées)
**`#r1`** : « D'après 'Aïcha, qu'est-ce que le Prophète ﷺ réparait lui-même ? ». Problème : « Sa maison en pierre » est à moitié vraie (le hadith dit qu'il travaillait chez lui « comme chacun de vous ») et les mauvaises réponses prêtent à 'Aïcha un récit faux. Proposition (format de la leçon), fait 04, type `quoi` → `vrai-faux` :
```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "'Aïcha a raconté que le Prophète ﷺ réparait lui-même ses sandales.",
  "vrai": true,
  "feedback": "C'est vrai ! Il recousait aussi ses vêtements."
}
```
(Ressemblance calculée avec b03 : énoncé 0,39 : pas une répétition. La clé (fait 04, vrai-faux) est laissée libre dans ce lot.)

**`#q`**, retour du 2e choix : « C'est bien d'aider quand on te le demande ! Le Prophète ﷺ, lui, aidait sa famille. Et toi ? » laisse entendre qu'il aidait sans qu'on le lui demande (le texte ne le dit pas). Proposition :
```json
{
  "text": "J'attends qu'on m'appelle pour aider",
  "correct": false,
  "feedback": "C'est bien d'aider quand on te le demande ! Et si tu aidais sans attendre ?"
}
```

## Faits de conduite
Un fait par situation, appuyés par al-Bukhari 676 : débarrasser (`#q`), aider sans attendre (mission), mettre la table, ranger ses jouets, porter un petit sac de courses avec Papa, aider Mamie à chercher ses lunettes, linge sale au panier, réparer un livre avec un parent (imitation des sandales), ramasser ses miettes, « ce n'est pas seulement le travail de Maman ». Famille : Papa, Maman, Mamie, un à la fois ; aucun rôle réservé à Maman (b14 le dit). Aucune punition ; « attendre qu'on m'appelle » est dit « bien » dans les retours (pas de culpabilisation).

## Refus
« Que recousait le Prophète ﷺ ? » en choix (« les tapis de la mosquée », « sa tente »… : actes inventés, défendables par « comme chacun de vous ») : remplacé par le vrai/faux b03 ; « Que faisait le Prophète ﷺ à l'heure de la prière ? » en choix (mauvaises réponses indignes : « il continuait son travail ») ; « 'Aïcha était sa femme » (vrai/faux) : source non relevée sans détail sensible ; « Khadija » en mauvaise réponse de b01 (rien ne dit qu'on ne lui a pas posé la question) ; « Anas » (il a servi le Prophète ﷺ et raconté sa vie : à moitié vrai) ; « renverser son jus » (trop proche de `coran-adam#q`) ; « ranger ses chaussures » (situation de `bon-caractere-respecter-parents`) ; « Je dis : c'est trop lourd pour moi » (peut être vrai).

## Répartition (14 questions de révision)
situation 8 (57 %), vrai-faux 4 (28 % : 3 vrai, 1 faux sur une conduite), qui 1, sens 1 · difficulté 1 : 5, 2 : 4, 3 : 5. Plus de 25 % accepté pour les leçons de conduite (décision du 14 décembre).

## Vérification par script
`verifier.py` (hors dépôt) : **OK**. Seules proximités : b05 (« Que veut dire le mot « khidma » ? ») et d'autres « Que veut dire… ? » d'autres lots (énoncé 0,62 à 0,65, réponse < 0,1). Versement testé hors dépôt : 17 faits, 14 questions, 3 rattachées.

## Points pour le comité
- [ ] Numéro du Musnad d'Ahmad (hadith des sandales) à relever ; jugement retenu : al-Albani, al-Arna'ut.
- [ ] Fait 06 (b04) : « comme chacun dans sa maison » vient du texte complet du hadith, cité dans la note de la leçon mais pas dans l'histoire.
- [ ] Fait 07 : « khidma » = service ; la leçon dit « aider les siens ».
- [ ] Réécritures de `#r1` et du retour de `#q` (ci-dessus).
- [ ] b12 (livre déchiré réparé avec Papa) : imitation des sandales, acceptable ?
