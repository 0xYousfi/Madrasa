import 'dart:math';
import 'dart:ui';

/// « Je trace » : le tracé de l'enfant suit-il la lettre ? (docs/arabe/programme.md)
///
/// La lettre est une grille de cases « encre ». Le tracé du doigt est épais : il marque les cases
/// proches. On regarde deux choses, avec indulgence (l'enfant a 6 ans, et un gros doigt) :
/// - la **couverture** : la part de la lettre que le doigt a parcourue ;
/// - la **justesse** : la part du tracé qui reste sur la lettre (à quelques cases près).
class ScoreTrace {
  const ScoreTrace(this.couverture, this.justesse);

  final double couverture;
  final double justesse;

  static const couvertureMin = 0.55;
  static const justesseMin = 0.7;

  bool get reussi => couverture >= couvertureMin && justesse >= justesseMin;
}

ScoreTrace scoreTrace({
  required List<bool> encre,
  required int colonnes,
  required int lignes,
  required double cote,
  required List<List<Offset>> traits,
  required double rayon,
  int tolerance = 2,
}) {
  final touche = List<bool>.filled(colonnes * lignes, false);
  final r = (rayon / cote).ceil();
  void marquer(Offset p) {
    final cx = (p.dx / cote).floor(), cy = (p.dy / cote).floor();
    for (var y = max(0, cy - r); y <= min(lignes - 1, cy + r); y++) {
      for (var x = max(0, cx - r); x <= min(colonnes - 1, cx + r); x++) {
        final centre = Offset((x + 0.5) * cote, (y + 0.5) * cote);
        if ((centre - p).distance <= rayon) touche[y * colonnes + x] = true;
      }
    }
  }

  for (final t in traits) {
    for (var i = 0; i < t.length; i++) {
      marquer(t[i]);
      if (i == 0) continue;
      // Entre deux points du doigt, on remplit le trait.
      final a = t[i - 1], b = t[i];
      final n = ((b - a).distance / (cote / 2)).ceil();
      for (var k = 1; k < n; k++) {
        marquer(Offset.lerp(a, b, k / n)!);
      }
    }
  }

  // La lettre élargie de quelques cases : un tracé un peu à côté reste juste.
  final large = List<bool>.filled(colonnes * lignes, false);
  for (var y = 0; y < lignes; y++) {
    for (var x = 0; x < colonnes; x++) {
      if (!encre[y * colonnes + x]) continue;
      for (var yy = max(0, y - tolerance); yy <= min(lignes - 1, y + tolerance); yy++) {
        for (var xx = max(0, x - tolerance); xx <= min(colonnes - 1, x + tolerance); xx++) {
          large[yy * colonnes + xx] = true;
        }
      }
    }
  }

  var nEncre = 0, nCouvert = 0, nTouche = 0, nJuste = 0;
  for (var i = 0; i < encre.length; i++) {
    if (encre[i]) {
      nEncre++;
      if (touche[i]) nCouvert++;
    }
    if (touche[i]) {
      nTouche++;
      if (large[i]) nJuste++;
    }
  }
  return ScoreTrace(nEncre == 0 ? 0 : nCouvert / nEncre, nTouche == 0 ? 0 : nJuste / nTouche);
}
