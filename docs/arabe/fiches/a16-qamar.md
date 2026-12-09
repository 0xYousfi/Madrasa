# Fiche d'atelier : a16-qamar (« الْقَمَر »)

- **Place sur le chemin :** Niveau 6, série 1, juste après la leçon « ال : les lettres lunaires » (`arabe-al-lunaire`). Étape `"atelier": "a16-qamar"` à placer dans `assets/path.json`.
- **Définition :** `assets/arabe/ateliers.json` : pas de lettre nouvelle (`nouvelles: []`), voyelles connues ; exercices `lire-mot`, `sens`, `place`, `ecrite` ; J'écris : `mot:dictee` deux fois ; Je dis : `mot` deux fois.
- **Les mots (thème « al » de `assets/arabe/mots.json`, 15 mots, tous lunaires et déjà connus sans ال) :** الْقَمَر، الْبَيْت، الْبَاب، الْكِتَاب، الْقَلَم، الْوَلَد، الْجَمَل، الْعِنَب، الْيَد، الْبَحْر, et du Coran, lus seuls : الْحَمْدُ (1:2)، الْفِيل (105:1)، الْعَصْر (103:1)، الْفَلَق (113:1)، الْكَوْثَر (108:1). Ni mot solaire, ni اللَّه.
- **Dans cet atelier, seulement ces mots** (`Arabe.motsPour`, `lib/models/arabe.dart`) : « Comment se lit ce mot ? » (al-bayt), « Que veut dire ce mot ? », « Où est la lettre… ? ». **Avant lui** (ateliers a01 à a15, et « Je me souviens »), les mots avec ال ne sont jamais montrés ; **après lui**, tous les mots.
- **Questions écrites à la main (`a16-01` à `a16-22`, `assets/arabe/questions.json`) :** lire (al-bayt / bayt / a-bayt), « ajoute ال » (بَيْت → الْبَيْت), le mot sans ال parmi trois mots proches (قَلَم, الْقَلَم, الْقَمَر ; remplace « où est ال ? », trop facile : Pédagogue, 9 décembre 2026), la lettre juste après ال (le repère des solaires), le soukoun sur le ل, le sens de ال (« le, la »), entendre et toucher le mot (al-bab), les mots du Coran (al-hamdou, al-'asr, al-falaq, al-kawthar), l'alif qui ne donne pas la main.
- **Rappel :** 2 exercices sur 7 portent sur les lettres d'avant (celles qui reviennent aujourd'hui d'abord) ou sur les questions écrites des ateliers d'avant.
- **J'écris (niveau 6) :** la dictée d'un mot avec ال lunaire (الْبَاب, الْقَمَر, الْيَد…) : l'enfant entend le mot et l'écrit de mémoire. Les signes se posent en touchant (décision du porteur du projet).
- **Je dis :** un mot avec ال (الْقَمَر, الْحَمْدُ…), à dire en faisant bien entendre le ل.
- **Réussi :** 5 bonnes réponses sur 7, comme les autres ateliers.
- **À faire :** les voix provisoires des 15 mots et des 22 questions (`python3 tools/voix/arabe.py voix.onnx`) ; relecture du Concepteur de jeux (mécanique) et du Pédagogue (difficulté).
