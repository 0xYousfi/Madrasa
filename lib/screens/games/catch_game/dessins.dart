part of '../catch_game_screen.dart';

// L'écran d'accueil du jeu, le tableau de score et le dessin du palmier.

/// La consigne, en images : une datte (oui), un caillou (non).
class _Intro extends StatelessWidget {
  const _Intro({required this.onStart, required this.color, required this.goal});

  final VoidCallback onStart;
  final Color color;

  /// L'objectif réel du niveau (catchGoal) : ce qui s'affiche ici est ce que compte le jeu.
  final ({int dates, int goal}) goal;

  @override
  Widget build(BuildContext context) {
    Widget sample(bool stone) => Column(
          children: [
            SizedBox(width: 90, height: 90, child: CustomPaint(painter: _SamplePainter(stone))),
            Icon(stone ? Icons.close_rounded : Icons.check_rounded,
                color: stone ? const Color(0xFFC0504D) : AppColors.green, size: 40),
          ],
        );
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Touche les dattes,\npas les cailloux !', textAlign: TextAlign.center, style: titleStyle(26, color: color)),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [sample(false), sample(true)]),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
              child: Text(
                'Pour gagner : attrape au moins ${goal.goal} dattes sur ${goal.dates}.\nTu as $_lives vies : à $_lives cailloux touchés, c\'est perdu !',
                textAlign: TextAlign.center,
                style: bodyStyle(15, weight: FontWeight.w700, height: 1.4),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: PillButton(label: 'C\'est parti !', onPressed: onStart, background: color)),
          ],
        ),
      ),
    );
  }
}

class _SamplePainter extends CustomPainter {
  const _SamplePainter(this.stone, {this.scale = 1});

  final bool stone;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) => paintDate(canvas, size.center(Offset.zero), 26 * scale, stone: stone);

  @override
  bool shouldRepaint(covariant _SamplePainter old) => false;
}

/// En haut du jeu : les dattes dans le panier par rapport à l'objectif, les vies (un cœur
/// se brise à chaque caillou touché), et ce qu'il reste à tomber.
class _Hud extends StatelessWidget {
  const _Hud({required this.caught, required this.goal, required this.stonesHit, required this.left, required this.color});

