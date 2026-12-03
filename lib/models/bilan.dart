import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Numéro du soir dans l'année (0 le 1er janvier). Compté en dates UTC pour que le passage
/// à l'heure d'été ne fasse pas sauter ou répéter un soir.
int nightOfYear([DateTime? now]) {
  final n = now ?? DateTime.now();
  return DateTime.utc(n.year, n.month, n.day).difference(DateTime.utc(n.year)).inDays;
}

/// Ce qui passe ce soir dans une liste de [length] éléments, quand sa veillée revient tous les
/// [rounds] soirs : ça change **chaque soir** (même si l'enfant choisit cette veillée tous les soirs),
/// et les soirs où elle revient d'elle-même, on parcourt toute la liste sans en sauter.
int nightlyIndex(int length, int rounds, [DateTime? now]) {
  final d = nightOfYear(now);
  final r = rounds < 1 ? 1 : rounds;
  return (d ~/ r + d % r) % length;
}

/// Le petit bilan du soir (assets/veillee.json, clé « bilan ») : ma journée, mon cœur,
/// une question pour parler, et une bonne intention pour demain. Chaque texte a sa voix
/// dans assets/audio/bilan/<clé>.mp3 (tools/voix/bilan.py).
class BilanContent {
  BilanContent(this.json);

  final Map<String, dynamic> json;

  static Future<BilanContent>? _cache;
  static Future<BilanContent> load() => _cache ??= () async {
        final raw = jsonDecode(await rootBundle.loadString('assets/veillee.json')) as Map<String, dynamic>;
        return BilanContent(raw['bilan'] as Map<String, dynamic>);
      }();

  Map<String, dynamic> section(String key) => json[key] as Map<String, dynamic>;
  List<Map<String, dynamic>> get feelings => [for (final c in json['coeurs'] as List) c as Map<String, dynamic>];
  List<String> get questions => [for (final q in json['questions'] as List) q as String];
  List<Map<String, dynamic>> get intentions =>
      [for (final c in json['intentions'] as List) c as Map<String, dynamic>];

  Map<String, dynamic>? intention(String? id) {
    for (final i in intentions) {
      if (i['id'] == id) return i;
    }
    return null;
  }

  /// Numéro du jour dans l'année : la question et les intentions proposées changent chaque soir.
  static int get dayOfYear => nightOfYear();

  String get questionTonight => questions[dayOfYear % questions.length];

  /// Trois intentions proposées ce soir, à tour de rôle.
  List<Map<String, dynamic>> get intentionsTonight {
    final all = intentions;
    final start = (dayOfYear * 3) % all.length;
    return [for (var k = 0; k < 3; k++) all[(start + k) % all.length]];
  }

  static const _icons = <String, IconData>{
    'content': Icons.sentiment_very_satisfied_rounded,
    'fatigue': Icons.bedtime_rounded,
    'triste': Icons.sentiment_dissatisfied_rounded,
    'fache': Icons.sentiment_very_dissatisfied_rounded,
    'table': Icons.restaurant_rounded,
    'repas': Icons.lunch_dining_rounded,
    'sourire': Icons.sentiment_satisfied_alt_rounded,
    'salam': Icons.waving_hand_rounded,
    'jouets': Icons.toys_rounded,
    'coeur': Icons.favorite_rounded,
    'partager': Icons.volunteer_activism_rounded,
    'invocation': Icons.auto_awesome_rounded,
    'eau': Icons.water_drop_rounded,
  };

  static IconData icon(String? name) => _icons[name] ?? Icons.star_rounded;

  static Color color(String? hex) => Color(int.parse('FF${hex ?? 'F4E3A1'}', radix: 16));

  static String audio(String key) => 'audio/bilan/$key.mp3';
}
