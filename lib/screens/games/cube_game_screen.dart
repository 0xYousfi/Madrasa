import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/game_shapes.dart';
import '../../widgets/surah_card.dart';
import '../../widgets/three_d.dart';
import 'game_common.dart';

/// Le cube des formes (docs/jeux/cube.md) : tourner un objet dans sa tête (rotation mentale).
/// Aux niveaux 3 à 5, les faces portent les lettres arabes déjà apprises.
class CubeGameScreen extends StatefulWidget {
  const CubeGameScreen({super.key});

  @override
  State<CubeGameScreen> createState() => _CubeGameScreenState();
}

enum Turn { gauche, droite, haut, bas }

extension on Turn {
  /// Rotation d'un quart de tour : axe vertical (y) ou horizontal (x), et sens.
  (bool vertical, int quarter) get rot => switch (this) {
        Turn.gauche => (true, 1),
        Turn.droite => (true, 3),
        Turn.bas => (false, 3),
        Turn.haut => (false, 1),
      };

  IconData get icon => switch (this) {
        Turn.gauche => Icons.arrow_back_rounded,
        Turn.droite => Icons.arrow_forward_rounded,
        Turn.haut => Icons.arrow_upward_rounded,
        Turn.bas => Icons.arrow_downward_rounded,
      };

  String get label => switch (this) {
        Turn.gauche => 'à gauche',
        Turn.droite => 'à droite',
        Turn.haut => 'vers le haut',
        Turn.bas => 'vers le bas',
      };
}

/// Niveaux : nombre de quarts de tour, sens permis, tour de présentation, lettres, choix.
const _levels = <int, ({int turns, bool hidden, bool tour, bool letters, int choices})>{
  1: (turns: 1, hidden: false, tour: false, letters: false, choices: 3),
  2: (turns: 1, hidden: false, tour: false, letters: false, choices: 4),
  3: (turns: 1, hidden: true, tour: true, letters: true, choices: 4),
  4: (turns: 2, hidden: false, tour: false, letters: true, choices: 4),
  5: (turns: 2, hidden: true, tour: true, letters: true, choices: 4),
};

