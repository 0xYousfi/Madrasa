import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/pause_question.dart';
import 'lesson_video.dart' show videoUri;
import 'voix.dart';

/// La pause-question d'une vidéo de récit, « comme au cinéma » (maquettes du 28 décembre 2026,
/// direction C v2) : l'image figée reste nette, la lumière baisse vers un brun chaud (jamais du noir),
/// la question s'écrit sur l'image, et deux gros boutons de « verre de sable » attendent en bas.
///
/// La voix lit la question puis chaque réponse (la réponse lue s'éclaire). Un seul toucher :
/// bonne réponse, le bouton devient miel (quelques grains dorés) ; mauvaise réponse, il s'efface
/// en sable, jamais en rouge, et la bonne s'éclaire. Pas de « bravo », pas de point, pas de
/// deuxième essai : la suite du récit donne la réponse. Le retour est lu, un anneau se remplit
/// (2 s) et [onFini] fait reprendre la vidéo. Sans réponse : la voix relit une fois après 10 s,
/// et la vidéo reprend d'elle-même 15 s plus tard. L'écran n'est jamais bloqué.
class PauseQuestionOverlay extends StatefulWidget {
  const PauseQuestionOverlay({super.key, required this.question, required this.video, required this.onFini});

  final PauseQuestion question;

  /// Le nom de la vidéo (pour les voix : questions/<video>-p-q.mp3…).
  final String video;
  final VoidCallback onFini;

  @override
  State<PauseQuestionOverlay> createState() => _PauseQuestionOverlayState();
}

/// Les couleurs de l'univers de la Hijra (docs/conception/pilote-video/hijra.md).
class _C {
  static const creme = Color(0xFFFFF6E8);
  static const mielClair = Color(0xFFFFD68C);
  static const ombre = Color(0xFF1E0E04);
  static const brun = Color(0xFF341A0C);
  static const encre = Color(0xFF4A260E);
  static const lecture = Color(0xFF8A5428);
  static const verre = Color(0xFFFFF1D8);
  static const levre = Color(0xFF965C30);
  static const levreMiel = Color(0xFFC47828);
  static const lisere = Color(0xFFD6964A);
  static const miel1 = Color(0xFFFFE2A0);
  static const miel2 = Color(0xFFF4B054);
  static const indigo = Color(0xFF1F4E8C);
  static const soleil = Color(0xFFF5A524);
}

enum _Etat { libre, lu, juste, faux, efface }

class _PauseQuestionOverlayState extends State<PauseQuestionOverlay> with TickerProviderStateMixin {
  /// L'apparition : la lumière baisse, la question glisse, les boutons montent.
  late final AnimationController _entree =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

