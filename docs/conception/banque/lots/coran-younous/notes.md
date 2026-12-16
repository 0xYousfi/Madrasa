# Banque, étape 5 : lot « Younous dans la baleine » (`coran-younous`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (18 faits, tous `verifie`), `questions.json` (14 questions de révision, b01 à b14 ; `#q`, `#r1`, `#r2` rattachées).*

**Règles suivies :** le poisson sans peur (ni taille, ni ventre, ni durée, ni 37:144) ; la faute de Younous (parti « irrité », « blâmable », sans attendre la permission) n'est jamais questionnée ; l'invocation (21:87) en traduction Hamidullah mot pour mot : « Pas de [véritable] divinité à part Toi ! Gloire à Toi ! J’ai été vraiment du nombre des injustes ! ».

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| al-Anbiya 21:87-88 | Hamidullah (`traduction_fr.json`) relu ; as-Sa'di sur 21:87 ([sura21-aya87](https://quran.ksu.edu.sa/tafseer/saadi/sura21-aya87.html)) : « ذا النون وهو: يونس، أي: صاحب النون، وهي الحوت » ; « ذهب مغاضبا، وأبق عن ربه لذنب من الذنوب » ; « فأقر لله تعالى بكمال الألوهية » | Conforme. As-Sa'di dit « il s'est enfui loin de son Seigneur, pour une faute » ; « sans attendre l'ordre d'Allah » (histoire et note de la leçon) n'est pas mot pour mot dans ce passage : au comité. Page de 21:88 non affichée |
| as-Saffat 37:139-148 | Hamidullah relu ; as-Sa'di sur 37:139 ([sura37-aya139](https://quran.ksu.edu.sa/tafseer/saadi/sura37-aya139.html)) : « ثناء منه تعالى، على عبده ورسوله، يونس بن متى… بالنبوة والرسالة، والدعوة إلى اللّه » | Conforme. La page ne donne que le verset 139 : as-Sa'di sur 140-148 **non relu** (le texte de Hamidullah suffit aux faits retenus) |
| Jami' at-Tirmidhi 3505 | [sunnah.com/tirmidhi:3505](https://sunnah.com/tirmidhi:3505) : livre 48 (Da'awat) hadith 136, Sa'd ibn Abi Waqqas ; « دَعْوَةُ ذِي النُّونِ إِذْ دَعَا وَهُوَ فِي بَطْنِ الْحُوتِ » ; « aucun musulman ne l'invoque pour une chose sans qu'Allah lui réponde » ; jugement affiché : **Sahih (Darussalam)** | Exact. « Jugé sahih par al-Albani » (leçon) : pas vu sur la page, à relever |

## Références de la leçon à corriger

