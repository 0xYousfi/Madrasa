part of '../maze_game_screen.dart';

// Le dessin du labyrinthe.

/// Le plateau en relief, vu un peu de haut ; il penche dans le sens où la datte glisse.
class _BoardPainter extends CustomPainter {
  _BoardPainter(this.board, this.date, this.tilt, this.t, this.won);

  final Board board;
  final Offset date;
  final Dir? tilt;
  final double t;
  final bool won;

  @override
  void paint(Canvas canvas, Size size) {
    final n = board.n;
    final cam = Camera3(center: Offset(size.width / 2, size.height * 0.52), scale: math.min(size.width, size.height) / (n + 1.4), distance: 14);
    // Le plateau penche un peu pendant la glissade (le relief se voit).
    final lean = math.sin(math.pi * t) * 0.08;
    final (tx, ty) = tilt?.d ?? (0, 0);
    V3 view(V3 p) => p.rotY(-tx * lean).rotX(-0.95 + ty * lean);
    V3 cell(double x, double y, double h) => V3(x - (n - 1) / 2, h, (n - 1) / 2 - y);
    Offset pr(V3 p) => cam.project(view(p));
    // Le sol.
    final half = n / 2 + 0.15;
    final floor = [V3(-half, 0, -half), V3(half, 0, -half), V3(half, 0, half), V3(-half, 0, half)];
    canvas.drawPath(Path()..addPolygon([for (final p in floor) pr(p)], true), Paint()..color = const Color(0xFFEAD9B8));
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        if ((i + j).isOdd) {
          final q = [cell(i - 0.5, j - 0.5, 0), cell(i + 0.5, j - 0.5, 0), cell(i + 0.5, j + 0.5, 0), cell(i - 0.5, j + 0.5, 0)];
          canvas.drawPath(Path()..addPolygon([for (final p in q) pr(p)], true), Paint()..color = const Color(0xFFE0CDA6));
        }
      }
    }
    // Le panier.
    final g = pr(cell(board.goal.$1.toDouble(), board.goal.$2.toDouble(), 0));
    final s = cam.scale * 0.42;
    canvas.drawOval(Rect.fromCenter(center: g, width: s * 2, height: s * 1.1), Paint()..color = const Color(0xFFC79A5E));
    canvas.drawOval(Rect.fromCenter(center: g + Offset(0, -s * 0.15), width: s * 1.6, height: s * 0.7), Paint()..color = const Color(0xFF8B6B47));
    // Les blocs, du fond vers l'avant, en relief.
    final blocks = board.blocks.toList()..sort((a, b) => a.$2.compareTo(b.$2));
    for (final (bx, by) in blocks) {
      final x = bx.toDouble(), y = by.toDouble();
      final top = [cell(x - 0.45, y - 0.45, 0.7), cell(x + 0.45, y - 0.45, 0.7), cell(x + 0.45, y + 0.45, 0.7), cell(x - 0.45, y + 0.45, 0.7)];
      final frontFace = [cell(x - 0.45, y + 0.45, 0.7), cell(x + 0.45, y + 0.45, 0.7), cell(x + 0.45, y + 0.45, 0), cell(x - 0.45, y + 0.45, 0)];
      canvas.drawPath(Path()..addPolygon([for (final p in frontFace) pr(p)], true), Paint()..color = const Color(0xFF6E8F4E));
      canvas.drawPath(Path()..addPolygon([for (final p in top) pr(p)], true), Paint()..color = const Color(0xFF8DBF73));
    }
    // La datte, avec son ombre.
    if (!won) {
      final d = pr(cell(date.dx, date.dy, 0));
      canvas.drawOval(Rect.fromCenter(center: d + Offset(0, s * 0.25), width: s * 1.2, height: s * 0.4),
          Paint()..color = Colors.black.withValues(alpha: 0.18));
      paintDate(canvas, d - Offset(0, s * 0.25), s * 0.55);
    } else {
      paintDate(canvas, g - Offset(0, s * 0.35), s * 0.5);
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) => true;
}
