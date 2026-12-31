# Corrections du niveau 5 après la relecture de l'administrateur

*31 décembre 2026. L'administrateur a approuvé toute la relecture du niveau 5 (page « Relecture du niveau 5 »). Les propositions des `notes.md` des lots sont appliquées dans les leçons, avec deux ajustements de la contre-lecture. `coran-souleymane-fourmi` n'est pas touchée.*

## Questions des leçons

25 questions réécrites avec le texte des `notes.md` des lots (`#q`, `#r1`, `#r2`), et deux ajustements :

- `bon-caractere-humilite#q` : la mauvaise réponse « Je crie que je suis le plus rapide » (accord au masculin) devient « Je crie : « J'ai encore gagné ! » ».
- `coran-issa-maryam#r1` (ajoutée) : vrai « Maryam a mis au monde Issa près du tronc d'un palmier. » (règle d'Ayyoub, niveau 4 : pas de mauvaise réponse qui change un détail d'un récit du Coran).
- `pratique-zakat#r2` : retour « C'est vrai : elle purifie ceux qui la donnent. »

Les faits et les types sont dans `rattacher` (`questions.json` de chaque lot) et dans `supabase/donnees/0022_niveau5_valide.sql`.

## Banque

| Question | Décision |
| --- | --- |
| `sira-quatre-compagnons#b02` | retirée (geste prêté au Prophète ﷺ ; même rêve que la nouvelle `#q`) |
| `sira-grand-pardon#b01`, `sira-hijra#b01`, `sira-mosquee-medine#b06` | réécrites en vrai/faux « vrai » (leurs mauvaises réponses prêtaient au Prophète ﷺ un geste) |
| `sira-hijra#b07`, `#b08`, `sira-grand-pardon#b05`, `coran-al-maun#b06`, `sira-mosquee-medine#b08`, `sira-quatre-compagnons#b04` | réponses sans accord de genre (« Il n'y a personne avec moi. », « Je continue à jouer avec lui. »…) |
| `bon-caractere-voisins#b02` | 12 mots au lieu de 16 |
| `creation-ciel-etoiles#b06` | « ce n'est rien de spécial » |

Trois questions restent « à valider », parce que leur fait attend le comité (sens d'as-Sa'di à relire) : `coran-al-humaza#r2`, `coran-al-maun#q`, `coran-at-takathur#r1`.

## Leçons

- Histoires : مَلِكِ « le Souverain, le Roi » (114:2) ; « il ne regardait pas les autres de haut » ; « des invocations pour beaucoup de moments » ; zakat « Quand on a assez d'argent » et « Elle purifie le cœur, et Allah bénit les biens. » ; al-Bukhari 4569 « il s'assit ». Les voix de ces phrases sont à refaire.
- Sources : « celui qui ferme sa porte est à l'abri » vient de Sunan Abi Dawud 3021 (hasan selon al-Albani, relu sur sunnah.com) ; Muslim 1780a dit seulement que les gens fermèrent leurs portes. Ajouts : al-Bukhari 3905, 4276, 446, Muslim 2381, 1337, at-Tirmidhi 889. Livres et numéros internes précisés ; Hamidullah et as-Sa'di séparés pour al-Humaza et al-Ma'un.
- `sira-quatre-compagnons` : l'illustration `quatre_lampes` (une lumière par compagnon) devient `quatre_noms` (quatre noms calligraphiés, sans lampe). La vidéo actuelle montre encore des lampes : elle est refaite avec les récits de janvier.
