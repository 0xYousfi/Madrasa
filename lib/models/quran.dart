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
    this.translation,
    this.translationSource,
  });

  final int number;
  final String name;
  final String nameAr;
  final List<String> verses;

  /// « Bismillah » affiché avant la sourate (absent pour al-Fatiha, où c'est le verset 1).
  final String? basmala;

  /// Traduction française du sens de chaque verset (Hamidullah, Complexe du Roi Fahd),
  /// lue depuis `assets/quran/traduction_fr/<numéro>.json`. Null si elle n'est pas encore là.
  final List<String>? translation;
  final String? translationSource;

  factory Surah.fromJson(Map<String, dynamic> j, {Map<String, dynamic>? translation}) {
    final verses = (j['verses'] as List).cast<String>();
    final fr = (translation?['versets'] as List?)?.cast<String>();
    return Surah(
      number: j['number'] as int,
      name: j['name'] as String,
      nameAr: j['name_ar'] as String,
      verses: verses,
      basmala: j['basmala'] as String?,
      // Une traduction incomplète n'est pas affichée.
      translation: fr != null && fr.length == verses.length ? fr : null,
      translationSource: translation?['source'] as String?,
    );
  }

  static final _cache = <int, Future<Surah>>{};

  static Future<Surah> load(int number) => _cache[number] ??= _load(number);

  static Future<Surah> _load(int number) async {
    final raw = jsonDecode(await rootBundle.loadString('assets/quran/$number.json'))
        as Map<String, dynamic>;
    Map<String, dynamic>? fr;
    try {
      fr = jsonDecode(await rootBundle.loadString('assets/quran/traduction_fr/$number.json'))
          as Map<String, dynamic>;
    } catch (_) {
      fr = null;
    }
    return Surah.fromJson(raw, translation: fr);
  }
}

/// Retire les renvois aux notes de bas de page, par exemple « [1105] ».
String withoutNoteMarks(String text) =>
    text.replaceAll(RegExp(r'\s*\[\d+\]'), '').trim();

/// La récitation, verset par verset : Ali al-Hudhaify (enregistrement du Complexe du Roi Fahd).
/// Les fichiers sont hébergés avec l'appli, dans `assets/audio/quran/`, et récupérés par
/// `tools/sources_coran.py` (voir docs/coran-texte-et-audio.md).
class QuranAudio {
  static const reciter = 'Ali al-Hudhaify';

  /// Fichier audio d'un verset, par exemple `audio/quran/112001.mp3`.
  static String asset(int surah, int verse) => 'audio/quran/${_pad(surah)}${_pad(verse)}.mp3';

  static String _pad(int n) => n.toString().padLeft(3, '0');
}
