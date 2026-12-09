part of '../journey_map.dart';

// Le passage d'un chapitre à l'autre : un arc de jardin andalou (pierre claire, frise,
// glycine, deux lanternes) posé sur le chemin, et un panneau en bois qui pointe vers lui.
// Le chapitre à venir : l'arc est dans la brume, le panneau porte un petit cadenas.

extension _Portails on _JourneyMapState {
  List<Widget> _portail(MapSection section, Offset c, double width) {
    final brume = section.teaser || section.locked;
    const w = 128.0, h = 112.0;
    return [
      // L'arc : le chemin passe dessous (on voit la terre par l'ouverture).
      Positioned(
        left: c.dx - w / 2,
        top: c.dy - h + 30,
        width: w,
        height: h,
        child: IgnorePointer(
          child: CustomPaint(painter: _ArcPainter(brume: brume, nuit: skyPhase() == SkyPhase.nuit)),
        ),
      ),
      // Le panneau, planté à côté du chemin.
      Positioned(
        left: 8,
        top: c.dy - 74,
        width: c.dx - w / 2 + 4,
        child: Align(alignment: Alignment.topLeft, child: _Panneau(section: section)),
      ),
      if (section.note != null)
        Positioned(
          left: 24,
          right: 24,
          top: c.dy + 34,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(section.note!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.sunInk)),
            ),
          ),
        ),
    ];
  }
}

/// Le panneau en bois : le numéro du chapitre dans un médaillon, et son nom.
/// Le toucher ouvre le chapitre (son histoire, sa voix, où en est l'enfant).
class _Panneau extends StatelessWidget {
  const _Panneau({required this.section});

  final MapSection section;

  @override
  Widget build(BuildContext context) {
    final ferme = section.teaser || section.locked;
    final nom = section.shortTitle ?? section.title ?? '';
    return Semantics(
      button: section.onOpen != null,
      header: true,
      label: section.title,
      child: GestureDetector(
        onTap: section.onOpen,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: ferme ? 0.75 : 1,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Le poteau.
                Positioned(
                  left: 26,
                  top: 30,
                  child: Container(
                    width: 8,
                    height: 62,
                    decoration: BoxDecoration(color: const Color(0xFF7A4E26), borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 64),
                  child: CustomPaint(
                    painter: _PlanchePainter(),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 7, 24, 7),
                      // Un nom long rapetisse au lieu d'être coupé (« Le grand arbre »).
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(nom,
                            maxLines: 1,
                            style: titleStyle(16, color: const Color(0xFFFFF6E6)).copyWith(
                              shadows: const [Shadow(color: Color(0xFF6F4520), offset: Offset(0, 1))],
                            )),
                      ),
                    ),
                  ),
                ),
                // Le médaillon du numéro, comme un sceau.
                Positioned(
                  left: -2,
                  top: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE29A),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFB07A10), width: 2),
                    ),
                    child: ferme
                        ? const Icon(Icons.lock_rounded, size: 12, color: AppColors.sunInk)
                        : Text('${section.number ?? ''}', style: titleStyle(13, color: AppColors.sunInk)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La planche en flèche (vers l'arc, à droite).
class _PlanchePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final r = Path()
      ..moveTo(4, 0)
      ..lineTo(w - 16, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w - 16, h)
      ..lineTo(4, h)
      ..quadraticBezierTo(0, h, 0, h - 4)
      ..lineTo(0, 4)
      ..quadraticBezierTo(0, 0, 4, 0)
      ..close();
    canvas.drawPath(r.shift(const Offset(0, 3)), Paint()..color = const Color(0x33000000));
    canvas.drawPath(
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFC98E52), Color(0xFFA06A34)],
          ).createShader(Offset.zero & size));
    canvas.drawPath(
        r,
        Paint()
          ..color = const Color(0xFF6F4520)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    final veine = Paint()
      ..color = const Color(0x55E0A86A)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(6, h * 0.3), Offset(w - 22, h * 0.3), veine);
    canvas.drawLine(Offset(6, h * 0.75), Offset(w - 26, h * 0.75), veine);
  }

  @override
  bool shouldRepaint(covariant _PlanchePainter old) => false;
}

