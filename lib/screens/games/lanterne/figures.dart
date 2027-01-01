import 'dart:math' as math;
import 'dart:ui';

/// Les pièces de la lanterne (docs/jeux/lanterne.md) : les figures, les niveaux et la géométrie.
/// Chaque figure est faite de pièces qui ne se chevauchent pas (vérifié par tools/jeux/figures_lanterne.py),
/// en unités : une pièce fait au moins 0,5 unité carrée, pour rester facile à prendre du doigt.

const figuresLanterne = <String, List<List<Offset>>>{
  'maison': [
    [Offset(-0.3, 1.6), Offset(1.5, 0), Offset(3.3, 1.6)],
    [Offset(0, 1.6), Offset(3, 1.6), Offset(3, 4.2), Offset(0, 4.2)],
    [Offset(0.6, 4.2), Offset(2.4, 4.2), Offset(2.4, 4.8), Offset(0.6, 4.8)],
  ],
  'bateau': [
    [Offset(2.6, 0), Offset(2.6, 2.4), Offset(4.4, 2.4)],
    [Offset(0.6, 2.6), Offset(4.4, 2.6), Offset(4.4, 3.6), Offset(0.6, 3.6)],
    [Offset(-0.6, 2.6), Offset(0.6, 2.6), Offset(0.6, 3.6)],
    [Offset(4.4, 2.6), Offset(5.6, 2.6), Offset(4.4, 3.6)],
  ],
  'lanterne': [
    [Offset(1.5, 0), Offset(2.5, 0), Offset(2.5, 1), Offset(1.5, 1)],
    [Offset(0.5, 2.5), Offset(2, 1), Offset(3.5, 2.5)],
    [Offset(0.5, 2.5), Offset(3.5, 2.5), Offset(0.5, 5.5)],
    [Offset(3.5, 2.5), Offset(3.5, 5.5), Offset(0.5, 5.5)],
    [Offset(1, 5.5), Offset(3, 5.5), Offset(3, 6.3), Offset(1, 6.3)],
    [Offset(1.2, 6.3), Offset(2.8, 6.3), Offset(2, 7.3)],
  ],
  'palmier': [
    [Offset(2.5, 3), Offset(0, 1), Offset(0.8, 3.6)],
    [Offset(2.5, 3), Offset(1, 0), Offset(0, 1)],
    [Offset(2.5, 3), Offset(1.5, -0.3), Offset(3.5, -0.3)],
    [Offset(2.5, 3), Offset(4, 0), Offset(5, 1)],
    [Offset(2.5, 3), Offset(5, 1), Offset(4.2, 3.6)],
    [Offset(2.15, 3.3), Offset(2.95, 3.3), Offset(2.75, 6.5), Offset(1.95, 6.5)],
    [Offset(0.8, 6.5), Offset(4.2, 6.5), Offset(4.2, 7.1), Offset(0.8, 7.1)],
  ],
  'chameau': [
    [Offset(1.5, 1.5), Offset(4.5, 1.5), Offset(4.5, 3), Offset(1.5, 3)],
    [Offset(2, 1.5), Offset(3, 0.3), Offset(4, 1.5)],
    [Offset(4.5, 1.5), Offset(5.5, 0.5), Offset(5.5, 1.5), Offset(4.5, 2.5)],
    [Offset(5.5, 0.3), Offset(7, 1.0), Offset(5.5, 1.7)],
    [Offset(3.6, 3), Offset(4.4, 3), Offset(4.4, 4.8), Offset(3.6, 4.8)],
    [Offset(1.6, 3), Offset(2.4, 3), Offset(2.4, 4.8), Offset(1.6, 4.8)],
    [Offset(1.5, 1.5), Offset(0.5, 2.8), Offset(1.5, 2.6)],
  ],};

/// Le nom d'une figure, et ce qu'on peut faire ensuite avec Papa ou Maman (la vraie vie).
const nomsLanterne = {
  'maison': 'la maison',
  'bateau': 'le bateau',
  'lanterne5': 'la lanterne',
  'lanterne': 'la lanterne',
  'palmier': 'le palmier',
  'chameau': 'le chameau',
};

const missionLanterne = 'Avec Papa ou Maman, découpe des carrés et des triangles dans du papier. '
    'Construis une figure, et montre-la à ta famille.';

