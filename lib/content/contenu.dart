import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show ByteData, rootBundle;

/// D'où vient le contenu (leçons, chemin, frise, histoires, audio).
/// Aujourd'hui : les fichiers embarqués dans l'appli. Demain : un pack téléchargé et gardé
/// en cache (docs/conception/technique.md, « Le pack de contenu »). Les écrans et les modèles
/// ne le savent pas : ils passent toujours par [Contenu].
abstract class SourceDeContenu {
  Future<String> texte(String chemin);
  Future<ByteData> octets(String chemin);

  /// Un son à jouer. [chemin] commence par « assets/ ».
  Source audio(String chemin);
}

/// Les fichiers embarqués dans l'appli (le dossier `assets/`).
class SourceEmbarquee implements SourceDeContenu {
  const SourceEmbarquee();

  @override
  Future<String> texte(String chemin) => rootBundle.loadString(chemin);

  @override
  Future<ByteData> octets(String chemin) => rootBundle.load(chemin);

  @override
  Source audio(String chemin) =>
      AssetSource(chemin.startsWith('assets/') ? chemin.substring('assets/'.length) : chemin);
}

/// Le seul point d'entrée du contenu (règle 5 de l'Architecte : une seule source).
class Contenu {
  Contenu._();

  /// La source utilisée. Les tests peuvent la remplacer.
  static SourceDeContenu source = const SourceEmbarquee();

  static Future<String> texte(String chemin) => source.texte(chemin);

  static Future<dynamic> json(String chemin) async => jsonDecode(await source.texte(chemin));

  static Future<ByteData> octets(String chemin) => source.octets(chemin);

  static Source audio(String chemin) => source.audio(chemin);

  /// Où sont publiés les médias lourds (vidéos, affiches) : le bucket Cloudflare R2 « media »,
  /// rempli par .github/workflows/r2.yml. Une seule adresse à changer le jour où un nom de
  /// domaine est branché sur le bucket.
  static String baseMedias = 'https://pub-b4700b8d57a545ba9607495c3e737bbd.r2.dev/videos/';

  /// Adresse d'un média publié, par exemple `sira-khadija.mp4`.
  static Uri media(String fichier) => Uri.parse('$baseMedias$fichier');

  /// Les sons lourds (histoires du soir, voix des questions) : même bucket, dossier audio/
  /// (dans le dépôt : medias/audio/). Hors de l'appli, pour la garder légère.
  static String baseAudio = 'https://pub-b4700b8d57a545ba9607495c3e737bbd.r2.dev/audio/';

  /// Un son en ligne, par exemple `soir/papi-adam.mp3`.
  static Source audioEnLigne(String chemin) => UrlSource('$baseAudio$chemin');

  static Future<Manifeste>? _manifeste;

  /// Le manifeste du pack de contenu (`assets/contenu.json`) : sa version et ses fichiers.
  static Future<Manifeste> manifeste() =>
      _manifeste ??= texte('assets/contenu.json').then(Manifeste.parse);
}

/// Le manifeste d'un pack de contenu : sa version, et la liste de ses fichiers.
class Manifeste {
  const Manifeste({required this.version, required this.schema, required this.fichiers});

  final String version;
  final int schema;

  /// Chaque fichier du pack et sa taille en octets.
  final Map<String, int> fichiers;

  factory Manifeste.parse(String json) {
    final raw = jsonDecode(json) as Map<String, dynamic>;
    return Manifeste(
      version: raw['version'] as String,
      schema: raw['schema'] as int,
      fichiers: {
        for (final f in raw['fichiers'] as List)
          (f as Map<String, dynamic>)['chemin'] as String: f['taille'] as int,
      },
    );
  }
}
