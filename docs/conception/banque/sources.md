# Banque de questions : les faits sourcés (agent Sources)

Décision du 10 décembre 2026 : les agents **écrivent** les questions à partir de **faits sourcés** ; un **administrateur** valide chaque question (valider / corriger / refuser), en consultant le **comité** ; seules les questions validées arrivent chez l'enfant. Trois réserves séparées : **leçon**, **atelier**, **révision**. Règle d'or inchangée : rien inventer, sources de `agents/scenario.md` seulement, rien qui fait peur.

## 1. Le format d'un fait sourcé

Un fait = **une seule information**, vraie, courte, appuyée par un texte. Une question ne s'appuie que sur des faits.

| Champ | Contenu |
| --- | --- |
| `id` | `fait-<univers>-<sujet>-<n>` (ex. `fait-sira-miraj-03`) |
| `enonce` | Une phrase pour un enfant, 15 mots au plus |
| `univers`, `theme` | `sira`, `coran`, `pratique`, `arabe`… ; leçon ou sujet d'origine |
| `niveau_min` | Premier niveau du chemin où on peut le questionner (`graine`, `pousse`… `grand-arbre`) |
| `source` | Recueil et numéro **vérifié** (sunnah.com / Dar as-Salam), ou sourate:verset, ou tome et chapitre (Ibn Hicham, Ar-Rahiq) |
| `passage` | Le texte arabe exact (et sa traduction de sens) qui appuie l'énoncé |
| `jugement` | Hors Bukhari et Muslim : sahih ou hasan, **avec le nom du savant** |
| `ne_dit_pas` | Ce que la source ne dit pas, pour bloquer les questions qui extrapolent |
| `sensibilite` | `aucune`, ou la raison et le niveau minimal (Jour dernier, peuple détruit, décès, divergence de fiqh…) |
| `statut` | `propose` → `verifie_sources` → `valide_comite` (ou `a_verifier`, `refuse`) |
| `historique` | Qui, quoi, quand, sur quelle édition de la source (voir §4) |

### Cinq exemples tirés des leçons existantes

**Sira** · `fait-sira-miraj-05` · niveau `grand-arbre`
- Énoncé : Allah a donné cinq prières, qui valent cinquante.
- Source : Sahih al-Bukhari 349 (Abu Dharr) ; Sahih Muslim 162 (Anas).
- Passage : « هي خمس وهي خمسون » (349) ; « لكل صلاة عشر » (Muslim 162).
- Ne dit pas : combien de fois le Prophète ﷺ est retourné (pas de chiffre dans 3887) ; dans al-Bukhari 3887 la phrase vient d'« un appel », pas d'Allah directement. Aucune émotion du Prophète ﷺ (la gêne de 3887 est omise).
- Sensibilité : aucune. Statut : `verifie_sources` (traduction à choisir par le comité).

**Coran** · `fait-coran-ikhlas-02` · niveau `graine`
- Énoncé : Le Prophète ﷺ a dit que al-Ikhlas vaut le tiers du Coran.
- Source : Sahih al-Bukhari, hadith d'Abu Sa'id al-Khudri, **numéro à vérifier**.
- Ne dit pas : qu'il suffit de la réciter trois fois à la place du Coran entier.
- Statut : `a_verifier` → **aucune de ses questions ne peut partir** (voir §2).

**Prophètes** · `fait-coran-salih-04` · niveau `grand-arbre`
- Énoncé : L'eau était partagée : un jour pour la chamelle, un jour pour le peuple.
- Source : ash-Shou'ara 26:155 ; al-Qamar 54:28 ; sens selon as-Sa'di sur 26:155.
- Passage : « لها شرب ولكم شرب يوم معلوم ».
- Ne dit pas : que le peuple a respecté le partage (le Coran dit le contraire, 7:77).
- Sensibilité : **peuple détruit**. La chamelle tuée et la fin des Thamoud ne sont jamais questionnées chez les 3-7 ans ; au-delà, seulement après décision du comité. Statut : `verifie_sources`.

**Pratique** · `fait-pratique-ablutions-03` · niveau `pousse`
- Énoncé : Le Prophète ﷺ a enseigné que les fautes partent avec l'eau des ablutions.
- Source : Sahih Muslim 244 (Abu Hurayra), vérifié sur sunnah.com.
- Passage : « كُلُّ خَطِيئَةٍ » (toute faute).
- Ne dit pas : « les **petites** fautes » (c'est le commentaire d'an-Nawawi, pas le texte).
- Sensibilité : l'**ordre** des ablutions est discuté entre écoles : aucune question « n'importe quel ordre : faux » sans avis du comité. Statut : `verifie_sources`.

