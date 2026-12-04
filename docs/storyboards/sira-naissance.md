# Storyboard : La naissance du Prophète ﷺ

**Durée :** 1 min 40 · **Image forte :** plan 6 · **Couleurs :** Sira (bleu nuit `#1F4E8C`, `#E1EEFF`), ocre du sable de La Mecque

**Intention de mise en scène :** Un album de famille qui s'ouvre sur une autre époque : on passe des photos de Nour aux paysages de La Mecque. On ne voit aucune personne de l'histoire, ni mère ni bébé : seulement la ville, la Kaaba, et la lumière d'un matin. Aucune musique : la voix et les sons naturels.

| Plan | Cadrage | Image | Son | Texte dit | Durée |
| --- | --- | --- | --- | --- | --- |
| 1 | Gros plan | Un album photo ouvert, des photos de bébé ; la main de Nour tourne une page. | Pages d'album | « Nour regarde des photos d'elle bébé… Et le Prophète ﷺ, tu sais où il est né ? » | 10 s |
| 2 | Fondu vers un plan très large | Une vallée entourée de montagnes ; une ville de maisons basses. | Vent | « Il y a très longtemps, il y avait une ville entourée de montagnes : La Mecque. » | 8 s |
| 3 | Travelling vers le centre | La Kaaba au milieu de la ville. | Vent qui se calme | « Au milieu de la ville se trouvait la Kaaba, la maison d'Allah. » | 7 s |
| 4 | Plan large, très calme | Les collines autour de la ville, paisibles ; au loin, la route vide. | Silence de 2 s | « Cette année-là, Allah avait protégé la Kaaba d'une armée venue avec des éléphants. On l'appelle l'année de l'éléphant. » | 12 s |
| 5 | Plan large | Le jour se lève sur La Mecque ; une maison s'éclaire. | Oiseaux du matin | « Un lundi, un bébé est né dans une famille respectée de La Mecque. Sa maman s'appelait Amina. Son grand-père lui a choisi un nom : Muhammad. Ce nom veut dire : celui qu'on loue beaucoup. » | 16 s |
| 6 ★ | Plan fixe, puis calendrier | Le mot « lundi » s'écrit en arabe et en français sur une page de calendrier simple. | Silence de 2 s, puis la voix plus lente | « Plus tard, le Prophète ﷺ jeûnait le lundi. Il a expliqué que c'était le jour où il était né. » | 10 s |
| 7 | Gros plan sur les mots | La phrase à retenir. | Voix seule | « Un lundi, à La Mecque : Muhammad ﷺ ! » | 5 s |
| 8 | Plan fixe | Question à l'écran. | Silence | « Quel jour de la semaine est né le Prophète ﷺ ? » | 10 s + choix |

## Illustrations à créer
| Nom | Description (accessibilité) |
| --- | --- |
| `album_bebe` | Un album photo ouvert avec des photos de bébé |
| `mecque_vallee` | Une vallée entourée de montagnes et une ville de maisons basses, sans personnage |
| `calendrier_lundi` | Une page de calendrier avec le mot « lundi » en arabe et en français |

## Points à vérifier
- [ ] **Agent Sources :** l'armée de l'éléphant n'est pas montrée (plan 4) : seulement des collines paisibles.
- [ ] **Comité :** l'aube au plan 5 est un décor neutre ; la Sira ne précise pas l'heure de la naissance de façon certaine.

## En famille (4 décembre 2026)

La situation est maintenant vécue par l'enfant (« tu ») avec sa famille. Les personnages ne sont plus dessinés : mêmes plans, mêmes décors, la caméra voit ce que l'enfant voit. Vidéo refaite avec `python3 tools/videos/v_famille_auto.py <script> sira-naissance render` (voir `docs/histoire/famille.md`).