1. At-Tirmidhi 3505 : « livre 48 hadith 136 ; sahih selon Dar as-Salam (sunnah.com) » ; le jugement d'al-Albani est à relever avant de l'écrire. Retirer « (sunnah.com, recherche) ».
2. Note de 21:87-88 : « Selon as-Sa'di : parti sans attendre la permission d'Allah » → citer ce qu'il dit (« مغاضبا… لذنب من الذنوب ») ou retirer « selon as-Sa'di » ; au comité (faute d'un prophète, à dire avec respect).
3. Note de 37:139-148 : « cent mille personnes ou plus, qui crurent » est exact (Hamidullah : « cent mille hommes ou plus. Ils crurent »).
4. Histoire : « Le poisson l'a déposé sur la plage » (Hamidullah : « Nous le jetâmes sur la terre nue ») : sens gardé, c'est Allah qui l'y a jeté. À dire « Allah l'a fait sortir sur le rivage » ? Au comité.

## Choix faits pour les faits

- 16 faits de Coran et de tafsir (messager, appelait à Allah, Dhou-n-Noun, bateau, tirage au sort, le poisson, l'invocation dans les ténèbres, ses mots en français et en arabe, exaucé et sauvé, « c'est ainsi que Nous sauvons les croyants », il glorifiait Allah, la terre nue, cent mille ou plus, ils ont cru, al-hout) ; 1 hadith (at-Tirmidhi 3505) ; 1 fait de conduite (la peur dans le noir).
- **Non retenus** : « irrité », « il pensa que Nous n'allions pas l'éprouver », « blâmable », 37:144, « le corps épuisé », le plant de courge (37:146 : pas dans l'histoire ; proposé pour une autre leçon), « jouissance de la vie pour un temps ».

## Questions (14)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b03, b11, b12 | b04, b07, b13, b14 | b05, b08, b09, b10 | 12 (86 %) |
| sens |  | b02 |  | 1 |
| situation |  | b06 |  | 1 |
| **Total** | **4** | **6** | **4** | **14** |

- Les 12 vrai/faux sont « vrai ». Aucune question à choix sur ce que Younous a fait ou dit, ni sur ce qu'Allah a fait.
- b02 (« Que veut dire Dhou-n-Noun ? ») : mauvaises réponses neutres (« l'homme du bateau, de la montagne… »), sans les attribuer au Coran dans l'énoncé (comme « endurant » chez Ayyoub).
- b06 : la peur n'est jamais reprochée ; chaque retour commence par « Avoir peur, ça arrive » ou une piste.
- Rattachées : `#q` → faits 07, 08 (`quoi` → **`vrai-faux`**) ; `#r1` → faits 05, 04 (`pourquoi` → **`vrai-faux`**) ; `#r2` → faits 14, 15 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** : « Qu'a fait Younous dans le ventre du poisson ? » ; « Il a mangé des dattes » prête un acte à un prophète (et « Il est monté sur un bateau » le place au mauvais moment). Proposition, deux choix :

```json
{
  "prompt": "Dans le ventre du poisson, Younous a invoqué Allah. Est-ce vrai ?",
  "choices": [
    { "text": "C'est vrai", "correct": true, "feedback": "Oui ! Même dans le noir, Allah l'a entendu et l'a sauvé." },
    { "text": "C'est faux", "correct": false, "feedback": "Écoute encore : dans le noir, à qui Younous a-t-il parlé ?" }
  ]
}
```

Faits 07, 08, type `vrai-faux`. Aucune question b n'a la clé (07, `vrai-faux`) : rien à retirer.

**`#r1`** : « Pourquoi Younous a-t-il dû aller dans la mer ? » ; « Il voulait rejoindre une île » prête une intention à un prophète. Proposition, vraie :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "On a tiré au sort sur le bateau trop chargé. Younous a dû aller dans la mer.",
  "vrai": true,
  "feedback": "C'est vrai. Et un poisson l'a avalé."
}
```

Faits 05, 04, type `vrai-faux`. Aucune question b n'a la clé (05, `vrai-faux`) : rien à retirer. Ressemblance avec b04 (« bateau trop chargé ») : 0,42, sous le seuil.

**`#r2`** (cent mille ou plus, ils ont cru) : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'a dit Younous dans le poisson ? » (parole) | Invocations fausses prêtées à un prophète. |
| « Vers combien de personnes… ? » (combien) | Nombres faux sur ce qu'Allah a fait. |
| « Pourquoi Younous est-il parti ? », « Était-il fâché ? » | Faute d'un prophète ; débat de sens. |
| « Qu'est-ce qui a poussé au-dessus de lui ? » | Pas dans l'histoire (courge, 37:146). |
| « Combien de temps dans le poisson ? » | Aucune durée dans le texte ; peur. |
| « Les gens ont cru » en vrai/faux | Répétait `#r2` (0,45, même réponse) : remplacé par b10 (fait 02). |

## Questions dont je doute

1. **b05** : l'invocation complète en énoncé (21 mots en quatre phrases courtes) ; difficulté 3.
2. **b02** : « Dhou-n-Noun » n'est pas dans l'histoire, seulement dans la source citée ; à garder ?
3. **b14** (« terre nue ») : mot de Hamidullah ; l'histoire dit « la plage ».

## Vérification par script

`/home/claude/build5/verif.py` : tout passe ; l'invocation et 21:88 trouvées mot pour mot dans Hamidullah. Répétitions contre tous les lots (niveau 5 compris), les leçons, réécritures comprises, et l'arabe : **aucune** (b10 réécrite). Les plus proches : b02 / `arabe-voyelles-longues#b15` (0,55, réponses différentes).

## Points pour le comité

- [ ] Réécritures de `#q` et `#r1`.
- [ ] « Sans attendre l'ordre d'Allah » : ce que dit exactement as-Sa'di (« مغاضبا… لذنب ») ; comment le dire aux enfants.
- [ ] Jugement d'al-Albani sur at-Tirmidhi 3505 (sunnah.com : sahih selon Dar as-Salam).
- [ ] Fait 03 (Dhou-n-Noun) et fait 13 (terre nue) : mots absents de l'histoire.
- [ ] Translittération de l'invocation (Enseignant d'arabe).
