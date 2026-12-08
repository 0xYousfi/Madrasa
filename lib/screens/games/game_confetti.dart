part of 'game_common.dart';

/// Des confettis qui tombent quand l'enfant gagne.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t) : super(repaint: t);

  final Animation<double> t;
  static const _colors = [Color(0xFFF4C542), Color(0xFF3FA36B), Color(0xFF5B9BD5), Color(0xFFE8705F), Color(0xFF8E6CC9)];

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v <= 0 || v >= 1) return;
    final rnd = math.Random(7);
    for (var i = 0; i < 46; i++) {
      final x0 = rnd.nextDouble() * size.width;
      final delay = rnd.nextDouble() * 0.3;
      final k = ((v - delay) / 0.7).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final y = -20 + k * (size.height * 0.9) * (0.6 + rnd.nextDouble() * 0.5);
      final x = x0 + math.sin(k * 8 + i) * 18;
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: 1 - k * 0.6);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(k * 9 + i);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -3, 10, 6), const Radius.circular(2)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => false;
}
