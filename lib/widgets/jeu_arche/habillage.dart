part of 'jeu_arche.dart';

// L'habillage du jeu, posé sur l'image (même style que la pause-question « cinéma ») : le verset qui s'écrit puis
// s'efface, la pastille des couples, le haut-parleur, le bouton discret pour passer ; et les petits sons.

class _Habillage extends StatelessWidget {
  const _Habillage({
    required this.t,
    required this.total,
    required this.montes,
    required this.planches,
    required this.finT,
    required this.onEcouter,
    required this.onPasser,
  });

  final double t;
  final int total;
  final List<Species> montes;
  final _Planches? planches;
  final double finT;
  final VoidCallback onEcouter;
  final VoidCallback onPasser;

  @override
  Widget build(BuildContext context) {
    // Le verset (Hamidullah, 11:40, début) : 3,5 s en haut de l'image, puis il s'efface.
    final verset = (t < 0.4 ? t / 0.4 : (t > 3.5 ? 1 - (t - 3.5) / 0.6 : 1.0)).clamp(0.0, 1.0);
    final couples = [for (var i = 0; i < montes.length; i += 2) montes[i]];
    final brille = finT >= 0 ? (0.5 + 0.5 * math.sin((t - finT) * 6)) : 0.0;
    return Stack(children: [
      if (verset > 0)
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: IgnorePointer(
            child: Opacity(
              opacity: verset,
              child: Container(
                padding: const EdgeInsets.fromLTRB(56, 10, 56, 18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xB34A3220), Color(0x004A3220)],
                  ),
                ),
                child: Text(
                  '« Charge [dans l’arche] un couple de chaque espèce… » (Coran, 11:40)',
                  textAlign: TextAlign.center,
                  style: titleStyle(15, color: const Color(0xFFFFF4D6)).copyWith(
                    shadows: const [Shadow(color: Color(0xAA3A2410), blurRadius: 6)],
                  ),
                ),
              ),
            ),
          ),
        ),
      // En haut à gauche : réentendre la consigne.
      Positioned(
        left: 10,
        top: 10,
        child: Semantics(
          button: true,
          label: 'Réécouter la consigne',
          child: GestureDetector(
            onTap: onEcouter,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
              ),
              child: const Icon(Icons.volume_up_rounded, color: AppColors.teal, size: 26),
            ),
          ),
        ),
      ),
      // En haut à droite : une case par couple, qui se remplit de la petite image de l'espèce.
      Positioned(
        right: 10,
        top: 10,
        child: Semantics(
          label: '${couples.length} couples sur $total dans l\'arche',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Color.lerp(const Color(0xE6F4E4C1), const Color(0xFFFFE08A), brille),
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < total; i++)
                Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i < couples.length ? Colors.white : const Color(0x22000000),
                    shape: BoxShape.circle,
                  ),
                  child: i < couples.length ? CustomPaint(painter: _Mini(couples[i], planches)) : null,
                ),
            ]),
          ),
        ),
      ),
      // Pour les parents : passer le jeu (l'écran n'est jamais bloqué).
      Positioned(
        right: 8,
        bottom: 8,
        child: Semantics(
          button: true,
          label: 'Passer le jeu',
          child: GestureDetector(
            onTap: onPasser,
            child: Opacity(
              opacity: 0.45,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Color(0x55000000), shape: BoxShape.circle),
                child: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// La petite image d'une espèce dans sa case.
class _Mini extends CustomPainter {
  _Mini(this.species, this.planches);

  final Species species;
  final _Planches? planches;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(4);
    final ok = planches?.dessiner(canvas, species.name, 'attend', 0, r) ?? false;
    if (!ok) paintAnimal(canvas, r.center, r.height, species);
  }

  @override
  bool shouldRepaint(covariant _Mini old) => old.species != species || old.planches != planches;
}

/// Les petits sons du jeu (assets/jeux/arche/sons/, fabriqués chez nous, sans droits) : pop, toc, carillon, ding,
/// sabots. Joués à côté de la voix du narrateur, sans la couper. Sans son (tests, appareil muet) : rien ne se passe.
class _Bruits {
  final _lecteurs = <AudioPlayer>[];
  int _suivant = 0;

  void jouer(String nom) {
    try {
      if (_lecteurs.length < 3) _lecteurs.add(AudioPlayer());
      final l = _lecteurs[_suivant++ % _lecteurs.length];
      l.stop().then((_) => l.play(Contenu.audio('assets/jeux/arche/sons/$nom.mp3'), volume: 0.6)).catchError((_) {});
    } catch (_) {}
  }

  void fermer() {
    for (final l in _lecteurs) {
      l.dispose().catchError((_) {});
    }
  }
}
