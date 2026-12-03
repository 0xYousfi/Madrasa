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

/// Assombrit ou éclaircit une couleur (lumière d'une face).
Color shade(Color c, double k) {
  int ch(double v) => (v * 255).round().clamp(0, 255);
  if (k >= 0) {
    return Color.fromARGB(255, ch(c.r + (1 - c.r) * k), ch(c.g + (1 - c.g) * k), ch(c.b + (1 - c.b) * k));
  }
  return Color.fromARGB(255, ch(c.r * (1 + k)), ch(c.g * (1 + k)), ch(c.b * (1 + k)));
}
