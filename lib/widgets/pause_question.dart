import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/pause_question.dart';
import 'lesson_video.dart' show videoUri;
import 'voix.dart';

part 'pause_question_dessin.dart';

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
