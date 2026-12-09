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

/// Pour recopier ou écrire sous la dictée : l'enfant écrit où il veut, à la taille qu'il veut.
/// On remet son tracé dans la boîte du modèle (même place, même taille), puis on compare.
List<List<Offset>> recaler(List<List<Offset>> traits, Rect modele) {
  final points = [for (final t in traits) ...t];
  if (points.isEmpty || modele.isEmpty) return traits;
  var x0 = points.first.dx, x1 = x0, y0 = points.first.dy, y1 = y0;
  for (final p in points) {
    x0 = min(x0, p.dx);
    x1 = max(x1, p.dx);
    y0 = min(y0, p.dy);
    y1 = max(y1, p.dy);
  }
  final w = x1 - x0, h = y1 - y0;
  // Un trait presque droit (comme alif) : on garde les proportions, au lieu d'étirer.
  final sy = h < 1 ? 1.0 : modele.height / h;
  final sx = w < modele.width * 0.25 || w < 1 ? sy : modele.width / w;
  final cx = (x0 + x1) / 2, cy = (y0 + y1) / 2;
  return [
    for (final t in traits)
      [for (final p in t) Offset(modele.center.dx + (p.dx - cx) * sx, modele.center.dy + (p.dy - cy) * sy)],
  ];
}

/// La boîte de l'encre d'une grille (en pixels), ou Rect.zero.
Rect boiteEncre(List<bool> encre, int colonnes, int lignes, double cote) {
  var x0 = colonnes, x1 = -1, y0 = lignes, y1 = -1;
  for (var y = 0; y < lignes; y++) {
    for (var x = 0; x < colonnes; x++) {
      if (!encre[y * colonnes + x]) continue;
      x0 = min(x0, x);
      x1 = max(x1, x);
      y0 = min(y0, y);
      y1 = max(y1, y);
    }
  }
  if (x1 < 0) return Rect.zero;
  return Rect.fromLTRB(x0 * cote, y0 * cote, (x1 + 1) * cote, (y1 + 1) * cote);
}
