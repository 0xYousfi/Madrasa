part of '../journey_map.dart';

// Les dessins : le chemin de terre, l'anneau de l'étape en cours, les feuilles.

/// Un seul trait doux qui passe par tous les points (arrêts et arcs).
Path _route(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (var i = 0; i < points.length - 1; i++) {
    final a = points[i], b = points[i + 1];
    final mid = (a.dy - b.dy) / 2;
    path.cubicTo(a.dx, a.dy - mid, b.dx, b.dy + mid, b.dx, b.dy);
  }
  return path;
}

/// Le chemin de terre du jardin : un bord, la terre, et des petits pas au milieu.
/// Les pas sont couleur sable là où l'enfant est passé, blancs là où il va.
/// Pendant la marche de l'avatar, le morceau parcouru change de couleur peu à peu.
class _PathPainter extends CustomPainter {
  _PathPainter({
    required this.nodes,
    required this.reached,
    required this.night,
    required this.walkFrom,
    required this.walkTo,
    required this.walk,
  }) : super(repaint: walkFrom >= 0 ? walk : null);

  /// Les points du chemin, de bas en haut (arrêts et arcs).
  final List<Offset> nodes;

  /// Pour chaque point : le morceau qui y mène a-t-il été parcouru ?
  final List<bool> reached;
  final bool night;

  /// Le morceau en train d'être parcouru (-1 : aucun).
  final int walkFrom;
  final int walkTo;
  final Animation<double> walk;

  static void _pas(Canvas canvas, Path path, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      for (var d = 6.0; d < m.length; d += 15) {
        canvas.drawPath(m.extractPath(d, d + 2), paint);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (nodes.length < 2) return;
    final all = _route(nodes);
    Paint trait(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(all, trait(night ? const Color(0xFF5E5240) : const Color(0xFFB89663), 38));
    canvas.drawPath(all, trait(night ? const Color(0xFF7D6C52) : const Color(0xFFDCC394), 30));

    final sable = night ? const Color(0xFF9C8A6A) : const Color(0xFFC8AE7C);
    final blanc = Colors.white.withValues(alpha: night ? 0.55 : 0.95);
    for (var i = 1; i < nodes.length; i++) {
      final seg = _route([nodes[i - 1], nodes[i]]);
      final enMarche = walkFrom >= 0 && i > walkFrom && i <= walkTo;
      _pas(canvas, seg, reached[i] && !enMarche ? sable : blanc);
    }
    if (walkFrom >= 0) {
      final t = const Interval(0.0, 0.7, curve: Curves.easeInOut).transform(walk.value);
      if (t > 0) {
        final m = _route(nodes.sublist(walkFrom, walkTo + 1)).computeMetrics().first;
        final done = m.extractPath(0, m.length * t);
        canvas.drawPath(done, trait(night ? const Color(0xFF7D6C52) : const Color(0xFFDCC394), 12));
        _pas(canvas, done, sable);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) =>
      old.night != night ||
      old.walkFrom != walkFrom ||
      old.walkTo != walkTo ||
      !listEquals(old.nodes, nodes) ||
      !listEquals(old.reached, reached);
}

/// L'anneau doré qui s'élargit autour de l'étape en cours (toutes les 2 s) :
/// la seule chose qui bouge vraiment sur le chemin.
class _HaloPainter extends CustomPainter {
  _HaloPainter(this.ambient, {required this.reduced}) : super(repaint: reduced ? null : ambient);

  final Animation<double> ambient;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2 - 30;
    final s = ambient.value * _ambientSeconds;
    final p = reduced ? 0.2 : (s / 1.8) % 1.0;
    canvas.drawCircle(
      center,
      base + 4 + 22 * p,
      Paint()
        ..color = const Color(0xFFFFC94D).withValues(alpha: 0.85 * (1 - p))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(covariant _HaloPainter old) => old.reduced != reduced;
}

/// Des feuilles (et quelques pétales) qui tombent en se balançant.
class _LeavesPainter extends CustomPainter {
  _LeavesPainter(this.party) : super(repaint: party);

  final Animation<double> party;

  static const _colors = [
    Color(0xFF3B8B4E),
    Color(0xFF6DAE4F),
    Color(0xFF97C459),
    Color(0xFF1F6F4A),
    AppColors.sun,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final v = party.value;
    if (v <= 0 || v >= 1) return;
    final fade = v > 0.85 ? (1 - v) / 0.15 : 1.0;
    for (var i = 0; i < 26; i++) {
      final x0 = ((i * 37 + 11) % 100) / 100 * size.width;
      final delay = (i % 6) * 0.06;
      final t = ((v - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final y = -20 + t * (size.height + 40);
      final x = x0 + math.sin(t * 6 + i) * 18;
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(t * 5 + i) * 0.9);
      canvas.drawPath(
        Path()
          ..moveTo(0, -8)
          ..quadraticBezierTo(7, 0, 0, 8)
          ..quadraticBezierTo(-7, 0, 0, -8),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LeavesPainter old) => false;
}
