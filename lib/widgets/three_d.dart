import 'dart:math' as math;
import 'dart:ui';

/// Une 3D légère, dessinée dans le code (sans moteur 3D) : des points, des rotations et une
/// projection en perspective. Convention : x vers la droite, y vers le haut, z vers le fond
/// (la caméra regarde vers +z ; une face tournée vers l'enfant a une normale vers -z).
class V3 {
  const V3(this.x, this.y, this.z);

  final double x, y, z;

  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double k) => V3(x * k, y * k, z * k);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;

  /// Rotation autour de l'axe vertical (y).
  V3 rotY(double a) => V3(x * math.cos(a) + z * math.sin(a), y, -x * math.sin(a) + z * math.cos(a));

  /// Rotation autour de l'axe horizontal (x).
  V3 rotX(double a) => V3(x, y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a));

  /// Les mêmes rotations, en angle droit exact (pour la logique des jeux, sans erreur d'arrondi).
  V3 rotY90(int quarter) {
    var v = this;
    for (var i = 0; i < ((quarter % 4) + 4) % 4; i++) {
      v = V3(v.z, v.y, -v.x);
    }
    return v;
  }

  V3 rotX90(int quarter) {
    var v = this;
    for (var i = 0; i < ((quarter % 4) + 4) % 4; i++) {
      v = V3(v.x, -v.z, v.y);
    }
    return v;
  }

  bool near(V3 o) => (x - o.x).abs() < 0.01 && (y - o.y).abs() < 0.01 && (z - o.z).abs() < 0.01;
}

/// Une caméra simple : vue de face, un peu de haut. [focal] et [distance] règlent la perspective.
class Camera3 {
  const Camera3({required this.center, required this.scale, this.distance = 9.0});

  final Offset center;
  final double scale;
  final double distance;

  Offset project(V3 p) {
    final k = distance / (distance + p.z);
    return center + Offset(p.x * scale * k, -p.y * scale * k);
  }
}

/// La caméra qui fait tenir [points] (déjà tournés comme à l'écran) dans [size], avec une
/// marge de [margin] de chaque côté. La perspective est comprise : la rangée de devant, plus
/// proche, sort plus grande que celle du fond. Diviser la taille par le nombre de cases ne
/// suffit pas (le labyrinthe 8×8 débordait d'environ 10 % sur un téléphone de 390 px).
Camera3 fitCamera(Iterable<V3> points, Size size, {double distance = 9.0, double margin = 0.04}) {
  final unit = Camera3(center: Offset.zero, scale: 1, distance: distance);
  var minX = double.infinity, maxX = -double.infinity, minY = double.infinity, maxY = -double.infinity;
  for (final p in points) {
    final o = unit.project(p);
    minX = math.min(minX, o.dx);
    maxX = math.max(maxX, o.dx);
    minY = math.min(minY, o.dy);
    maxY = math.max(maxY, o.dy);
  }
  if (minX > maxX) return Camera3(center: size.center(Offset.zero), scale: 1, distance: distance);
  // La projection est proportionnelle à l'échelle : on mesure à l'échelle 1, puis on agrandit.
  final w = math.max(maxX - minX, 1e-6), h = math.max(maxY - minY, 1e-6);
  final scale = math.min(size.width * (1 - 2 * margin) / w, size.height * (1 - 2 * margin) / h);
  final mid = Offset((minX + maxX) / 2, (minY + maxY) / 2);
  return Camera3(center: size.center(Offset.zero) - mid * scale, scale: scale, distance: distance);
}

/// Assombrit ou éclaircit une couleur (lumière d'une face).
Color shade(Color c, double k) {
  int ch(double v) => (v * 255).round().clamp(0, 255);
  if (k >= 0) {
    return Color.fromARGB(255, ch(c.r + (1 - c.r) * k), ch(c.g + (1 - c.g) * k), ch(c.b + (1 - c.b) * k));
  }
  return Color.fromARGB(255, ch(c.r * (1 + k)), ch(c.g * (1 + k)), ch(c.b * (1 + k)));
}
