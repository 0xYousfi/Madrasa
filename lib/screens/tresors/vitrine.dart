part of '../tresors_screen.dart';

// Le haut de la salle aux trésors : le trésor sous la lumière, et les onglets des familles.

/// Le trésor sous la lumière : sur un socle de pierre, dans un faisceau doré.
class _Vedette extends StatelessWidget {
  const _Vedette({required this.tresor, required this.prefere});

  final Tresor? tresor;
  final bool prefere;

  @override
  Widget build(BuildContext context) {
    final t = tresor;
    final reduit = MediaQuery.of(context).disableAnimations;
    Widget objet = Icon(t == null ? Icons.lock_rounded : iconeTresor(t.icone),
        size: 78, color: t == null ? const Color(0xFF9FB3AC) : const Color(0xFFFFD25A));
    if (t != null && !reduit) objet = _Flotte(child: objet);
    return Container(
      height: 196,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const RadialGradient(center: Alignment(-0.4, 0.2), radius: 1.1, colors: [Color(0xFF2F6F62), vertProfond]),
        boxShadow: const [BoxShadow(color: Color(0xFF163B34), offset: Offset(0, 6))],
      ),
      child: Stack(
        children: [
          // Le faisceau de lumière.
          Positioned(
            left: 10,
            top: 0,
            bottom: 0,
            width: 150,
            child: CustomPaint(painter: _FaisceauPainter()),
          ),
          Row(
            children: [
              SizedBox(
                width: 160,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    objet,
                    const SizedBox(height: 4),
                    Container(
                      width: 120,
                      height: 18,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(Radius.elliptical(60, 9)),
                        gradient: const LinearGradient(
                            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [pierreClaire, Color(0xFFCDBB97)]),
                        boxShadow: const [BoxShadow(color: Color(0xFFA8946C), offset: Offset(0, 4))],
                      ),
                    ),
                    Container(
                      width: 96,
                      height: 26,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
                        gradient: LinearGradient(colors: [Color(0xFFDCCFB5), pierreClaire, Color(0xFFDCCFB5)]),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(9)),
                        child: Text(t == null ? 'Ton premier trésor' : (prefere ? '★ Mon préféré' : 'Mon dernier trésor'),
                            style: bodyStyle(12, weight: FontWeight.w800, color: const Color(0xFFFFE7A0))),
                      ),
                      if (t != null) ...[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(t.ar,
                              textDirection: TextDirection.rtl,
                              style: arabeTresor(36, color: const Color(0xFFFFE7A0)).copyWith(height: 1.7)),
                        ),
                        Text(t.fr, maxLines: 2, style: bodyStyle(16, weight: FontWeight.w800, color: Colors.white, height: 1.2)),
                        const SizedBox(height: 8),
                        VoiceButton(chemins: [t.voixAnnonce], color: const Color(0xFFFFD25A), label: 'Écouter son nom'),
                      ] else
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('Il t\'attend sur ton chemin.',
                              style: bodyStyle(16, weight: FontWeight.w800, color: Colors.white)),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FaisceauPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.32, 0)
      ..lineTo(w * 0.68, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0x99FFE7A0), Color(0x00FFE7A0)],
          ).createShader(Offset.zero & size));
  }

  @override
  bool shouldRepaint(covariant _FaisceauPainter old) => false;
}

/// Le trésor préféré flotte doucement : la seule chose qui bouge.
class _Flotte extends StatefulWidget {
  const _Flotte({required this.child});

  final Widget child;

  @override
  State<_Flotte> createState() => _FlotteState();
}

class _FlotteState extends State<_Flotte> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, -6 * Curves.easeInOut.transform(_c.value)), child: child),
        child: widget.child,
      );
}

class _Onglet extends StatelessWidget {
  const _Onglet({required this.titre, required this.compte, required this.actif, required this.onTap});

  final String titre;
  final String compte;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: actif,
      label: '$titre, $compte',
      child: GestureDetector(
        onTap: onTap,
        child: ExcludeSemantics(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: actif ? vertProfond : Colors.white,
              borderRadius: BorderRadius.circular(21),
              boxShadow: [BoxShadow(color: actif ? const Color(0xFF163B34) : const Color(0xFFE7D2B0), offset: const Offset(0, 3))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(titre, style: bodyStyle(14, weight: FontWeight.w800, color: actif ? Colors.white : AppColors.sunInk)),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(color: actif ? const Color(0xFFFFD25A) : Colors.transparent, borderRadius: BorderRadius.circular(9)),
                  child: Text(compte, style: bodyStyle(12, weight: FontWeight.w800, color: actif ? const Color(0xFF5A3A00) : couleurTresor)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
