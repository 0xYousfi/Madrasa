# Storyboard : Les voyelles longues

**Durée :** environ 1 min 40 (sans les choix de la question) · **Image forte :** plan 6 · **Couleurs :** Mon Arabe (fond `#FFEBD9`, accent `#9A4A0B`)

**Intention de mise en scène :** des syllabes et des mots, le salon du soir de Papi, aucun personnage (ni Papi, ni l'enfant : pas de main, pas de silhouette, pas d'ombre). Le son long se **voit** : la lettre qui allonge s'étire, et une barre de durée s'allonge. La voix arabe dit toutes les syllabes et les mots ; la voix française ne dit jamais « baa », « bii », « bouu ». Pas de musique.

**Code couleur constant :** ب en gris foncé `#4A4A4A` ; les voyelles courtes (fatha, kasra, damma) en accent `#9A4A0B` ; les lettres qui allongent (ا ي و) en vert `#2F7D5B`. **Barre de durée** sous chaque syllabe : un rectangle arrondi accent ; court = 1 unité (un point), long = 2 unités (deux points). Police Amiri, voyellée.

| Plan | Cadrage | Image | Son | Texte dit | Durée |
| --- | --- | --- | --- | --- | --- |
| 1 | Plan moyen, à hauteur d'enfant | Le salon le soir : le fauteuil de Papi (rouge-brun `#8E3B33`, comme dans `v_famille.py`), la lampe à abat-jour jaune allumée, halo chaud. À côté, sur une petite table, un Coran ouvert sur un support en bois croisé (rahl). Au-dessus du Coran, deux rubans beiges flottent doucement : un court, un long. | Lampe, horloge, silence du soir | « Tu écoutes Papi réciter. Certains sons durent plus longtemps. Pourquoi ? » | 9 s |
| 2 | Plan fixe | Trois syllabes en grand, de droite à gauche : **بَ بِ بُ**, chacune avec sa petite barre courte (1 point). Chaque syllabe grossit un peu quand la voix la dit. Puis, sur « allonger », les trois barres frémissent. | Voix arabe pour ba, bi, bou | « Tu connais les voyelles courtes : ba, bi, bou. » · « Parfois, une lettre vient les allonger. » | 9 s |
| 3 | Plan fixe | **بَ** seul ; un **ا** vert arrive par la gauche et se colle : **بَا**. L'alif s'étire vers le haut pendant le son, et la barre s'allonge à 2 points. Puis à gauche, une porte en bois `#8D6440` et le mot **بَاب** (l'alif en vert). | Voix arabe (« baa », puis « bab ») | « La fatha avec un ا : on dit « baa », plus long. » · « Comme dans بَاب, bab, la porte. » | 11 s |
| 4 | Plan fixe | **بِ** ; un **ي** vert arrive et se colle : **بِي** (ses deux points dessous) ; le ي s'étire vers la gauche, barre à 2 points. Puis un éléphant gris `#9AA3AD` simple (corps rond, trompe levée) et le mot **فِيل** (le ي en vert). | Voix arabe (« bii », puis « fil ») | « La kasra avec un ي : on dit « bii ». » · « Comme dans فِيل, fil, l'éléphant. » | 11 s |
| 5 | Plan fixe | **بُ** ; un **و** vert arrive et se colle : **بُو** ; le و s'étire vers le bas, barre à 2 points. Puis une lanterne dorée qui s'allume doucement (halo jaune) et le mot **نُور** (le و en vert). | Voix arabe (« bouu », puis « nour ») | « La damma avec un و : on dit « bouu ». » · « Comme dans نُور, nour, la lumière. » | 11 s |
| 6 ★ | Plan fixe, deux lignes | D'abord 2 s de silence, écran calme. Ligne du haut : **بَ** et sa barre courte (1 point). Ligne du bas : **بَا** et sa barre longue (2 points), l'alif en vert. Un petit rond accent parcourt chaque barre exactement pendant le son : vite en haut, deux fois plus longtemps en bas. | 2 s de silence, puis voix arabe « ba », silence d'1 s, « baa » | « Écoute : ba, puis baa. » · « Tu entends la différence ? » | 11 s |
| 7 | Plan moyen | Retour au salon du soir : le Coran ouvert sur son support, la lampe allumée. Au-dessus du Coran, les trois lettres vertes **ا و ي** apparaissent l'une après l'autre, toutes petites et dorées. | Silence du soir | « Dans le Coran, tu entends très souvent ces sons longs. » | 7 s |
| 8 | Gros plan sur les mots | Refrain (`refrain`) : trois grandes tuiles vertes **ا و ي** (de droite à gauche) ; chaque lettre s'étire un peu quand la voix la nomme. La phrase à retenir dessous. | Voix arabe pour alif, waw, ya | « Alif, waw, ya : ils allongent la voix ! » | 6 s |
| 9 | Plan fixe | Carte-question (`question_card`) : **نُور** en grand, toutes les lettres en gris foncé (aucune en vert, pour ne pas donner la réponse). Trois cartes : « و (waw) », « ا (alif) », « ي (ya) ». | Silence | « Dans نُور, quelle lettre allonge le son « ou » ? » | 10 s + choix |

## Illustrations à créer
| Nom | Description (accessibilité) |
| --- | --- |
| `voyelles_longues` | Les syllabes بَا بِي بُو écrites en grand, la lettre qui allonge en vert, avec une barre longue sous chacune |
| `salon_papi_coran` | Le fauteuil de Papi et sa lampe allumée, le soir ; un Coran ouvert sur un support en bois |
| `court_long` | Deux lignes : بَ avec une barre courte, بَا avec une barre deux fois plus longue |
| `mots_longs` | Trois mots et leur image : بَاب et une porte, فِيل et un éléphant, نُور et une lanterne allumée |

## Points à vérifier
- [ ] Papi n'est pas dessiné : son fauteuil, sa lampe, le Coran. Le Coran est montré avec respect (sur son support).
- [ ] Le son long dure environ deux temps (Enseignant d'arabe) : la barre longue fait exactement deux fois la courte, et l'animation suit l'enregistrement.
- [ ] Voix arabe obligatoire pour ba / baa, bi / bii, bou / bouu, بَاب, فِيل, نُور, et alif, waw, ya.
- [ ] Plan 7 : on ne dit pas que le Coran se chante ; les lettres dorées montrent seulement que ces sons y sont fréquents.
