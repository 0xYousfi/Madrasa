import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// La sauvegarde de la progression, sans serveur (décidé le 8 décembre 2026).
///
/// Tout ce que l'appli retient est enregistré sur l'appareil (profils, progression, missions,
/// révisions, veillée, jeux, temps d'écran, code parent). Le parent crée un **code de
/// sauvegarde** : un texte qu'il copie et garde où il veut (ses notes, un e-mail à lui-même).
/// Sur un nouvel appareil, ou après avoir vidé le navigateur, il colle ce code : tout revient.
/// Rien ne quitte l'appareil sans que le parent le copie lui-même.
class Sauvegarde {
  Sauvegarde._();

  static const prefixe = 'EXPLO1:';
  static const _derniereCle = 'sauvegarde.derniere';

  static String _jour(DateTime d) => d.toIso8601String().substring(0, 10);

  /// Le jour (AAAA-MM-JJ) du dernier code créé, ou null.
  static String? derniere(SharedPreferences prefs) => prefs.getString(_derniereCle);

  /// Crée le code de sauvegarde de tout l'appareil.
  static String exporter(SharedPreferences prefs, {DateTime? now}) {
    final donnees = <String, dynamic>{};
    for (final k in prefs.getKeys()) {
      if (k == _derniereCle) continue;
      final v = prefs.get(k);
      // Une liste est marquée, pour la distinguer d'un texte au retour.
      donnees[k] = v is List ? {'liste': v.map((e) => e.toString()).toList()} : v;
    }
    final jour = _jour(now ?? DateTime.now());
    final json = jsonEncode({'version': 1, 'date': jour, 'donnees': donnees});
    prefs.setString(_derniereCle, jour);
    return prefixe + base64Url.encode(utf8.encode(json));
  }

  /// Lit un code (espaces et retours à la ligne ignorés). Null s'il n'est pas valable.
  static ({String date, int profils, Map<String, dynamic> donnees})? lire(String code) {
    final propre = code.replaceAll(RegExp(r'\s'), '');
    if (!propre.startsWith(prefixe)) return null;
    try {
      final brut = base64Url.normalize(propre.substring(prefixe.length));
      final j = jsonDecode(utf8.decode(base64Url.decode(brut))) as Map<String, dynamic>;
      if (j['version'] != 1) return null;
      final donnees = j['donnees'] as Map<String, dynamic>;
      final liste = donnees['profils.liste'];
      final profils = liste is String ? (jsonDecode(liste) as List).length : 0;
      return (date: j['date'] as String, profils: profils, donnees: donnees);
    } catch (_) {
      return null;
    }
  }

  /// Remplace tout ce qui est enregistré sur cet appareil par le contenu du code.
  /// Renvoie false si le code n'est pas valable (rien n'est alors changé).
  static Future<bool> restaurer(SharedPreferences prefs, String code) async {
    final lu = lire(code);
    if (lu == null) return false;
    for (final k in prefs.getKeys().toList()) {
      await prefs.remove(k);
    }
    for (final e in lu.donnees.entries) {
      final v = e.value;
      if (v is Map && v['liste'] is List) {
        await prefs.setStringList(e.key, [for (final x in v['liste'] as List) x as String]);
      } else if (v is bool) {
        await prefs.setBool(e.key, v);
      } else if (v is int) {
        await prefs.setInt(e.key, v);
      } else if (v is double) {
        await prefs.setDouble(e.key, v);
      } else if (v is String) {
        await prefs.setString(e.key, v);
      }
    }
    await prefs.setString(_derniereCle, lu.date);
    return true;
  }
}
