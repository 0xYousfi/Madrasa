# Banque, étape 5 : lot « Issa et sa mère Maryam » (`coran-issa-maryam`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (16 faits, tous `verifie`, dont 1 `sensible` sans question), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées).*

**Règle suivie :** uniquement le texte coranique (Hamidullah) et le sens d'as-Sa'di ; rien de polémique envers d'autres religions. Aucune mauvaise réponse ne prête à Issa une parole ni ne change un miracle : les 11 questions sont des vrai/faux « vrai ».

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| Al 'Imran 3:42-47 | Hamidullah (`traduction_fr.json`) : « Allah t’a élue et purifiée; et Il t’a élue au-dessus des femmes des mondes » ; « son nom sera le Messie (Al-Masîḥ) Jésus ('Issâ), fils de Marie » ; « Il parlera aux gens, dans le berceau » ; « Comment aurais-je un enfant, alors qu’aucun homme ne m’a touchée ? » ; « Quand Il décide d’une chose, Il lui dit seulement : "Sois !"; et elle est aussitôt. » | Conforme à la note de la leçon |
| Maryam 19:22-33 | Hamidullah : « l’amenèrent au tronc du palmier » ; « Ton Seigneur a placé à tes pieds une source » ; « Secoue vers toi le tronc du palmier: il fera tomber sur toi des dattes fraîches et mûres » ; « Mange donc et bois » ; « Elle fit alors un signe vers lui » ; « Je suis vraiment le serviteur d’Allah. Il m’a donné le Livre et m’a désigné Prophète. » | Conforme |
| Maryam 19:35 | Hamidullah : « Il ne convient pas à Allah de S’attribuer un fils. Gloire à Lui ! » | Conforme (la note de la leçon dit « prendre un enfant » : sans guillemets, acceptable) |
| as-Sa'di sur 19:22-33 | Page [sura19-aya24](https://quran.ksu.edu.sa/tafseer/saadi/sura19-aya24.html) : la lecture a été interrompue (serveur arrêté), **non relue** | Les faits s'appuient sur le texte de Hamidullah seul ; « une voix » (qui a parlé ?) reste neutre, comme dans la leçon |

## Références de la leçon à corriger

1. Note de 19:22-33 : « la naissance au pied du palmier » → Hamidullah dit « au tronc du palmier » ; l'histoire dit « sous un palmier » : acceptable, au comité.
2. Histoire : « l'eau d'un ruisseau » ; Hamidullah : « une source » (سَرِيًّا, « ruisseau » chez d'autres traducteurs) : au comité.
3. La citation de l'histoire (« Je suis vraiment le serviteur d'Allah… ») est mot pour mot, avec une apostrophe droite (typographie).
4. « Sens selon as-Sa'di » : passages non relus dans ce lot (point au comité).

## Choix faits pour les faits

- 15 faits du Coran : Maryam choisie, l'annonce, « fils de Maryam », sans papa, « Sois ! », le palmier, secouer le tronc, la source, « Mange donc et bois », le signe vers le bébé, il a parlé au berceau, « serviteur d'Allah », le Livre et la prophétie, la sourate qui porte son nom, 19:35 ; 1 fait de la phrase à retenir.
- **Fait 15 (19:35) `sensible`** : jamais questionné (point délicat avec les camarades d'autres religions ; il reste dans le conseil aux parents).
- **Non retenus** : les douleurs et « que je fusse morte » (19:23), les accusations des gens (19:27-28), le vœu de silence, 19:31-33 (prière, aumône, bonté envers sa mère, la paix sur lui le jour de sa mort et de sa résurrection) : pas dans l'histoire. 19:32 (« la bonté envers ma mère ») serait une belle phrase pour une future leçon : proposé, pas écrit.
- « Prophète » (majuscule de Hamidullah) n'est jamais mis entre guillemets dans les énoncés : la règle « Prophète ﷺ » du test ne s'applique pas à Issa, on écrit « prophète ».

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b03, b10 | b02, b04, b06, b07 | b05, b08, b09, b11 | 11 (100 %) |

- 100 % de vrai/faux « vrai » : c'est la seule forme sûre ici (règle des niveaux 1 à 4 pour les prophètes et le Coran). Refusé : toute question à choix sur ce qui est tombé du palmier, ce qu'a dit le bébé, qui est sa mère, qui a été choisie (« Khadija », « Fatima », « Assiya » seraient à moitié vraies : hadiths sur les meilleures femmes).
- Rattachées : `#q` → faits 12, 16 (`parole` → **`vrai-faux`**) ; `#r1` → fait 06 (`quoi`) ; `#r2` → fait 05 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** : « Qu'a dit le bébé Issa quand il a parlé ? » ; les mauvaises réponses (« Ô mon père ! J'ai vu [en songe], onze étoiles », « Allah est avec nous ») prêtent au bébé Issa des paroles d'autres personnes. Proposition, deux choix :

