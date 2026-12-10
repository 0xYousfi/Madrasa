import 'dart:convert';
import '../content/contenu.dart';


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
    final verses = [for (final v in (j['verses'] as List).cast<String>()) uthmani(v)];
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
    // Le texte et la traduction sont demandés en même temps.
    final text = Contenu.texte('assets/quran/$number.json');
    final translation = Contenu
        .texte('assets/quran/traduction_fr/$number.json')
        .then<String?>((s) => s, onError: (Object _) => null);
    final raw = jsonDecode(await text) as Map<String, dynamic>;
    final frRaw = await translation;
    final fr = frRaw == null ? null : jsonDecode(frRaw) as Map<String, dynamic>;
    return Surah.fromJson(raw, translation: fr);
  }
}

/// Retire les renvois aux notes de bas de page, par exemple « [1105] » ou « [ 1077] »
/// (la source met parfois des espaces dans les crochets). Les ajouts du traducteur entre
/// crochets, comme « [Seul] », restent : ce sont des mots, pas des nombres.
String withoutNoteMarks(String text) =>
    text.replaceAll(RegExp(r'\s*\[\s*\d+\s*\]'), '').trim();

/// La récitation, verset par verset : Ali al-Hudhaify (enregistrement du Complexe du Roi Fahd).
/// Les fichiers sont hébergés avec l'appli, dans `assets/audio/quran/`, et récupérés par
/// `tools/sources_coran.py` (voir docs/coran-texte-et-audio.md).
class QuranAudio {
  static const reciter = 'Ali al-Hudhaify';

  /// Fichier audio d'un verset, par exemple `audio/quran/112001.mp3`.
  static String asset(int surah, int verse) => 'audio/quran/${_pad(surah)}${_pad(verse)}.mp3';

  static String _pad(int n) => n.toString().padLeft(3, '0');
}

/// Le texte uthmani source note un tanwin de damma avec U+065E, absent de la police
/// Amiri Quran (une case vide s'affichait, sourates 93, 97, 104, 107, 109) : on l'écrit U+064C,
/// comme pour les vidéos (tools/videos/kit.py).
String uthmani(String verset) => verset.replaceAll('\u065E', '\u064C');

/// Texte arabe d'un passage du Coran cité par une leçon (assets/quran/cites/versets.json,
/// produit par tools/versets_cites.py à partir du même texte uthmani que les sourates).
class CitedPassage {
  const CitedPassage({required this.surah, required this.nameAr, required this.from, required this.verses});

  final int surah;
  final String nameAr;
  final int from;
  final List<String> verses;

  /// Les versets cités, par référence écrite dans la leçon (« Sourate al-Baqara (2), versets 30-37 »).
  static Future<Map<String, CitedPassage>> all() => _cache ??= _load();
  static Future<Map<String, CitedPassage>>? _cache;

  static Future<Map<String, CitedPassage>> _load() async {
    final raw = jsonDecode(await Contenu.texte('assets/quran/cites/versets.json')) as Map<String, dynamic>;
    final refs = raw['references'] as Map<String, dynamic>;
    return {
      for (final e in refs.entries)
        e.key: CitedPassage(
          surah: (e.value as Map<String, dynamic>)['sourate'] as int,
          nameAr: e.value['nom'] as String,
          from: e.value['de'] as int,
          verses: [for (final v in e.value['versets'] as List) uthmani(v as String)],
        ),
    };
  }
}
