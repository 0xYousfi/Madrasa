part of 'pause_question.dart';

// Les textes de la pause-question : la question, le retour, le rond du haut (voir pause_question.dart).

extension _Textes on _PauseQuestionOverlayState {
  List<Shadow> _ombres(double k) =>
      [Shadow(color: _C.ombre.withValues(alpha: 0.9), offset: Offset(0, 4 * k), blurRadius: 14 * k)];

  TextStyle _baloo(double size, FontWeight w, Color c, double k) => GoogleFonts.getFont('Baloo Bhaijaan 2',
      fontSize: size, fontWeight: w, color: c, height: 1.15, shadows: _ombres(k));

  Widget _question(double k) {
    final contexte = q.contexte;
    return Semantics(
      key: const ValueKey('question'),
      label: 'Question : ${contexte ?? ''} ${q.prompt}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: _choisi == null ? () => _lire() : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (contexte != null) ...[
              Text(contexte,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  style: _baloo(math.max(50 * k, 12.5), FontWeight.w700, _C.creme, k)),
              SizedBox(height: 18 * k, width: 380 * k, child: CustomPaint(painter: _Filet())),
            ],
            Text(q.prompt,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: _baloo(math.max(70 * k, 17), FontWeight.w800, _C.mielClair, k)),
          ],
        ),
      ),
    );
  }

  /// Le retour, à la place de la question. ﷺ s'écrit avec la police arabe.
  Widget _retour(double k, String texte) {
    final taille = math.max(64 * k, 16.0);
    final base = _baloo(taille, FontWeight.w800, _C.creme, k);
    final morceaux = texte.split('ﷺ');
    return Semantics(
      key: const ValueKey('retour'),
      liveRegion: true,
      label: texte,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(children: [
          for (var i = 0; i < morceaux.length; i++) ...[
            if (i > 0)
              TextSpan(
                  text: 'ﷺ',
                  style: GoogleFonts.getFont('Amiri',
                      fontSize: taille * 1.05, color: _C.mielClair, shadows: _ombres(k), height: 1.0)),
            TextSpan(text: morceaux[i]),
          ],
        ]),
        textAlign: TextAlign.center,
        maxLines: 3,
        style: base,
      ),
    );
  }

  /// Le rond en haut à gauche : le haut-parleur pendant la question, l'anneau de la reprise après.
  Widget _rond(double k) {
    final r = math.max(88 * k, 40.0);
    final cible = math.max(r, 48.0);
    if (_choisi != null) {
      return SizedBox(
        width: cible,
        height: cible,
        child: Center(
          child: AnimatedBuilder(
            animation: _anneau,
            builder: (_, __) => CustomPaint(
              size: Size.square(r),
              painter: _Anneau(_anneau.value),
            ),
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Écouter encore la question',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _lire(),
        child: SizedBox(
          width: cible,
          height: cible,
          child: Center(
            child: Container(
              width: r,
              height: r,
              decoration: BoxDecoration(
                color: _C.creme,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: _C.mielClair.withValues(alpha: 0.6), spreadRadius: 3 * k + 1)],
              ),
              child: Icon(Icons.volume_up_rounded, size: r * 0.58, color: _C.brun),
            ),
          ),
        ),
      ),
    );
  }
}
