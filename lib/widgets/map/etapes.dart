part of '../journey_map.dart';

// Les étapes du jardin : chaque sorte a sa forme, et la couleur de son univers.
// Rond = une leçon ; tuile = un atelier d'arabe ; cartes = une pause-jeu ; coffre = le défi.

/// Le nom court de l'univers, écrit à côté de chaque étape faite.
String _nomCourt(PathStep step) {
  if (step.isChallenge) return 'Défi';
  if (step.isPause) return 'Jeu';
  if (step.isAtelier) return 'Atelier';
  return switch (step.universe) {
    'bon_caractere' => 'Bon caractère',
    'sira' => 'Sira',
    'coran' => 'Coran',
    'pratique' => 'Pratique',
    'croire' => 'Ma foi',
    'creation' => 'Création',
    'arabe' => 'Arabe',
    _ => 'Étape',
  };
}

/// Les lettres d'un atelier, prises dans son titre (« Atelier ب ت ث » : « ب ت ث »).
String _lettresAtelier(PathStep step) {
  final t = step.title.replaceFirst(RegExp(r'^Atelier\s*'), '').trim();
  return RegExp(r'[\u0600-\u06FF]').hasMatch(t) ? t : 'ا ب';
}

Color _sombre(Color c, double t) => Color.lerp(c, Colors.black, t)!;
Color _clair(Color c, double t) => Color.lerp(c, Colors.white, t)!;

const _violetJeu = Color(0xFF6E5BB8);

/// L'étoile dorée d'une étape faite.
class _Etoile extends StatelessWidget {
  const _Etoile({this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.star_rounded, size: size + 4, color: const Color(0xFFB07A10)),
          Icon(Icons.star_rounded, size: size, color: const Color(0xFFFFD25A)),
        ],
      );
}

class _StopButton extends StatelessWidget {
  const _StopButton({required this.stop, required this.size});

  final MapStop stop;
  final double size;

  @override
  Widget build(BuildContext context) {
    final step = stop.step;
    final state = stop.state;
    final loin = state == StopState.locked || state == StopState.soon;
    final current = state == StopState.current;
    final gagne = step.isPause && state == StopState.done && progressStore.pauseWon(step.pause!);
    final etoile = state == StopState.done && (!step.isPause || gagne);

    // La couleur de l'univers ; plus pâle quand l'étape est encore loin.
    var base = step.isPause ? _violetJeu : (step.isChallenge ? const Color(0xFFB07A10) : stop.color);
    if (loin) base = Color.lerp(base, const Color(0xFFD3DDD8), 0.6)!;

    final Widget forme;
    if (step.isChallenge) {
      forme = CustomPaint(size: Size.square(size), painter: _CoffrePainter(pale: loin));
    } else if (step.isPause) {
      forme = _Tuile(
        size: size,
        couleurs: loin
            ? const [Color(0xFFF1F3F2), Color(0xFFDCE3E0)]
            : const [Color(0xFFF4F1FB), Color(0xFFDCD5F0)],
        ombre: loin ? const Color(0xFFC3CEC9) : const Color(0xFFBDB3DE),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (a, c) in [(-0.14, base), (0.14, _clair(base, 0.2))])
              Transform.rotate(
                angle: a,
                child: Container(
                  width: size * 0.22,
                  height: size * 0.32,
                  margin: EdgeInsets.symmetric(horizontal: size * 0.015),
                  decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(size * 0.05)),
                ),
              ),
          ],
        ),
      );
    } else if (step.isAtelier) {
      forme = _Tuile(
        size: size,
        couleurs: [_clair(base, 0.12), _sombre(base, 0.08)],
        ombre: _sombre(base, 0.35),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.08),
          child: FittedBox(
            child: Text(_lettresAtelier(step),
                textDirection: TextDirection.rtl,
                style: GoogleFonts.getFont('Amiri',
                    fontSize: size * 0.34, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3)),
          ),
        ),
      );
    } else {
      final icon = step.universe != null
          ? universeById(step.universe!).icon
          : (step.game == 'ablutions' ? Icons.water_drop_rounded : Icons.play_arrow_rounded);
      forme = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_clair(base, 0.12), _sombre(base, 0.1)],
          ),
          border: Border.all(color: Colors.white, width: current ? 5 : 4),
          boxShadow: [BoxShadow(color: _sombre(base, loin ? 0.15 : 0.4), offset: Offset(0, current ? 7 : (loin ? 3 : 5)))],
        ),
        child: Icon(icon, color: Colors.white.withValues(alpha: loin ? 0.9 : 1), size: size * 0.44),
      );
    }

    final status = switch (state) {
      StopState.done => 'terminée',
      StopState.current => 'à commencer',
      StopState.open => 'ouverte',
      StopState.locked => 'pas encore ouverte',
      StopState.soon => 'bientôt disponible',
    };
    return Semantics(
      button: true,
      label: '${step.title}, $status',
      child: GestureDetector(
        onTap: stop.onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              forme,
              if (etoile) Positioned(top: -12, right: -12, child: _Etoile(size: size * 0.38)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une tuile arrondie (atelier, pause-jeu), avec son épaisseur.
class _Tuile extends StatelessWidget {
  const _Tuile({required this.size, required this.couleurs, required this.ombre, required this.child});

  final double size;
  final List<Color> couleurs;
  final Color ombre;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.3),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: couleurs),
          border: Border.all(color: Colors.white, width: size > 70 ? 5 : 4),
          boxShadow: [BoxShadow(color: ombre, offset: const Offset(0, 5))],
        ),
        child: child,
      );
}