  /// L'image respire à peine (zoom de 1,00 à 1,03), pour ne pas sembler « morte ».
  late final AnimationController _souffle =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))..forward();

  /// Les grains dorés de la bonne réponse.
  late final AnimationController _grains = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  /// L'anneau qui se remplit avant la reprise.
  late final AnimationController _anneau = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  /// Les boutons pulsent une fois au rappel.
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  int? _choisi;
  int? _lu;
  bool _fini = false;
  Timer? _rappel;
  Timer? _reprise;

  PauseQuestion get q => widget.question;

  List<String> get _lecture => [
        PauseQuestion.voixQuestion(widget.video),
        for (var i = 0; i < q.choices.length; i++) PauseQuestion.voixReponse(widget.video, q.choices[i].rang),
      ];

  @override
  void initState() {
    super.initState();
    HapticFeedback.selectionClick();
    // La voix commence quand la question est écrite.
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && _choisi == null) _lire(premiere: true);
    });
  }

  @override
  void dispose() {
    _rappel?.cancel();
    _reprise?.cancel();
    Voix.arreter();
    _entree.dispose();
    _souffle.dispose();
    _grains.dispose();
    _anneau.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _lire({bool premiere = false}) async {
    await Voix.jouer(_lecture, quand: (i) {
      if (mounted && _choisi == null) setState(() => _lu = i > 0 ? i - 1 : null);
    });
    if (!mounted || _choisi != null || _fini) return;
    if (premiere) {
      // Pas de réponse : un seul rappel après 10 s, puis la vidéo reprend 15 s plus tard.
      _rappel = Timer(const Duration(seconds: 10), () {
        if (!mounted || _choisi != null) return;
        _pulse.forward(from: 0);
        _lire();
        _reprise = Timer(const Duration(seconds: 15), () {
          if (mounted && _choisi == null) _terminer();
        });
      });
    }
  }

  Future<void> _repondre(int i) async {
    if (_choisi != null || _fini) return;
    _rappel?.cancel();
    _reprise?.cancel();
    final juste = q.choices[i].correct;
    juste ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    setState(() {
      _choisi = i;
      _lu = null;
    });
    if (juste && !_moinsDAnimations) _grains.forward(from: 0);
    // Le retour est lu (au moins le temps de le lire des yeux), puis l'anneau, puis la reprise.
    await Future.wait([
      Voix.jouer([PauseQuestion.voixRetour(widget.video, q.choices[i].rang)]),
      Future.delayed(const Duration(milliseconds: 2600)),
    ]);
    if (!mounted) return;
    await _anneau.forward(from: 0);
    if (mounted) _terminer();
  }

  void _terminer() {
    if (_fini) return;
    _fini = true;
    _rappel?.cancel();
    _reprise?.cancel();
    Voix.arreter();
    widget.onFini();
  }

  bool get _moinsDAnimations => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  _Etat _etat(int i) {
    final c = _choisi;
    if (c == null) return _lu == i ? _Etat.lu : _Etat.libre;
    if (i == c) return q.choices[i].correct ? _Etat.juste : _Etat.faux;
    // L'autre bouton : la bonne réponse s'éclaire quand on s'est trompé ; sinon il s'efface.
    return q.choices[i].correct ? _Etat.juste : _Etat.efface;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      // Les maquettes sont dessinées sur 1280 px de large : k ramène leurs mesures à l'écran.
      final k = box.maxWidth / 1280;
      final choisi = _choisi;
      final retour = choisi == null ? null : q.choices[choisi].feedback;
      return Stack(
        fit: StackFit.expand,
        children: [
          // L'image figée, qui respire à peine.
          AnimatedBuilder(
            animation: _souffle,
            builder: (_, child) => Transform.scale(
                scale: _moinsDAnimations ? 1 : 1 + 0.03 * Curves.easeOut.transform(_souffle.value), child: child),
            child: Image.network(videoUri(q.image).toString(), fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(color: _C.brun)),
          ),
          // La lumière baisse vers un brun chaud, plus fort en haut et en bas (là où l'on écrit).
          FadeTransition(
            opacity: CurvedAnimation(parent: _entree, curve: const Interval(0, 0.36, curve: Curves.easeOut)),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.42, 0.55, 1],
                  colors: [Color(0xE6341A0C), Color(0x1F341A0C), Color(0x1F341A0C), Color(0xB0341A0C)],
                ),
              ),
            ),
          ),
          // La question (ou le retour, à la même place).
          Positioned(
            left: 150 * k,
            right: 150 * k,
            top: 26 * k,
            child: _apparition(
              from: 0.25,
              to: 0.55,
              dy: -0.25,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: retour == null ? _question(k) : _retour(k, retour),
              ),
            ),
          ),
          // Le haut-parleur (relire), puis l'anneau de la reprise.
          Positioned(
            left: 34 * k,
            top: 34 * k,
            child: _apparition(from: 0.25, to: 0.55, child: _rond(k)),
          ),
          // Les deux réponses, en bas, sous les pouces.
          Positioned(
            left: 150 * k,
            right: 150 * k,
            bottom: 44 * k,
            height: 246 * k,
            child: Row(
              children: [
                for (var i = 0; i < q.choices.length; i++) ...[
                  if (i > 0) SizedBox(width: 60 * k),
                  Expanded(
                    child: _apparition(
                      from: 0.5 + 0.14 * i,
                      to: 0.86 + 0.14 * i,
                      dy: 0.35,
                      rebond: true,
                      child: _Bouton(
                        k: k,
                        choix: q.choices[i],
                        etat: _etat(i),
                        pulse: _pulse,
                        index: i,
                        total: q.choices.length,
                        onTap: () => _repondre(i),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Les grains dorés au-dessus de la bonne réponse.
          if (choisi != null && q.choices[choisi].correct)
            Positioned(
              left: 150 * k,
              right: 150 * k,
              bottom: 200 * k,
              height: 200 * k,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _grains,
                  builder: (_, __) => CustomPaint(
                    painter: _Grains(t: _grains.value, cote: choisi == 0 ? -1 : (choisi == q.choices.length - 1 ? 1 : 0)),
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  /// Fondu et petit glissement (ou montée avec rebond) entre [from] et [to] de l'apparition.
  Widget _apparition({required double from, required double to, double dy = 0, bool rebond = false, required Widget child}) {
    final intervalle = Interval(from.clamp(0.0, 1.0), to.clamp(0.0, 1.0));
    final fondu = CurvedAnimation(parent: _entree, curve: intervalle);
    // Le rebond dépasse 1 : il sert au mouvement, jamais à l'opacité.
    final mouvement = CurvedAnimation(
        parent: _entree,
        curve: Interval(intervalle.begin, intervalle.end, curve: rebond ? Curves.easeOutBack : Curves.easeOut));
    return FadeTransition(
      opacity: fondu,
      child: AnimatedBuilder(
        animation: mouvement,
        builder: (_, c) => FractionalTranslation(translation: Offset(0, dy * (1 - mouvement.value)), child: c),
        child: child,
      ),
    );
  }

  static List<Shadow> _ombres(double k) =>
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

/// Une réponse : un gros bouton de « verre de sable », avec une épaisseur dessous
/// (on a envie d'appuyer) et un fin lisere doré, comme une enluminure.
class _Bouton extends StatelessWidget {
  const _Bouton({
    required this.k,
    required this.choix,
    required this.etat,
    required this.pulse,
    required this.index,
    required this.total,
    required this.onTap,
  });

  final double k;
  final PauseChoice choix;
  final _Etat etat;
  final Animation<double> pulse;
  final int index;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final juste = etat == _Etat.juste;
    final faux = etat == _Etat.faux;
    final efface = etat == _Etat.efface;
    final lu = etat == _Etat.lu;
    final levre = 12 * k + 2;
    final rayon = BorderRadius.circular(200);
    final enfonce = faux ? 6 * k + 2 : 0.0;
    final lecture = choix.lecture;
    final libelle = lecture == null ? choix.text : '${choix.text}, $lecture';
    return Semantics(
      button: true,
      label: 'Réponse ${index + 1} sur $total : $libelle',
      child: AnimatedOpacity(
        opacity: efface ? 0.12 : (faux ? 0.45 : 1),
        duration: const Duration(milliseconds: 450),
        child: AnimatedBuilder(
          animation: pulse,
          builder: (_, child) => Transform.scale(scale: 1 + 0.06 * math.sin(math.pi * pulse.value), child: child),
          child: GestureDetector(
            onTap: onTap,
            child: Stack(
              children: [
                // L'épaisseur, dessous.
                Positioned.fill(
                  top: levre,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: juste ? _C.levreMiel : _C.levre,
                      borderRadius: rayon,
                      boxShadow: [BoxShadow(color: _C.ombre.withValues(alpha: 0.45), blurRadius: 16 * k, offset: Offset(0, 8 * k))],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 160),
                  left: 0,
                  right: 0,
                  top: enfonce,
                  bottom: levre - enfonce,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: rayon,
                      boxShadow: juste || lu
                          ? [BoxShadow(color: const Color(0xFFFFC86E).withValues(alpha: juste ? 0.75 : 0.45), blurRadius: 36 * k + 6)]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: rayon,
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 14 * k + 2, sigmaY: 14 * k + 2),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          decoration: BoxDecoration(
                            borderRadius: rayon,
                            color: juste ? null : _C.verre.withValues(alpha: lu ? 0.86 : 0.72),
                            gradient: juste
                                ? const LinearGradient(
                                    begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_C.miel1, _C.miel2])
                                : null,
                            border: Border.all(color: const Color(0xFFFFFAF0), width: 3 * k + 0.5),
                          ),
                          padding: EdgeInsets.all(9 * k + 1),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: rayon,
                              border: Border.all(
                                  color: (juste ? const Color(0xFFFFF6DC) : _C.lisere).withValues(alpha: 0.75),
                                  width: 2 * k + 0.4),
                            ),
                            child: Center(child: _texte()),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _texte() {
    final lecture = choix.lecture;
    final principal = choix.arabe
        ? Text(choix.text,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.getFont('Amiri',
                fontSize: math.max(92 * k, 24), fontWeight: FontWeight.w700, color: _C.encre, height: 1.25))
        : Text(choix.text,
            textAlign: TextAlign.center,
            style: GoogleFonts.getFont('Baloo Bhaijaan 2',
                fontSize: math.max(66 * k, 17), fontWeight: FontWeight.w800, color: _C.encre, height: 1.1));
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          principal,
          if (lecture != null)
            Text(lecture,
                style: GoogleFonts.getFont('Baloo Bhaijaan 2',
                    fontSize: math.max(34 * k, 11), fontWeight: FontWeight.w700, color: _C.lecture, height: 1.0)),
        ],
      ),
    );
  }
}

/// Le filet d'ornement : deux traits qui s'effacent vers l'extérieur, une étoile à huit branches au milieu.
class _Filet extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.height * 0.42;
    for (final s in [-1.0, 1.0]) {
      final debut = c + Offset(s * r * 2, 0);
      final fin = Offset(s < 0 ? 0 : size.width, c.dy);
      final p = Paint()
        ..strokeWidth = math.max(1, size.height / 9)
        ..shader = ui.Gradient.linear(debut, fin, [_C.mielClair.withValues(alpha: 0.8), _C.mielClair.withValues(alpha: 0)]);
      canvas.drawLine(debut, fin, p);
    }
    _etoile(canvas, c, r, _C.mielClair.withValues(alpha: 0.9), math.max(1, size.height / 10));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Étoile à huit branches (deux carrés croisés), contour seulement, avec un point au centre.
void _etoile(Canvas canvas, Offset c, double r, Color color, double trait) {
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = trait
    ..color = color;
  for (final rot in [0.0, math.pi / 4]) {
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final a = rot + math.pi / 4 + i * math.pi / 2;
      final pt = c + Offset(r * math.cos(a), r * math.sin(a));
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    path.close();
    canvas.drawPath(path, p);
  }
  canvas.drawCircle(c, r * 0.22, Paint()..color = color);
}

/// Quelques grains dorés et petites étoiles qui montent au-dessus de la bonne réponse.
class _Grains extends CustomPainter {
  _Grains({required this.t, required this.cote});

  final double t;

  /// -1 : bouton de gauche, 1 : bouton de droite.
  final int cote;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rnd = math.Random(7);
    final x0 = cote < 0 ? 0.0 : (cote > 0 ? size.width / 2 : size.width / 4);
    final w = size.width / 2;
    final fondu = t < 0.7 ? 1.0 : (1 - t) / 0.3;
    for (var i = 0; i < 28; i++) {
      final x = x0 + w * (0.08 + 0.84 * rnd.nextDouble());
      final vitesse = 0.5 + rnd.nextDouble();
      final y = size.height * (1 - t * vitesse * 0.9) - rnd.nextDouble() * 20;
      final r = (2.5 + rnd.nextDouble() * 3.5) * size.height / 200;
      final a = (0.45 + 0.45 * rnd.nextDouble()) * fondu;
      if (i % 9 == 0) {
        _etoile(canvas, Offset(x, y), r * 2.4, const Color(0xFFFFE8AA).withValues(alpha: a * 0.8), math.max(1, r / 3));
      } else {
        canvas.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xFFFFE6A5).withValues(alpha: a));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Grains old) => old.t != t;
}

/// L'anneau qui se remplit autour de ▶ : la vidéo va reprendre d'elle-même.
class _Anneau extends CustomPainter {
  _Anneau(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = _C.creme.withValues(alpha: 0.94));
    final trait = r * 0.16;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r - trait), -math.pi / 2, 2 * math.pi * t, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = trait
          ..strokeCap = StrokeCap.round
          ..color = _C.soleil);
    final u = r * 0.36;
    final play = Path()
      ..moveTo(c.dx - u * 0.55, c.dy - u)
      ..lineTo(c.dx - u * 0.55, c.dy + u)
      ..lineTo(c.dx + u * 0.95, c.dy)
      ..close();
    canvas.drawPath(play, Paint()..color = _C.indigo);
  }

  @override
  bool shouldRepaint(covariant _Anneau old) => old.t != t;
}