const _rounds = 5;
const _letters = ['ا', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ'];
const _faceColors = [
  Color(0xFFE8705F), Color(0xFF4C7BD0), Color(0xFF3FA36B), Color(0xFFF5A524), Color(0xFF8E6CC9), Color(0xFF0F6B63),
];

/// Les 6 faces : normale, et coins haut-gauche, haut-droite, bas-gauche vus de l'extérieur.
const _faces = [
  (V3(0, 0, -1), V3(-0.5, 0.5, -0.5), V3(0.5, 0.5, -0.5), V3(-0.5, -0.5, -0.5)),   // devant
  (V3(1, 0, 0), V3(0.5, 0.5, -0.5), V3(0.5, 0.5, 0.5), V3(0.5, -0.5, -0.5)),       // droite
  (V3(0, 1, 0), V3(-0.5, 0.5, 0.5), V3(0.5, 0.5, 0.5), V3(-0.5, 0.5, -0.5)),       // dessus
  (V3(-1, 0, 0), V3(-0.5, 0.5, 0.5), V3(-0.5, 0.5, -0.5), V3(-0.5, -0.5, 0.5)),    // gauche
  (V3(0, -1, 0), V3(-0.5, -0.5, -0.5), V3(0.5, -0.5, -0.5), V3(-0.5, -0.5, 0.5)),  // dessous
  (V3(0, 0, 1), V3(0.5, 0.5, 0.5), V3(-0.5, 0.5, 0.5), V3(0.5, -0.5, 0.5)),        // derrière
];

V3 _turn(V3 p, Turn t) {
  final (vertical, q) = t.rot;
  return vertical ? p.rotY90(q) : p.rotX90(q);
}

class _CubeGameScreenState extends State<CubeGameScreen> with SingleTickerProviderStateMixin {
  static const _id = 'cube';
  late int _level;
  int _round = 0;
  int _good = 0;
  List<int> _symbols = [];          // le symbole de chaque face
  List<Turn> _question = [];        // les quarts de tour demandés
  List<Turn> _applied = [];         // les quarts de tour déjà faits (après l'animation)
  List<int> _choices = [];
  int? _picked;
  late final AnimationController _anim = AnimationController(vsync: this)
    ..addListener(() => setState(() {}));
  String _phase = 'question';       // 'tour', 'question', 'turning', 'answered'
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  String? _pause;
  final _rnd = math.Random();

  GameInfo get info => games.firstWhere((g) => g.id == _id);
  ({int turns, bool hidden, bool tour, bool letters, int choices}) get _cfg => _levels[_level]!;

  @override
  void initState() {
    super.initState();
    _level = gameStats.levelOf(_id);
    _round = 0;
    _good = 0;
    _newRound();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  /// La face qui sera devant après les quarts de tour.
  int get _answerFace {
    for (var i = 0; i < 6; i++) {
      var n = _faces[i].$1;
      for (final t in _question) {
        n = _turn(n, t);
      }
      if (n.near(const V3(0, 0, -1))) return i;
    }
    return 0;
  }

  void _newRound() {
    final cfg = _cfg;
    final pool = cfg.letters ? ([..._letters]..shuffle(_rnd)) : null;
    _symbols = cfg.letters
        ? [for (var i = 0; i < 6; i++) _letters.indexOf(pool![i])]
        : ([0, 1, 2, 3, 4, 5]..shuffle(_rnd));
    final allowed = cfg.hidden ? Turn.values : const [Turn.gauche, Turn.bas];
    _question = [];
    while (_question.length < cfg.turns) {
      final t = allowed[_rnd.nextInt(allowed.length)];
      if (_question.isNotEmpty && _question.last == t) continue;   // pas deux fois le même sens
      _question.add(t);
    }
    _applied = [];
    final answer = _answerFace;
    final others = [0, 1, 2, 3, 4, 5]..remove(answer)..shuffle(_rnd);
    _choices = [answer, ...others.take(cfg.choices - 1)]..shuffle(_rnd);
    _picked = null;
    if (cfg.tour) {
      _phase = 'tour';
      _anim
        ..duration = const Duration(milliseconds: 4400)
        ..forward(from: 0).whenComplete(() {
          if (mounted) setState(() => _phase = 'question');
        });
    } else {
      _phase = 'question';
      _anim.value = 0;
    }
  }

  void _answer(int face) {
    if (_phase != 'question') return;
    setState(() {
      _picked = face;
      if (face == _answerFace) _good++;
      _phase = 'turning';
    });
    face == _answerFace ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    _turnNext();
  }

  /// On fait tourner le cube, quart de tour après quart de tour, pour voir la réponse.
  void _turnNext() {
    if (_applied.length >= _question.length) {
      setState(() => _phase = 'answered');
      return;
    }
    _anim
      ..duration = const Duration(milliseconds: 900)
      ..forward(from: 0).whenComplete(() {
        if (!mounted) return;
        setState(() => _applied = [..._applied, _question[_applied.length]]);
        _anim.value = 0;
        _turnNext();
      });
  }

  void _next() {
    if (_round + 1 >= _rounds) {
      _ok = _good >= 4;
      if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
      final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _good, maxLevel: 5);
      setState(() => _result = r);
      return;
    }
    setState(() {
      _round++;
      _newRound();
    });
  }

  void _replay() {
    setState(() {
      _level = gameStats.levelOf(_id);
      _round = 0;
      _good = 0;
      _result = null;
      _newRound();
    });
  }

  Widget _symbol(int face, double size) {
    final s = _symbols[face];
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SymbolPainter(_cfg.letters, s)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final cfg = _cfg;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GameHeader(info: info, level: _level),
            Expanded(
              child: r != null
                  ? GameEnd(
                      ok: _ok,
                      title: '$_good cubes bien tournés sur $_rounds',
                      facts: [
                        GameFact('Bonnes réponses', '$_good / $_rounds', good: _ok),
                        const GameFact('Pour gagner', '4 bonnes réponses'),
                      ],
                      level: _level,
                      game: _id,
                      message: _ok
                          ? 'Bravo ! Tu sais faire tourner le cube dans ta tête.'
                          : 'Imagine le cube qui tourne, face après face, avant de choisir.',
                      record: r.record,
                      change: r.change,
                      onReplay: _replay,
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : Column(
                      children: [
                        Text('Cube ${_round + 1} sur $_rounds', style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.muted)),
                        Text(_phase == 'tour' ? 'Regarde bien toutes les faces…' : 'Quelle face sera devant ?',
                            style: titleStyle(22, color: info.color)),
                        const SizedBox(height: 6),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: 4,
                          children: [
                            Text('Le cube tourne ', style: bodyStyle(15, weight: FontWeight.w700)),
                            for (final t in _question) ...[
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: info.color, borderRadius: BorderRadius.circular(10)),
                                child: Icon(t.icon, color: Colors.white, size: 26),
                              ),
                            ],
                          ],
                        ),
                        Text(_question.map((t) => t.label).join(', puis '),
                            style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                        Expanded(
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _CubePainter(
                              symbols: _symbols,
                              letters: cfg.letters,
                              applied: _applied,
                              turning: _phase == 'turning' && _applied.length < _question.length
                                  ? _question[_applied.length]
                                  : null,
                              t: Curves.easeInOut.transform(_anim.value),
                              tour: _phase == 'tour' ? _anim.value : null,
                              highlightFront: _phase == 'answered',
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                          child: Row(
                            children: [
                              for (final f in _choices)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Material(
                                      color: _picked == null
                                          ? Colors.white
                                          : (f == _answerFace
                                              ? AppColors.goodBg
                                              : (f == _picked ? AppColors.sunBg : Colors.white)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: BorderSide(
                                            color: _picked != null && f == _answerFace ? AppColors.green : AppColors.line,
                                            width: 2),
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: _phase == 'question' ? () => _answer(f) : null,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Center(child: _symbol(f, 52)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 60,
                          child: _phase != 'answered'
                              ? null
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(_picked == _answerFace ? 'Oui, c\'est elle !' : 'Regarde : c\'est celle-ci.',
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: bodyStyle(15, weight: FontWeight.w800)),
                                    ),
                                    const SizedBox(width: 10),
                                    FilledButton(
                                      onPressed: _next,
                                      style: FilledButton.styleFrom(backgroundColor: info.color, shape: const StadiumBorder()),
                                      child: const Text('Suivant'),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le dessin d'un symbole dans un carré : une forme de couleur, ou une lettre arabe.
class _SymbolPainter extends CustomPainter {
  const _SymbolPainter(this.letters, this.index);

  final bool letters;
  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    if (!letters) {
      ShapePainter(GameShape.values[index], _faceColors[index]).paint(canvas, size);
      return;
    }
    final tp = TextPainter(
      text: TextSpan(text: _letters[index], style: quranStyle(size.height * 0.62, color: _faceColors[index % 6])),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, size.height / 2 - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _SymbolPainter old) => old.letters != letters || old.index != index;
}

class _CubePainter extends CustomPainter {
  _CubePainter({
    required this.symbols,
    required this.letters,
    required this.applied,
    required this.turning,
    required this.t,
    required this.tour,
    required this.highlightFront,
  });

  final List<int> symbols;
  final bool letters;
  final List<Turn> applied;
  final Turn? turning;
  final double t;
  final double? tour;
  final bool highlightFront;

  V3 _place(V3 p) {
    var v = p;
    for (final a in applied) {
      v = _turn(v, a);
    }
    final tu = turning;
    if (tu != null) {
      final (vertical, q) = tu.rot;
      final angle = (q == 1 ? 1 : -1) * math.pi / 2 * t;
      v = vertical ? v.rotY(angle) : v.rotX(angle);
    }
    final tr = tour;
    if (tr != null) {   // le tour de présentation : un tour à l'horizontale, puis un à la verticale
      v = tr < 0.5 ? v.rotY(2 * math.pi * Curves.easeInOut.transform(tr * 2)) : v.rotX(2 * math.pi * Curves.easeInOut.transform(tr * 2 - 1));
    }
    return v;
  }

  V3 _view(V3 p) => p.rotY(0.55).rotX(-0.45);

  @override
  void paint(Canvas canvas, Size size) {
    final cam = Camera3(center: size.center(Offset.zero), scale: math.min(size.width, size.height) * 0.42, distance: 6);
    final faces = <(double, int)>[];
    for (var i = 0; i < 6; i++) {
      final n = _view(_place(_faces[i].$1));
      if (n.z < -0.02) faces.add((n.z, i));
    }
    for (final (_, i) in faces) {
      final (normal, tl, trc, bl) = _faces[i];
      final p0 = cam.project(_view(_place(tl)));
      final p1 = cam.project(_view(_place(trc)));
      final p3 = cam.project(_view(_place(bl)));
      final p2 = p1 + (p3 - p0);
      final quad = Path()..addPolygon([p0, p1, p2, p3], true);
      final front = _place(normal).near(const V3(0, 0, -1));
      final light = _view(_place(normal)).y * 0.12;
      canvas.drawPath(quad, Paint()..color = shade(const Color(0xFFFFF8EC), light - 0.02));
      canvas.drawPath(
          quad,
          Paint()
            ..color = highlightFront && front ? AppColors.green : const Color(0xFFB8A88A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = highlightFront && front ? 6 : 3
            ..strokeJoin = StrokeJoin.round);
      // Le symbole, posé sur la face (une transformation affine du carré 100 × 100).
      final a = (p1 - p0) / 100, c = (p3 - p0) / 100;
      canvas.save();
      canvas.transform(Float64List.fromList([
        a.dx, a.dy, 0, 0, //
        c.dx, c.dy, 0, 0, //
        0, 0, 1, 0, //
        p0.dx, p0.dy, 0, 1,
      ]));
      _SymbolPainter(letters, symbols[i]).paint(canvas, const Size(100, 100));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CubePainter old) => true;
}