/// Le coffre du défi.
class _CoffrePainter extends CustomPainter {
  _CoffrePainter({required this.pale});

  final bool pale;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 58;
    canvas.scale(k);
    Color c(int v) => pale ? Color.lerp(Color(v), const Color(0xFFC9D3CF), 0.6)! : Color(v);
    canvas.drawOval(const Rect.fromLTWH(6, 48, 46, 8), Paint()..color = const Color(0x22000000));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(4, 22, 50, 30), const Radius.circular(6)),
        Paint()..color = c(0xFFB07A10));
    canvas.drawPath(Path()..moveTo(4, 24)..quadraticBezierTo(29, 0, 54, 24)..close(), Paint()..color = c(0xFFD49A1E));
    canvas.drawRect(const Rect.fromLTWH(4, 30, 50, 3), Paint()..color = c(0xFF8A5A0C));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(25, 28, 8, 11), const Radius.circular(2)),
        Paint()..color = c(0xFFFFE29A));
  }

  @override
  bool shouldRepaint(covariant _CoffrePainter old) => old.pale != pale;
}

/// Le nom de l'univers, à côté d'une étape faite (même couleur que l'étape).
class _Etiquette extends StatelessWidget {
  const _Etiquette({required this.stop});

  final MapStop stop;

  @override
  Widget build(BuildContext context) {
    final step = stop.step;
    final rejouer = step.isPause && stop.state == StopState.done && !progressStore.pauseWon(step.pause!);
    final fg = step.isPause ? _violetJeu : (step.isChallenge ? AppColors.sunInk : stop.color);
    final bg = step.isPause
        ? const Color(0xFFEFE6FF)
        : (step.universe != null ? universeById(step.universe!).bg : AppColors.sunBg);
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9),
          boxShadow: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 2))],
        ),
        child: Text(rejouer ? 'Rejoue pour l\'étoile' : _nomCourt(step),
            maxLines: 1, overflow: TextOverflow.ellipsis, style: bodyStyle(11, weight: FontWeight.w800, color: fg)),
      ),
    );
  }
}

/// La bulle de l'étape en cours : son univers, son titre, et « Jouer ».
class _Bulle extends StatelessWidget {
  const _Bulle({required this.stop});

  final MapStop stop;

  @override
  Widget build(BuildContext context) {
    final step = stop.step;
    final couleur = step.isPause ? _violetJeu : (step.isChallenge ? AppColors.sunInk : stop.color);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x381F4D3A), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(10)),
              child: Text(_nomCourt(step), style: bodyStyle(12, weight: FontWeight.w800, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 6),
          Text(step.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: bodyStyle(15, weight: FontWeight.w800, height: 1.15)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: Material(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: stop.onTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(step.isChallenge ? 'Relever' : 'Jouer',
                        style: bodyStyle(15, weight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(width: 4),
                    const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
