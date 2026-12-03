# Le Coran dans l'appli : texte, traduction et récitation

Règle commune : **personne ne tape ni ne corrige à la main** le texte arabe, la traduction ou les fichiers audio, ni un agent ni un humain. Tout vient de sources officielles, par des outils, avec la trace de la source et de la version.

## Le texte arabe

`assets/quran/<numéro>.json` : **texte uthmani de The Noble Qur'an Encyclopedia** (quranenc.com, d'après le Mushaf de Médine), repris tel quel du paquet `quran-json` 3.1.2 (licence CC-BY-SA 4.0). Le test `test/quran_test.dart` vérifie le nombre de versets. Les 18 sourates du programme sont présentes : 1, 93, 94, 95, 97 et 102 à 114. Les passages de grandes sourates du « Coran du soir » sont dans `assets/coran_du_soir.json` (texte ajouté par `tools/coran_du_soir.py`), leur traduction dans `assets/quran/traduction_fr/passages.json`.

**Versets cités par les leçons** (`assets/quran/cites/versets.json`) : le texte arabe de chaque verset cité dans les sources d'une leçon ou de la veillée du soir, pris du même paquet `quran-json` 3.1.2 par `tools/versets_cites.py`. Il s'affiche dans le volet « Pour les parents ». Le test `test/cited_verses_test.dart` vérifie que chaque référence a son texte et qu'il est identique à celui des sourates de l'appli. Après avoir ajouté une référence coranique dans une leçon, relancer l'outil (mode d'emploi en tête du fichier).

## La traduction française du sens

`assets/quran/traduction_fr/<numéro>.json` : **traduction de Muhammad Hamidullah publiée par le Complexe du Roi Fahd pour l'impression du Noble Coran (Médine)**, dans la version diffusée par QuranEnc.com (clé `french_hameedullah`). Chaque fichier garde la source, l'édition et les notes de bas de page.

**Version :** QuranEnc ne publie pas de numéro de version pour cette traduction (vérifié le 2 décembre 2026 : elle n'apparaît plus dans sa liste des traductions, qui ne propose en français que Rachid Maach et le Centre Noor International, mais son texte reste servi). À la place, l'outil note la **date du relevé** (1er décembre 2026) et une **empreinte** du texte (`aa9512013fdc12cd`) : si QuranEnc change un jour le texte, l'empreinte change et la date du relevé aussi. Le livre imprimé reste la référence que le comité compare.

Conditions de QuranEnc.com respectées : mention de la source et de la version, texte non modifié, aucune publicité, mise à jour avec la dernière version (relancer l'outil ci-dessous). Dans l'appli, seuls les renvois aux notes (« [1105] ») sont masqués à l'affichage ; le fichier reste intact.

## La récitation

`assets/audio/quran/<sourate><verset>.mp3` (par exemple `112001.mp3`) : **Ali al-Hudhaify**, imam de la Mosquée du Prophète ﷺ, récitation *murattal* lente et claire. Les fichiers sont **hébergés avec l'appli** : aucune dépendance à un site extérieur, et l'écoute marche aussi sans internet sur téléphone.

**Droits :** le Complexe du Roi Fahd offre ses enregistrements de récitations « pour leur usage libre et général dans les applications, les chaînes de diffusion et les sites internet » (https://qurancomplex.gov.sa/en/?p=3979). Les fichiers verset par verset sont repris d'everyayah.com ; la source exacte et l'empreinte de chaque fichier sont notées dans `docs/coran-sources.json`.

## Comment les fichiers arrivent

L'outil `tools/sources_coran.py` télécharge la récitation et la traduction de chaque sourate présente dans `assets/quran/`. Il est lancé par GitHub Actions (`.github/workflows/sources-coran.yml`) :
- automatiquement, quand l'outil ou la liste des sourates change sur `main` ;
- à la main, depuis l'onglet **Actions** du dépôt (« Récupérer la récitation et la traduction du Coran » → *Run workflow*), par exemple pour une nouvelle version de la traduction.

Il enregistre les fichiers dans le dépôt, puis relance la publication du site.

## À valider par le comité

- [ ] Confirmer que l'enregistrement d'al-Hudhaify repris est bien celui du Complexe du Roi Fahd (couvert par sa licence), ou choisir un autre récitant du Complexe.
- [ ] Comparer quelques versets de la traduction avec le livre imprimé par le Complexe (*Le Noble Coran et la traduction en langue française de ses sens*), et noter la version validée.
