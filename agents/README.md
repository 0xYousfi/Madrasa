# Les agents de l'équipe

Quatre agents préparent chaque leçon. Aucun ne publie : le **comité religieux** humain relit et valide toujours en dernier.

```
Scénario  →  Sources  →  Pédagogue  →  Réalisateur  →  Comité
 écrit       vérifie       vérifie        met en         valide
 la leçon    chaque        comment        scène
             phrase        on apprend
```

| Agent | Fichier | Rôle | Ce qu'il produit |
| --- | --- | --- | --- |
| Scénario | `agents/scenario.md` | Écrire une leçon vivante, créative dans le cadre et fidèle dans le fond | `assets/lessons/<id>.json`, fiche `docs/relecture/<id>.md` |
| Sources | `agents/sources.md` | Classer chaque phrase : fond sourcé, cadre ou sans source. Bloquer dans le doute | `docs/verification/<id>.md` |
| Pédagogue | `agents/pedagogue.md` | Noter la leçon sur 20 (18 minimum), appliquer les critères éliminatoires | `docs/revue-pedagogique/<id>.md` |
| Réalisateur | `agents/realisateur.md` | Découper la leçon en plans, sons et silences, sans aucun visage | `docs/storyboards/<id>.md` |

**La boucle :** si l'agent Sources ou le Pédagogue demande une correction, l'agent Scénario corrige, puis la leçon repasse par Sources. Le Réalisateur ne commence que quand le texte est fixé.

**La règle commune : créatif dans le cadre, fidèle dans le fond.** Le cadre (la situation d'aujourd'hui, la voix du narrateur, le rythme, les questions, la mise en scène) est libre. Le fond (les faits, les paroles, les gestes, les émotions des prophètes et des compagnons) ne vient que des sources fiables : le Coran avec le tafsir d'as-Sa'di, les recueils de hadiths reconnus, la Sira d'Ibn Hicham et *Le Nectar cacheté*.

## Les agents de la structure de l'appli

Deux agents s'occupent de l'appli elle-même (écrans, comptes, progression), pas des leçons.

| Agent | Fichier | Rôle | Ce qu'il produit |
| --- | --- | --- | --- |
| Designer fonctionnel | `agents/designer-fonctionnel.md` | Écrans, parcours, profils, motivation (arbre, badges, défis), d'après le marché et l'intérêt de l'enfant | `docs/conception/fonctionnel.md` |
| Architecte technique | `agents/architecte.md` | Modèle de données, organisation du code, comptes et serveur, découpage en étapes | `docs/conception/technique.md` |

Le Designer passe d'abord, l'Architecte part de son document. Le porteur du projet tranche les décisions qu'ils listent.
