part of '../journey_map.dart';

// Les dessins : le chemin, le halo de l'étape en cours, les feuilles.

/// Une courbe douce entre deux arrêts.
Path _segment(Offset a, Offset b) {
  final mid = (a.dy - b.dy) / 2;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..cubicTo(a.dx, a.dy - mid, b.dx, b.dy + mid, b.dx, b.dy);
}

/// Le chemin : une courbe entre chaque arrêt, colorée jusqu'à l'étape en cours.
/// Pendant la marche de l'avatar, le morceau parcouru se colore peu à peu.
class _PathPainter extends CustomPainter {
  _PathPainter({
    required this.centers,
    required this.states,
    required this.trail,
    required this.walked,
    required this.walkIndex,
    required this.walk,
  }) : super(repaint: walkIndex >= 0 ? walk : null);

  final List<Offset> centers;
  final List<StopState> states;
  final Color trail;
  final Color walked;

  /// Le morceau en train d'être parcouru (-1 : aucun).
  final int walkIndex;
  final Animation<double> walk;

  @override
  void paint(Canvas canvas, Size size) {
    // Un buisson à côté de chaque étape ; il fleurit quand l'étape est finie.
    final bush = Paint()..color = const Color(0xFF97C459).withValues(alpha: 0.5);
    final petal = Paint()..color = Colors.white;
    final heart = Paint()..color = AppColors.sun;
    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      final side = c.dx < size.width / 2 ? size.width - 30 : 30.0;
      final b = Offset(side, c.dy + 18);
      canvas.drawCircle(b, 12, bush);
      if (i.isOdd) canvas.drawCircle(b + const Offset(10, 6), 8, bush);
      if (states[i] != StopState.done) continue;
      final bloom = i == walkIndex
          ? Curves.easeOutBack.transform(const Interval(0.0, 0.5).transform(walk.value))
          : 1.0;
      if (bloom <= 0) continue;
      for (final f in const [Offset(-6, -6), Offset(7, -3), Offset(0, 6)]) {
        final o = b + f;
        for (var k = 0; k < 5; k++) {
          final a = k * 2 * math.pi / 5;
          canvas.drawCircle(o + Offset(math.cos(a), math.sin(a)) * 3.2 * bloom, 2.4 * bloom, petal);
        }
        canvas.drawCircle(o, 1.9 * bloom, heart);
      }
    }
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < centers.length - 1; i++) {
      final path = _segment(centers[i], centers[i + 1]);
      if (i == walkIndex) {
        canvas.drawPath(path, stroke(trail));
        final t = const Interval(0.0, 0.7, curve: Curves.easeInOut).transform(walk.value);
        if (t > 0) {
          final metric = path.computeMetrics().first;
          canvas.drawPath(metric.extractPath(0, metric.length * t), stroke(walked));
        }
      } else {
        canvas.drawPath(path, stroke(states[i] == StopState.done ? walked : trail));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) =>
      old.walked != walked ||
      old.trail != trail ||
      old.walkIndex != walkIndex ||
      !listEquals(old.centers, centers) ||
      !listEquals(old.states, states);
}

/// Le halo qui respire autour de l'étape en cours (une respiration toutes les 2 s).
class _HaloPainter extends CustomPainter {
  _HaloPainter(this.ambient, {required this.reduced}) : super(repaint: reduced ? null : ambient);

  final Animation<double> ambient;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2 - 28;
    final s = ambient.value * _ambientSeconds;
    final p = reduced ? 0.5 : (math.sin(s * math.pi) + 1) / 2;
    canvas.drawCircle(
      center,
      base + 6 + 16 * p,
      Paint()..color = AppColors.sun.withValues(alpha: 0.28 * (1 - p) + 0.06),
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