  final int caught;
  final int goal;
  final int stonesHit;
  final int left;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final reached = caught >= goal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          SizedBox(width: 28, height: 28, child: CustomPaint(painter: _SamplePainter(false, scale: 0.45))),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reached ? '$caught dattes : objectif atteint !' : '$caught / $goal dattes',
                    style: bodyStyle(14, weight: FontWeight.w800, color: reached ? AppColors.green : color)),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: goal == 0 ? 0 : (caught / goal).clamp(0.0, 1.0),
                    minHeight: 8,
                    color: reached ? AppColors.green : color,
                    backgroundColor: color.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          for (var i = 0; i < _lives; i++)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(
                i < _lives - stonesHit ? Icons.favorite_rounded : Icons.heart_broken_rounded,
                size: 24,
                color: i < _lives - stonesHit ? const Color(0xFFE8705F) : const Color(0xFFB8BEC4),
              ),
            ),
          const SizedBox(width: 10),
          Text('reste $left', style: bodyStyle(12, weight: FontWeight.w700, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _FieldPainter extends CustomPainter {
  _FieldPainter({
    required this.items,
    required this.t,
    required this.fall,
    required this.brown,
    required this.caught,
    required this.oups,
  });

  final List<_Item> items;
  final double t;
  final double fall;
  final bool brown;
  final int caught;
  final bool oups;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.clipRect(Offset.zero & size);
    final groundY = h - _ground + _r;
    // Le ciel, puis le sable.
    canvas.drawRect(Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBFE3F5), Color(0xFFFFF4DC)],
          ).createShader(Offset.zero & size));
    canvas.drawRect(Rect.fromLTWH(0, groundY, w, h - groundY), Paint()..color = const Color(0xFFE9CF9E));
    canvas.drawRect(Rect.fromLTWH(0, groundY, w, 5), Paint()..color = const Color(0xFFD7B77F));
    // Le palmier : un tronc sur le côté, la couronne en haut, avec des grappes de dattes.
    final trunk = Paint()..color = const Color(0xFF9A7350);
    final path = Path()
      ..moveTo(w * 0.06, groundY)
      ..quadraticBezierTo(w * 0.02, h * 0.45, w * 0.16, 34)
      ..lineTo(w * 0.22, 40)
      ..quadraticBezierTo(w * 0.1, h * 0.45, w * 0.13, groundY)
      ..close();
    canvas.drawPath(path, trunk);
    final leaf = Paint()..color = const Color(0xFF3FA36B);
    final leafDark = Paint()..color = const Color(0xFF2F8A57);
    for (var k = 0; k < 9; k++) {
      final a = -0.15 + k * 0.42;
      canvas.save();
      canvas.translate(w * 0.19, 34);
      canvas.rotate(a);
      canvas.drawOval(Rect.fromLTWH(0, -11, w * 0.5, 22), k.isEven ? leaf : leafDark);
      canvas.restore();
    }
    for (var k = 0; k < 4; k++) {
      paintDate(canvas, Offset(w * 0.19 + 18 + k * 34.0, 58 + (k % 2) * 8), 9);
    }
    // Le panier, au sol.
    final basket = Rect.fromCenter(center: Offset(w * 0.62, h - 34), width: w * 0.4, height: 48);
    canvas.drawRRect(RRect.fromRectAndRadius(basket, const Radius.circular(16)), Paint()..color = const Color(0xFFC79A5E));
    for (var k = 1; k < 6; k++) {
      final x = basket.left + basket.width * k / 6;
      canvas.drawLine(Offset(x, basket.top + 6), Offset(x, basket.bottom - 6),
          Paint()
            ..color = const Color(0xFFA87C45)
            ..strokeWidth = 3);
    }
    final tp = TextPainter(
      text: TextSpan(text: '$caught', style: titleStyle(24, color: Colors.white)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, basket.center - Offset(tp.width / 2, tp.height / 2));
    // Les objets qui tombent.
    final stoneColor = brown ? const Color(0xFF8A6A50) : const Color(0xFF9AA0A6);
    final span = h - _top - _ground;
    for (final it in items) {
      if (t < it.spawn) continue;
      final y = _top + ((t - it.spawn) / fall).clamp(0.0, 1.0) * span;
      final x = it.x * w;
      switch (it.fate) {
        case _Fate.falling:
          paintDate(canvas, Offset(x, y), _r, stone: it.stone, stoneColor: stoneColor);
        case _Fate.caught:
          // La datte saute dans le panier, et un « +1 » s'envole.
          final k = ((t - it.hitAt) / 0.4).clamp(0.0, 1.0);
          if (k < 1) {
            final p = Offset.lerp(it.hitPos, basket.center, Curves.easeIn.transform(k))!;
            paintDate(canvas, p - Offset(0, 50 * math.sin(math.pi * k)), _r * (1 - 0.5 * k));
          }
          final f = ((t - it.hitAt) / 0.8).clamp(0.0, 1.0);
          if (f < 1) {
            final plus = TextPainter(
              text: TextSpan(
                  text: '+1',
                  style: titleStyle(22, color: AppColors.green.withValues(alpha: 1 - f))),
              textDirection: TextDirection.ltr,
            )..layout();
            plus.paint(canvas, it.hitPos - Offset(plus.width / 2, 40 + 40 * f));
          }
        case _Fate.bounced:
          // Le caillou rebondit et tombe à côté.
          final k = (t - it.hitAt) / 0.8;
          if (k < 1) {
            final p = Offset(it.hitPos.dx + 90 * k, it.hitPos.dy - 60 * math.sin(math.pi * k) + 120 * k * k);
            paintDate(canvas, p, _r, stone: true, stoneColor: stoneColor);
          }
        case _Fate.gone:
          // L'objet touche le sable : une datte ratée s'y pose un instant et s'efface.
          final k = ((t - it.hitAt) / 0.7).clamp(0.0, 1.0);
          if (k < 1) {
            final p = Offset(x, _top + span);
            canvas.saveLayer(Rect.fromCircle(center: p, radius: _r * 2),
                Paint()..color = Colors.white.withValues(alpha: 1 - k));
            paintDate(canvas, p, _r * (1 - 0.3 * k), stone: it.stone, stoneColor: stoneColor);
            canvas.restore();
          }
      }
    }
    if (oups) {
      final o = TextPainter(
        text: TextSpan(text: 'Oups, un caillou !', style: titleStyle(24, color: const Color(0xFFC0504D))),
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Rect.fromCenter(center: Offset(w / 2, h * 0.42), width: o.width + 28, height: o.height + 14);
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(14)), Paint()..color = Colors.white.withValues(alpha: 0.9));
      o.paint(canvas, box.center - Offset(o.width / 2, o.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter old) => true;
}