**Arabe** · `fait-arabe-nombres-02` · niveau `graine`
- Énoncé : ثلاثة (thalatha) veut dire trois.
- Source : vocabulaire arabe ; prononciation par une voix arabophone (agent Enseignant d'arabe).
- Ne dit pas : rien de religieux ; le lien avec les cinq prières est un **autre** fait (al-Bukhari 46, Muslim 11, numéros à vérifier).
- Sensibilité : aucune. Statut : `verifie_sources`, prononciation à valider.

## 2. Du fait aux questions

- Chaque question porte la liste `faits: [id, …]`. **Pas de fait cité, pas de question.**
- La bonne réponse doit se lire **directement** dans un fait cité. Les mauvaises réponses peuvent être inventées (elles sont fausses), mais jamais une affirmation fausse sur le fond présentée comme vraie dans un retour.
- Une question n'a pas le droit d'ajouter :
  - une **déduction** (« donc il était triste », « donc il faut toujours… ») ;
  - un **détail** absent du fait (chiffre, lieu, heure, nom, durée, généralisation « toujours / tous ») ;
  - une **parole entre guillemets** qui n'est pas dans le `passage` ;
  - un mot qui pousse le sens plus loin que la source (cas « petites fautes »).
- Les **retours** (feedback) obéissent aux mêmes règles : c'est là que les ajouts se cachent (cas Salih : « personne ne prenait le tour de l'autre »).
- **Blocage automatique** : si un seul fait cité n'est pas `valide_comite`, la question reste invisible pour l'administrateur en mode « publier » ; elle est marquée « en attente du fait ». Un fait `a_verifier` ou `refuse` bloque toutes ses questions.
- Une question ne peut pas citer un fait dont le `niveau_min` est plus haut que la réserve où elle est rangée.

## 3. Le circuit de validation

1. **Scénario** (ou Enseignant d'arabe, Concepteur de jeux) propose des faits et des questions.
2. **Sources** vérifie chaque fait (numéro, texte arabe, jugement, `ne_dit_pas`, sensibilité), puis la **fidélité de chaque question à ses faits**. Verdict par question : conforme / à corriger / bloquée.
3. **Pédagogue** : âge, clarté, mauvaises réponses tentantes, retours bienveillants.
4. **Administrateur** (écran d'administration) : valide, corrige ou refuse **la forme** de chaque question.
5. **Comité** : seulement les **faits** et les **points signalés** (sensibilités, traductions, divergences).

**Par lots :**
- Un fait validé une fois par le comité sert à **toutes** ses questions, dans les trois réserves.
- Lot type : un thème (ex. Mi'raj) = 8 à 15 faits + 30 à 60 questions. Le comité reçoit la liste des faits du lot (avec passage et `ne_dit_pas`) et les seuls points signalés, pas les 60 questions.
- L'administrateur voit chaque question à côté de ses faits : il juge vite si elle reste dans leur limite.
- Toute correction d'une question par l'administrateur qui touche au fond la renvoie à Sources.

## 4. Traçabilité

À garder pour chaque fait et chaque question :
- **qui** a proposé, vérifié, validé (agent, administrateur, membre du comité nommé) ;
- **quand** (date) et **quoi** (statut avant / après, motif) ;
- **sur quelle source** : recueil, édition et numérotation (sunnah.com ou Dar as-Salam), tafsir utilisé, traduction retenue ;
- le texte de la question **tel qu'il a été validé** (version figée) ; toute modification crée une nouvelle version à revalider.

**Si un fait est corrigé plus tard** (numéro faux, traduction changée, `ne_dit_pas` élargi, fait refusé) : toutes ses questions passent en **« à revoir »** et sortent tout de suite des réserves de l'enfant, jusqu'à une nouvelle validation. Les questions déjà jouées restent dans l'historique, avec la version du fait de ce moment-là.

## 5. Où être le plus prudent

| Catégorie | Pourquoi |
| --- | --- |
| Paroles du Prophète ﷺ entre guillemets | La traduction engage ; seul le comité la fixe |
| Hadiths hors Bukhari et Muslim | Jugement et savant obligatoires ; risque de hadith faible |
| Émotions, pensées, intentions des prophètes et compagnons | Presque jamais rapportées : ajout facile et invisible |
| Chiffres, âges, dates, ordre des événements | Les récits divergent (Ibrahim au 6e ou 7e ciel) |
| Jour dernier, enfer, peuples détruits, décès, batailles | Peur ; niveau minimal et avis du comité |
| Fiqh où les écoles divergent | Une réponse « fausse » peut être juste dans une autre école |
| Le ghayb (anges, djinns, paradis) | Rien au-delà du texte ; aucune description |

**Variété facile** : **arabe** (lettres, mots, nombres : un fait par mot, sans risque religieux), **création** (versets clairs sur la pluie, les abeilles, les étoiles), **pratique** (gestes, invocations, piliers : textes nombreux et sahih).

**Variété difficile** : **Sira** et **hadith**. Peu de faits sûrs à hauteur d'enfant, beaucoup de détails discutés ou durs. Mieux vaut **5 bonnes questions** sur un épisode que 30 qui extrapolent : on varie la **forme** (choix, vrai/faux, ordre, « qui a dit ? ») sur les **mêmes faits**, pas les détails.