```json
{
  "prompt": "Le bébé Issa a parlé. Il a dit : « Je suis vraiment le serviteur d’Allah. » Est-ce vrai ?",
  "choices": [
    { "text": "C'est vrai", "correct": true, "feedback": "Oui ! Issa est le serviteur d'Allah et Son prophète." },
    { "text": "C'est faux", "correct": false, "feedback": "Écoute encore : qu'a dit le bébé, quand il a parlé ?" }
  ]
}
```

Faits 12, 16, type `vrai-faux`. Aucune question b n'a la clé (12, `vrai-faux`) : **rien à retirer**. Citation mot pour mot (19:30).

**`#r1`** (« Sous quel arbre… ? » : palmier / olivier / pommier) : gardée, au comité. Les mauvaises réponses ne prêtent ni parole ni acte à un prophète ; mais elles changent un détail du récit coranique. Si le comité l'applique comme aux miracles (règle d'Ayyoub), réécrire en vrai : « Maryam a mis au monde Issa près du tronc d'un palmier. » (fait 06, `vrai-faux` ; aucune b n'a cette clé). À noter : le retour de la bonne réponse dans la base (« Allah lui a dit de manger des dattes ») diffère du fichier de la leçon (« Une voix lui a dit… ») ; la version de la leçon est la bonne (le Coran ne dit pas qui a parlé).

**`#r2`** (« Quand Allah veut une chose, Il dit « Sois », et elle est. ») : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'est-il tombé du palmier ? » (quoi) | Miracle changé en mauvaise réponse. |
| « Qu'a dit le bébé ? » (parole) | Paroles fausses prêtées à un prophète. |
| « Qui est la mère d'Issa ? », « Qui Allah a-t-Il choisie ? » (qui) | Filiation fausse prêtée à un prophète ; ou mauvaises réponses à moitié vraies. |
| « Complète : Issa est le serviteur d'Allah et Son … » | Mauvaises réponses impossibles sans toucher à la nature d'Issa. |
| Tout vrai/faux « faux » | Phrase fausse sur un prophète ou le Coran. |
| Toute question sur 19:35 ou sur ce que d'autres croient | Polémique. |
| « Une sourate porte le nom de Maryam » (1er jet) | Répétait `coran-reve-youssouf#b07` (0,70, même réponse) : réécrite en b10. |

## Questions dont je doute

1. **b11** (« fils de Maryam ») : pas dans l'histoire mot pour mot (titre : « sa mère Maryam ») ; facile.
2. **b05** (« une source ») contre l'histoire (« un ruisseau ») : choisir un seul mot.

## Vérification par script

`/home/claude/build5/verif.py` : tout passe ; citations trouvées dans Hamidullah. Répétitions contre tous les lots (niveau 5 compris), les leçons, réécritures comprises, et l'arabe : **aucune** (b10 réécrite). Les plus proches : b10 / `creation-fourmi-abeille#b02` (0,41).

## Points pour le comité

- [ ] Réécriture de `#q` ; `#r1` gardée ou réécrite.
- [ ] Fait 15 (19:35) : `sensible`, jamais questionné.
- [ ] « Ruisseau » ou « source » ; « sous un palmier » ou « au tronc du palmier ».
- [ ] Sens d'as-Sa'di sur 19:22-33 et 3:42-47 à relire (lecture interrompue).
