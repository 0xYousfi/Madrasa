# Les mots arabes, enregistrés par une vraie voix

La voix de synthèse française ne prononce pas bien l'arabe. Les mots arabes des vidéos sont donc enregistrés par une vraie personne (un parent, un enseignant), puis insérés dans la phrase française.

## Les enregistrements à faire

| Fichier | Ce qu'il faut dire | Vidéos |
| --- | --- | --- |
| `allah` | Allah (اللَّه) | presque toutes |
| `saw` | ṣalla Llāhu ʿalayhi wa sallam (صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ) | presque toutes |
| `muhammad` | Muḥammad (مُحَمَّد) | naissance |
| `muhammad_saw` | Muḥammad, ṣalla Llāhu ʿalayhi wa sallam | orphelin, naissance |
| `alhamdulillah` | al-ḥamdu lillāh (الْحَمْدُ لِلَّه) | Allah m'a créé |
| `bismillah` | bismillāh (بِسْمِ اللَّه) | Bismillah |
| `bismillah_complet` | bismillāhi r-raḥmāni r-raḥīm | Bismillah |
| `salam_alaykum` | as-salāmu ʿalaykum (السَّلَامُ عَلَيْكُمْ) | Salam |
| `salam_alayka_rahma` | as-salāmu ʿalayka wa raḥmatu Llāh | Salam |
| `kaaba` | al-Kaʿba (الْكَعْبَة) | orphelin, naissance |
| `abd_al_muttalib` | ʿAbd al-Muṭṭalib (عَبْدُ الْمُطَّلِب) | orphelin |
| `abou_talib` | Abū Ṭālib (أَبُو طَالِب) | orphelin |
| `ibrahim` | Ibrāhīm (إِبْرَاهِيم) | Allah est Unique |
| `jazak_allahu_khayran` | jazāka Llāhu khayran (جَزَاكَ اللَّهُ خَيْرًا) | Dire merci |

Les versets du Coran ne sont pas enregistrés ici : les vidéos utilisent la récitation d'al-Hudhaify (`assets/audio/quran/`).

## Comment enregistrer

- Avec le dictaphone du téléphone, dans une pièce calme, le téléphone à 20 cm de la bouche.
- Un fichier par mot, avec le nom du tableau. Laisser une demi-seconde de silence avant et après.
- Parler posément, avec une voix douce, à un rythme calme.
- Déposer les fichiers dans ce dossier, dans n'importe quel format (m4a, mp3, wav) : Claude les convertit en `.wav`.

Dès que tous les mots d'une phrase sont là, GitHub refabrique la voix de cette phrase avec ces enregistrements. Tant qu'il en manque un, la phrase garde la voix française seule.
