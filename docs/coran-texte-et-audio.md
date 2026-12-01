# Le Coran dans l'appli : texte et récitation

## Le texte

Le texte des sourates est dans `assets/quran/<numéro>.json`. C'est le **texte uthmani de The Noble Qur'an Encyclopedia** (quranenc.com, à partir du Mushaf de Médine), repris tel quel du paquet `quran-json` 3.1.2 (licence CC-BY-SA 4.0).

- Personne ne tape ni ne corrige ce texte à la main, ni un agent ni un humain.
- Le test `test/quran_test.dart` vérifie le nombre de versets de chaque sourate.
- Les 14 sourates du programme sont présentes : 1 et 102 à 114.

Pour ajouter une sourate, la reprendre de la même source avec le même script, jamais en la recopiant.

## La récitation

Chaque verset se touche pour l'écouter. Un bouton fait écouter toute la sourate, verset après verset, en commençant par Bismillah (sauf al-Fatiha, où Bismillah est le verset 1).

- **Récitant provisoire :** Mahmoud Khalil al-Husary (récitation *murattal*, lente et claire, adaptée à l'apprentissage).
- **Fichiers :** lus en ligne depuis everyayah.com, un fichier par verset (`001001.mp3` = sourate 1, verset 1). Il faut donc une connexion internet.
- **Pour changer de récitant ou héberger nos propres fichiers :** modifier une seule ligne, `QuranAudio.baseUrl` dans `lib/models/quran.dart`.

## À décider par le comité

- [ ] Le choix du récitant (al-Husary, ou un autre : al-Minshawi, al-Afasy, un enseignant).
- [ ] Les droits d'utilisation des enregistrements, et l'hébergement : garder everyayah.com, ou héberger les fichiers nous-mêmes (recommandé avant une publication à grande échelle, pour ne pas dépendre d'un site extérieur).
- [ ] Afficher ou non une traduction du sens sous chaque verset, et laquelle.
