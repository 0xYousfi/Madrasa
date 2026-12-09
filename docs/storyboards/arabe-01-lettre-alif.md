# Storyboard : La lettre ا (alif)

**Durée :** 1 min 14 · **Image forte :** plan 3 · **Couleurs :** Mon Arabe (orange brûlé `#9A4A0B`, pêche `#FFEBD9`)

**Intention de mise en scène :** Un petit cours, comme en classe : on **voit** la lettre, on la **trace**, on la **dit**, puis on la **retrouve** dans des mots. Entre le « Répète après moi » et la suite, un vrai silence laisse l'enfant parler. Aucune musique : la voix et les sons naturels.

| Plan | Cadrage | Image | Son | Texte dit | Durée |
| --- | --- | --- | --- | --- | --- |
| 1 | Plan moyen | Le grand-père d'Adam (famille d'aujourd'hui) lit le Mushaf ; des lettres s'envolent doucement du livre. | Pages qu'on tourne | « Adam regarde son grand-père lire le Coran… par laquelle commence-t-on ? » | 9 s |
| 2 | Gros plan, fond pêche | ا apparaît en grand, son nom dessous ; un bâton se dresse à côté. | Voix seule | « La première lettre de l'alphabet arabe est ا, l'alif. C'est un simple trait, tout droit, comme un bâton. » | 10 s |
| 3 ★ | Plan fixe, lignes de cahier | La forme en pâle ; un crayon la trace de haut en bas ; une flèche montre le sens. | Crayon sur le papier | « Traçons-le ensemble : de haut en bas, bien droit. » *(cadre)* | 6 s |
| 4 | Gros plan | La lettre et des ondes de son, puis une bulle « À toi ! » et trois points qui attendent. | Silence de 2,5 s pour que l'enfant répète | « Répète après moi : alif ! » *(cadre)* | 6 s |
| 5 | Plan fixe | Trois cases 1, 2, 3 depuis la droite, une flèche de droite à gauche. | Voix seule | « En arabe, on lit de droite à gauche : la première lettre est à droite. » | 6 s |
| 6 | Gros plan | Le mot الله ; sa première lettre (à droite) surlignée. | Voix seule | « L'alif est la première lettre du nom Allah. » | 5 s |
| 7 | Plan moyen | La carte أَسَد avec un lion dessiné ; l'alif surligné. Puis la **hamza ء** seule s'allume en couleur au-dessus de l'alif ; enfin la carte أُمّ (le mot seul, sans personnage), sa hamza surlignée aussi ; « a » sous أَسَد, « ou » sous أُمّ. | Voix seule | « On la trouve aussi au début de assad, le lion. Tu vois le petit signe ء sur l'alif ? C'est la hamza : avec elle, on entend l'alif. Écoute : « a » dans assad, « ou » dans oumm, maman. » | 15 s |
| 8 | Gros plan sur les mots | La phrase à retenir. | Voix seule | « ا : tout droit, comme un bâton ! » *(cadre)* | 5 s |
| 9 | Plan fixe | Question à l'écran. | Silence | « Quel mot commence par la lettre ا ? Regarde bien la première lettre, à droite. » | 8 s + choix |

## Illustrations à créer
| Nom | Description (accessibilité) |
| --- | --- |
| `lettre_alif` | La lettre arabe alif écrite en grand (déjà dessinée dans l'appli) |
| `lion` | Une tête de lion souriante |

## Points à vérifier
- [ ] **Agent Sources :** les phrases marquées *(cadre)* sont des consignes de cours ajoutées par le Réalisateur, sans contenu religieux.
- [ ] **Voix :** « alif », « Allah » et « assad » par une voix arabophone (`tools/voix/enregistrements/`).

## En famille (4 décembre 2026)

La situation est maintenant vécue par l'enfant (« tu ») avec sa famille. Les personnages ne sont plus dessinés : mêmes plans, mêmes décors, la caméra voit ce que l'enfant voit. Vidéo refaite avec `python3 tools/videos/v_famille_auto.py <script> arabe-01-lettre-alif render` (voir `docs/histoire/famille.md`).

## La hamza (9 décembre 2026, Enseignant d'arabe, validé par le porteur du projet)

L'alif de أَسَد porte une hamza (أ) : sans elle, l'enfant croirait que ا seul se dit « a ». Ajouté dans la leçon, juste après أَسَد : « Tu vois le petit signe ء sur l'alif ? C'est la hamza : avec elle, on entend l'alif. Écoute : « a » dans أَسَد, « ou » dans أُمّ, maman. » Exemples : أَسَد et أُمّ, jamais الله (son alif n'a pas de hamza). Conseil au parent : « Dans le Coran, cherchez l'alif avec son petit signe ء. »

- **Plan 7 (changé) :** après l'alif de أَسَد, c'est la **hamza** qui est surlignée, puis la carte أُمّ avec sa hamza surlignée aussi ; 6 s → 15 s. Répliques `08b` et `08c` de `tools/voix/arabe-01-lettre-alif.json` (enregistrements à faire : `lettre_hamza`, `oumm`).
- Dans la leçon des voyelles, après la kasra : « Avec la kasra, la hamza de l'alif passe aussi dessous : إِ, i ! » (réplique `06b` de `tools/voix/arabe-voyelles.json`, enregistrement `syll_i`).
- La vidéo n'est pas refaite pour l'instant.
