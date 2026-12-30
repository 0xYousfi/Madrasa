part of '../ark_game_screen.dart';

// Les animaux en bois de l'arche, dessinés dans le code (aucune image à télécharger) :
// des formes rondes et simples, une couleur franche par espèce, tous tournés vers la droite.
// Le jeu ne dit pas « voici les animaux de l'arche » : ce sont les jouets de l'enfant.

/// Les espèces, des plus faciles à reconnaître aux plus lourdes (niveaux 4 et 5 : l'équilibre).
enum Species {
  mouton('mouton', 'moutons', 2),
  canard('canard', 'canards', 1),
  lapin('lapin', 'lapins', 1),
  chameau('chameau', 'chameaux', 3),
  elephant('éléphant', 'éléphants', 4),
  girafe('girafe', 'girafes', 3);

  const Species(this.nom, this.pluriel, this.poids);

  final String nom;
  final String pluriel;

  /// Poids d'un animal (pour l'équilibre de l'arche) : le couple pèse le double.
  final int poids;
}

/// Dessine l'animal [sp] centré en [c], dans un carré de côté [size].
void paintAnimal(Canvas canvas, Offset c, double size, Species sp) {
  final u = size / 100; // le dessin est pensé pour un carré de 100
  canvas.save();
  canvas.translate(c.dx - 50 * u, c.dy - 50 * u);
  canvas.scale(u);
  final ombre = Paint()..color = const Color(0x33000000);
  canvas.drawOval(const Rect.fromLTWH(18, 86, 64, 9), ombre);
  switch (sp) {
    case Species.mouton:
      _mouton(canvas);
    case Species.canard:
      _canard(canvas);
    case Species.lapin:
      _lapin(canvas);
    case Species.chameau:
      _chameau(canvas);
    case Species.elephant:
      _elephant(canvas);
    case Species.girafe:
      _girafe(canvas);
  }
  canvas.restore();
}

Paint _p(int c) => Paint()..color = Color(c);
Paint _trait(int c, double w) => Paint()
  ..color = Color(c)
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

void _oeil(Canvas canvas, Offset o, [double r = 2.8]) {
  canvas.drawCircle(o, r, _p(0xFF2B1D14));
  canvas.drawCircle(o + Offset(-r * 0.35, -r * 0.35), r * 0.35, _p(0xFFFFFFFF));
}

void _pattes(Canvas canvas, List<double> xs, double haut, double bas, int couleur, [double w = 7]) {
  for (final x in xs) {
    canvas.drawLine(Offset(x, haut), Offset(x, bas), _trait(couleur, w));
  }
}

void _mouton(Canvas canvas) {
  _pattes(canvas, [36, 46, 62, 72], 68, 88, 0xFF3D3A3A);
  final laine = _p(0xFFF7F3EA);
  for (final o in const [Offset(36, 56), Offset(50, 50), Offset(64, 54), Offset(44, 64), Offset(60, 66), Offset(72, 62), Offset(30, 64)]) {
    canvas.drawCircle(o, 13, laine);
  }
  canvas.drawOval(const Rect.fromLTWH(70, 40, 20, 26), _p(0xFF4A4444));
  canvas.drawOval(const Rect.fromLTWH(66, 42, 9, 6), _p(0xFF4A4444));
  _oeil(canvas, const Offset(83, 50), 2.4);
}

void _canard(Canvas canvas) {
  _pattes(canvas, [44, 56], 76, 88, 0xFFE8892B, 5);
  canvas.drawOval(const Rect.fromLTWH(22, 50, 58, 32), _p(0xFFF6C531));
  canvas.drawOval(const Rect.fromLTWH(30, 56, 30, 16), _p(0xFFE9B21F));
  canvas.drawCircle(const Offset(70, 40), 15, _p(0xFFF6C531));
  final bec = Path()
    ..moveTo(82, 38)
    ..quadraticBezierTo(97, 40, 84, 47)
    ..close();
  canvas.drawPath(bec, _p(0xFFE8892B));
  _oeil(canvas, const Offset(74, 36));
}

void _lapin(Canvas canvas) {
  final gris = _p(0xFFC9B8A6);
  canvas.drawOval(const Rect.fromLTWH(58, 6, 10, 34), gris);
  canvas.drawOval(const Rect.fromLTWH(70, 8, 10, 32), gris);
  canvas.drawOval(const Rect.fromLTWH(61, 12, 4, 22), _p(0xFFF1C6C6));
  canvas.drawOval(const Rect.fromLTWH(24, 50, 54, 38), gris);
  canvas.drawCircle(const Offset(24, 64), 8, _p(0xFFFFFFFF));
  canvas.drawCircle(const Offset(70, 46), 15, gris);
  canvas.drawCircle(const Offset(84, 48), 2.6, _p(0xFFE59AA0));
  _oeil(canvas, const Offset(74, 42));
}

void _chameau(Canvas canvas) {
  const sable = 0xFFD9A45B;
  _pattes(canvas, [32, 40, 60, 68], 62, 88, 0xFFB98443, 6);
  canvas.drawOval(const Rect.fromLTWH(22, 44, 56, 24), _p(sable));
  canvas.drawOval(const Rect.fromLTWH(34, 30, 28, 26), _p(sable));
  canvas.drawLine(const Offset(74, 54), const Offset(82, 26), _trait(sable, 11));
  canvas.drawOval(const Rect.fromLTWH(76, 16, 20, 13), _p(sable));
  _oeil(canvas, const Offset(85, 20), 2.3);
}

void _elephant(Canvas canvas) {
  const gris = 0xFF9AA3AD;
  _pattes(canvas, [30, 42, 58, 70], 62, 88, gris, 11);
  canvas.drawOval(const Rect.fromLTWH(16, 34, 66, 40), _p(gris));
  canvas.drawCircle(const Offset(76, 42), 17, _p(gris));
  final trompe = Path()
    ..moveTo(88, 46)
    ..quadraticBezierTo(98, 62, 90, 76);
  canvas.drawPath(trompe, _trait(gris, 8));
  canvas.drawOval(const Rect.fromLTWH(56, 28, 20, 28), _p(0xFF8A939D));
  _oeil(canvas, const Offset(82, 36));
}

void _girafe(Canvas canvas) {
  const jaune = 0xFFF0B648;
  const tache = 0xFFB4702E;
  _pattes(canvas, [32, 40, 58, 66], 66, 88, jaune, 6);
  canvas.drawOval(const Rect.fromLTWH(24, 52, 50, 22), _p(jaune));
  canvas.drawLine(const Offset(66, 58), const Offset(76, 18), _trait(jaune, 10));
  canvas.drawOval(const Rect.fromLTWH(70, 8, 22, 13), _p(jaune));
  canvas.drawLine(const Offset(75, 9), const Offset(74, 2), _trait(tache, 2.5));
  canvas.drawLine(const Offset(80, 9), const Offset(80, 2), _trait(tache, 2.5));
  for (final o in const [Offset(36, 60), Offset(50, 64), Offset(60, 58), Offset(44, 68), Offset(70, 40), Offset(73, 28)]) {
    canvas.drawCircle(o, 3.6, _p(tache));
  }
  _oeil(canvas, const Offset(84, 13), 2.2);
}