/// L'arc en fer à cheval (dessiné sur 128 × 112).
class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.brume, required this.nuit});

  final bool brume;
  final bool nuit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 128, size.height / 112);
    final ouverture = Path()
      ..moveTo(38, 112)
      ..lineTo(38, 60)
      ..quadraticBezierTo(38, 28, 64, 24)
      ..quadraticBezierTo(90, 28, 90, 60)
      ..lineTo(90, 112)
      ..close();
    // Par l'ouverture : la lumière du jardin suivant, ou la brume s'il est encore fermé.
    canvas.drawPath(
        ouverture,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, 0.4),
            radius: 0.9,
            colors: brume
                ? const [Color(0xDDFFFFFF), Color(0xAAE4ECEA)]
                : const [Color(0x99FFF7D6), Color(0x55BFE3A8)],
          ).createShader(const Rect.fromLTWH(38, 24, 52, 88)));
    if (brume) {
      final nuage = Paint()..color = Colors.white.withValues(alpha: 0.9);
      canvas.drawCircle(const Offset(52, 78), 10, nuage);
      canvas.drawCircle(const Offset(66, 72), 13, nuage);
      canvas.drawCircle(const Offset(78, 80), 9, nuage);
    }
    final arc = Path()
      ..moveTo(26, 112)
      ..lineTo(26, 60)
      ..quadraticBezierTo(26, 14, 64, 10)
      ..quadraticBezierTo(102, 14, 102, 60)
      ..lineTo(102, 112)
      ..lineTo(90, 112)
      ..lineTo(90, 60)
      ..quadraticBezierTo(90, 28, 64, 24)
      ..quadraticBezierTo(38, 28, 38, 60)
      ..lineTo(38, 112)
      ..close();
    canvas.drawPath(
        arc,
        Paint()
          ..shader = const LinearGradient(colors: [Color(0xFFE9DFCB), Color(0xFFF7F0E2), Color(0xFFDCCFB5)])
              .createShader(const Rect.fromLTWH(26, 10, 76, 102)));
    canvas.drawPath(
        arc,
        Paint()
          ..color = const Color(0xFFBFAE8C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    // La frise géométrique.
    final frise = Path()
      ..moveTo(31, 60)
      ..quadraticBezierTo(31, 20, 64, 16)
      ..quadraticBezierTo(97, 20, 97, 60);
    final teal = Paint()
      ..color = const Color(0xFF3E8E7E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final m in frise.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 8) {
        canvas.drawPath(m.extractPath(d, d + 4), teal);
      }
    }
    // La clé de voûte : une pousse.
    canvas.drawCircle(const Offset(64, 12), 10, Paint()..color = const Color(0xFFF7F0E2));
    canvas.drawCircle(
        const Offset(64, 12),
        10,
        Paint()
          ..color = const Color(0xFFBFAE8C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    final pousse = Paint()..color = const Color(0xFF3E9B4F);
    canvas.drawLine(const Offset(64, 18), const Offset(64, 9),
        Paint()
          ..color = const Color(0xFF2E8B57)
          ..strokeWidth = 1.6);
    canvas.drawOval(Rect.fromCenter(center: const Offset(60.5, 9.5), width: 7, height: 4), pousse);
    canvas.drawOval(Rect.fromCenter(center: const Offset(67.5, 8.5), width: 7, height: 4), pousse);
    if (brume) return;
    // La glycine.
    final tige = Paint()
      ..color = const Color(0xFF4C8F3E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        Path()
          ..moveTo(26, 70)
          ..quadraticBezierTo(18, 50, 30, 30)
          ..quadraticBezierTo(40, 14, 58, 8),
        tige);
    canvas.drawPath(
        Path()
          ..moveTo(102, 74)
          ..quadraticBezierTo(110, 56, 100, 38),
        tige);
    final mauve = Paint()..color = const Color(0xFFB99BE0);
    for (final o in const [Offset(24, 56), Offset(28, 42), Offset(36, 28), Offset(46, 18), Offset(106, 56), Offset(102, 44)]) {
      canvas.drawCircle(o, 4, mauve);
    }
    final rose = Paint()..color = const Color(0xFFF28FA8);
    canvas.drawCircle(const Offset(20, 66), 3.5, rose);
    canvas.drawCircle(const Offset(104, 66), 3.5, rose);
    // Deux petites lanternes, qui brillent le soir.
    final fil = Paint()
      ..color = const Color(0xFF8A5A2C)
      ..strokeWidth = 1.5;
    for (final x in const [20.0, 108.0]) {
      if (nuit) canvas.drawCircle(Offset(x, 86), 13, Paint()..color = const Color(0x55FFD25A));
      canvas.drawLine(Offset(x, 74), Offset(x, 80), fil);
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x - 4, 80, 8, 11), const Radius.circular(2));
      canvas.drawRRect(r, Paint()..color = const Color(0xFFFFD25A));
      canvas.drawRRect(
          r,
          Paint()
            ..color = const Color(0xFFB07A10)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) => old.brume != brume || old.nuit != nuit;
}