/// Un niveau : les figures possibles, les contours des pièces dans l'ombre (aide), le pas de rotation
/// (0 : les pièces arrivent déjà dans le bon sens), les pièces en trop, et les faux dépôts permis pour gagner.
typedef NiveauLanterne = ({List<String> figures, bool contours, int pas, int intrus, int fauxMax});

const niveauxLanterne = <int, NiveauLanterne>{
  1: (figures: ['maison'], contours: true, pas: 0, intrus: 0, fauxMax: 3),
  2: (figures: ['bateau'], contours: true, pas: 0, intrus: 0, fauxMax: 3),
  3: (figures: ['lanterne5'], contours: true, pas: 0, intrus: 0, fauxMax: 4),
  4: (figures: ['maison', 'bateau'], contours: true, pas: 90, intrus: 0, fauxMax: 4),
  5: (figures: ['lanterne'], contours: false, pas: 0, intrus: 0, fauxMax: 4),
  6: (figures: ['lanterne5', 'bateau'], contours: false, pas: 90, intrus: 0, fauxMax: 4),
  7: (figures: ['palmier', 'chameau'], contours: true, pas: 90, intrus: 0, fauxMax: 5),
  8: (figures: ['palmier', 'chameau', 'lanterne'], contours: false, pas: 90, intrus: 0, fauxMax: 5),
  9: (figures: ['lanterne', 'bateau'], contours: true, pas: 45, intrus: 0, fauxMax: 5),
  10: (figures: ['palmier', 'chameau'], contours: false, pas: 45, intrus: 0, fauxMax: 5),
  11: (figures: ['palmier', 'chameau', 'lanterne'], contours: false, pas: 45, intrus: 1, fauxMax: 4),
  12: (figures: ['palmier', 'chameau', 'lanterne'], contours: false, pas: 45, intrus: 2, fauxMax: 3),
};

/// Les pièces d'une figure (la lanterne à 5 pièces n'a pas de pied).
List<List<Offset>> piecesDe(String figure) {
  if (figure == 'lanterne5') return figuresLanterne['lanterne']!.sublist(0, 5);
  return figuresLanterne[figure]!;
}

/// Les pièces en trop (niveaux 11 et 12) : des formes qui ne vont nulle part dans les figures.
const intrusLanterne = <List<Offset>>[
  [Offset(0, 0), Offset(1.3, 0), Offset(1.3, 0.7), Offset(0, 0.7)],
  [Offset(0, 0), Offset(1.4, 0), Offset(0.7, 1.2)],
];

Offset centre(List<Offset> p) {
  var x = 0.0, y = 0.0;
  for (final o in p) {
    x += o.dx;
    y += o.dy;
  }
  return Offset(x / p.length, y / p.length);
}

/// La pièce tournée de [degres] autour de son centre.
List<Offset> tourner(List<Offset> p, double degres) {
  if (degres % 360 == 0) return p;
  final c = centre(p), a = degres * math.pi / 180, co = math.cos(a), si = math.sin(a);
  return [
    for (final o in p) Offset(c.dx + (o.dx - c.dx) * co - (o.dy - c.dy) * si, c.dy + (o.dx - c.dx) * si + (o.dy - c.dy) * co)
  ];
}

/// Deux pièces ont-elles la même forme, dans le même sens ? (les mêmes sommets autour de leur centre)
/// Deux pièces pareilles s'échangent : un triangle va dans n'importe quel trou de sa forme.
bool memeForme(List<Offset> a, List<Offset> b, {double tol = 0.06}) {
  if (a.length != b.length) return false;
  final ca = centre(a), cb = centre(b);
  for (final p in a) {
    if (!b.any((q) => ((p - ca) - (q - cb)).distance < tol)) return false;
  }
  return true;
}

/// Le point est-il dans le polygone ?
bool dansPolygone(Offset p, List<Offset> poly) {
  var dedans = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final a = poly[i], b = poly[j];
    if ((a.dy > p.dy) != (b.dy > p.dy) && p.dx < (b.dx - a.dx) * (p.dy - a.dy) / (b.dy - a.dy) + a.dx) dedans = !dedans;
  }
  return dedans;
}

/// Le cadre d'un ensemble de points.
Rect cadreDe(Iterable<Offset> pts) {
  var l = double.infinity, t = double.infinity, r = -double.infinity, b = -double.infinity;
  for (final p in pts) {
    l = math.min(l, p.dx);
    t = math.min(t, p.dy);
    r = math.max(r, p.dx);
    b = math.max(b, p.dy);
  }
  return Rect.fromLTRB(l, t, r, b);
}
