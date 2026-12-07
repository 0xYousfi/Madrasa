part of '../cube_game_screen.dart';

// Les dessins du cube et de ses symboles.

/// Le dessin d'un symbole dans un carré : une forme de couleur, ou une lettre arabe.
class _SymbolPainter extends CustomPainter {
  const _SymbolPainter(this.letters, this.index);

  final bool letters;
  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    if (!letters) {
      ShapePainter(GameShape.values[index], _faceColors[index]).paint(canvas, size);
      return;
    }
    final tp = TextPainter(
      text: TextSpan(text: _letters[index], style: quranStyle(size.height * 0.62, color: _faceColors[index % 6])),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, size.height / 2 - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _SymbolPainter old) => old.letters != letters || old.index != index;
}

class _CubePainter extends CustomPainter {
  _CubePainter({
    required this.symbols,
    required this.letters,
    required this.applied,
    required this.turning,
    required this.t,
    required this.tour,
    required this.highlightFront,
  });

  final List<int> symbols;
  final bool letters;
  final List<Turn> applied;
  final Turn? turning;
  final double t;
  final double? tour;
  final bool highlightFront;

  V3 _place(V3 p) {
    var v = p;
    for (final a in applied) {
      v = _turn(v, a);
    }
    final tu = turning;
    if (tu != null) {
      final (vertical, q) = tu.rot;
      final angle = (q == 1 ? 1 : -1) * math.pi / 2 * t;
      v = vertical ? v.rotY(angle) : v.rotX(angle);
    }
    final tr = tour;
    if (tr != null) {   // le tour de présentation : un tour à l'horizontale, puis un à la verticale
      v = tr < 0.5 ? v.rotY(2 * math.pi * Curves.easeInOut.transform(tr * 2)) : v.rotX(2 * math.pi * Curves.easeInOut.transform(tr * 2 - 1));
    }
    return v;
  }

  V3 _view(V3 p) => p.rotY(0.55).rotX(-0.45);

  @override
  void paint(Canvas canvas, Size size) {
    final cam = Camera3(center: size.center(Offset.zero), scale: math.min(size.width, size.height) * 0.42, distance: 6);
    final faces = <(double, int)>[];
    for (var i = 0; i < 6; i++) {
      final n = _view(_place(_faces[i].$1));
      if (n.z < -0.02) faces.add((n.z, i));
    }
    for (final (_, i) in faces) {
      final (normal, tl, trc, bl) = _faces[i];
      final p0 = cam.project(_view(_place(tl)));
      final p1 = cam.project(_view(_place(trc)));
      final p3 = cam.project(_view(_place(bl)));
      final p2 = p1 + (p3 - p0);
      final quad = Path()..addPolygon([p0, p1, p2, p3], true);
      final front = _place(normal).near(const V3(0, 0, -1));
      final light = _view(_place(normal)).y * 0.12;
      canvas.drawPath(quad, Paint()..color = shade(const Color(0xFFFFF8EC), light - 0.02));
      canvas.drawPath(
          quad,
          Paint()
            ..color = highlightFront && front ? AppColors.green : const Color(0xFFB8A88A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = highlightFront && front ? 6 : 3
            ..strokeJoin = StrokeJoin.round);
      // Le symbole, posé sur la face (une transformation affine du carré 100 × 100).
      final a = (p1 - p0) / 100, c = (p3 - p0) / 100;
      canvas.save();
      canvas.transform(Float64List.fromList([
        a.dx, a.dy, 0, 0, //
        c.dx, c.dy, 0, 0, //
        0, 0, 1, 0, //
        p0.dx, p0.dy, 0, 1,
      ]));
      _SymbolPainter(letters, symbols[i]).paint(canvas, const Size(100, 100));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CubePainter old) => true;
}
