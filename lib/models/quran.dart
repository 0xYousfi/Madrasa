import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Une sourate, lue depuis `assets/quran/<numéro>.json`.
/// Le texte uthmani vient de The Noble Qur'an Encyclopedia : ne jamais le modifier à la main.
class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.nameAr,
    required this.verses,
    this.basmala,
  });

  final int number;
  final String name;
  final String nameAr;
  final List<String> verses;

  /// « Bismillah » affiché avant la sourate (absent pour al-Fatiha, où c'est le verset 1).
  final String? basmala;

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        number: j['number'] as int,
        name: j['name'] as String,
        nameAr: j['name_ar'] as String,
        verses: (j['verses'] as List).cast<String>(),
        basmala: j['basmala'] as String?,
      );

  static final _cache = <int, Future<Surah>>{};

  static Future<Surah> load(int number) => _cache[number] ??= rootBundle
      .loadString('assets/quran/$number.json')
      .then((raw) => Surah.fromJson(jsonDecode(raw) as Map<String, dynamic>));
}

/// La récitation, verset par verset.
/// Le récitant et l'hébergement des fichiers sont à valider par le comité :
/// pour changer de récitant ou héberger nos propres fichiers, il suffit de changer [baseUrl].
class QuranAudio {
  static const reciter = 'Mahmoud Khalil al-Husary';
  static const baseUrl = 'https://everyayah.com/data/Husary_128kbps';

  /// Adresse du fichier audio d'un verset, par exemple `.../112001.mp3`.
  static String url(int surah, int verse) => '$baseUrl/${_pad(surah)}${_pad(verse)}.mp3';

  static String _pad(int n) => n.toString().padLeft(3, '0');
}
