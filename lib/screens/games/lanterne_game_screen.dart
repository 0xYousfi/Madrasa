import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import 'game_common.dart';
import 'lanterne/figures.dart';

part 'lanterne/dessin.dart';

/// Les pièces de la lanterne (docs/jeux/lanterne.md) : la vision dans l'espace.
/// L'enfant pose des pièces (triangles, carrés, parallélogrammes) sur l'ombre d'une figure :
/// une lanterne, un bateau, un palmier, un chameau. Aux niveaux plus hauts, il les fait tourner.
class LanterneGameScreen extends StatefulWidget {
  const LanterneGameScreen({super.key});

  @override
  State<LanterneGameScreen> createState() => _LanterneGameScreenState();
}

class _Piece {
  _Piece(this.forme, this.couleur, {this.intrus = false});

  /// La forme d'origine (dans le sens de l'ombre), et sa couleur.
  final List<Offset> forme;
  final Color couleur;
  final bool intrus;
  double angle = 0;
  Offset pos = Offset.zero;
  bool pose = false;

  /// Moment du dernier faux dépôt (la pièce secoue la tête) et s'il fallait la tourner.
  double secoue = -10;
  bool aTourner = false;

  List<Offset> get polygone {
    final p = tourner(forme, angle), c = centre(p);
    return [for (final o in p) o - c + pos];
  }
}

class _LanterneGameScreenState extends State<LanterneGameScreen> with SingleTickerProviderStateMixin {
  static const _id = 'lanterne';
  late int _level;
  late String _figure;
  late List<List<Offset>> _trous;
  late List<bool> _pleins;
  late List<_Piece> _pieces;
  late Rect _cadreFigure;
  int _faux = 0;
  _Piece? _prise;
  bool _fini = false;
  double _finT = -1;
  double _t = 0;
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  String? _pause;
  bool _ready = false;
  late final Ticker _ticker;

  /// Le plateau en unités : la figure, puis le bac des pièces (dessous, ou à droite sur écran large).
  Size _plateau = const Size(10, 10);
  bool? _large;

  GameInfo get info => games.firstWhere((g) => g.id == _id);
  NiveauLanterne get _cfg => niveauxLanterne[_level]!;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) {
      _t = d.inMicroseconds / 1e6;
      if (mounted) setState(() {});
    })
      ..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
    _nouvelle();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _nouvelle() {
    _level = gameStats.levelFor(_id, _pause);
    final rnd = math.Random();
    _figure = _cfg.figures[rnd.nextInt(_cfg.figures.length)];
    final brutes = piecesDe(_figure);
    final c0 = cadreDe(brutes.expand((p) => p));
    _trous = [for (final p in brutes) [for (final o in p) o - c0.topLeft]];
    _cadreFigure = Rect.fromLTWH(0, 0, c0.width, c0.height);
    _pleins = List.filled(_trous.length, false);
    final couleurs = couleursLanterne[_figure.startsWith('lanterne') ? 'lanterne' : _figure]!;
    _pieces = [
      for (var i = 0; i < _trous.length; i++) _Piece(_trous[i], couleurs[i % couleurs.length]),
      for (var i = 0; i < _cfg.intrus; i++) _Piece(intrusLanterne[i % intrusLanterne.length], couleurs[(i + 2) % couleurs.length], intrus: true),
    ]..shuffle(rnd);
    if (_cfg.pas > 0) {
      final tours = 360 ~/ _cfg.pas;
      for (final p in _pieces) {
        p.angle = (1 + rnd.nextInt(tours - 1)) * _cfg.pas.toDouble();
      }
      // Au moins une pièce arrive dans le bon sens : l'enfant voit tout de suite comment faire.
      _pieces.first.angle = 0;
    }
    _faux = 0;
    _prise = null;
    _fini = false;
    _finT = -1;
    _result = null;
    _large = null;
  }

  /// Range les pièces pas encore posées dans le bac, selon la forme de l'écran.
  void _ranger(bool large) {
    if (_large == large) return;
    _large = large;
    final libres = _pieces.where((p) => !p.pose).toList();
    final taille = _pieces.map((p) => cadreDe(tourner(p.forme, p.angle)).longestSide).fold<double>(0.0, (a, b) => math.max(a, b)) + 0.5;
    final fw = _cadreFigure.width, fh = _cadreFigure.height;
    final n = libres.length;
    if (large) {
      final lignes = math.max(1, (fh / taille).floor());
      final cols = (n / lignes).ceil().clamp(1, 4).toInt();
      final x0 = fw + 1.0;
      for (var i = 0; i < n; i++) {
        libres[i].pos = Offset(x0 + taille * (i % cols + 0.5), taille * (i ~/ cols + 0.5));
      }
      _plateau = Size(x0 + taille * cols, math.max(fh, taille * (n / cols).ceil()));
    } else {
      final cols = math.max(2, (math.max(fw, 6.0) / taille).floor()).clamp(2, 4).toInt();
      final y0 = fh + 0.9;
      for (var i = 0; i < n; i++) {
        libres[i].pos = Offset(taille * (i % cols + 0.5), y0 + taille * (i ~/ cols + 0.5));
      }
      _plateau = Size(math.max(fw, taille * cols), y0 + taille * (n / cols).ceil());
    }
  }

  _Piece? _sous(Offset u) {
    for (final p in _pieces.reversed) {
      if (!p.pose && dansPolygone(u, p.polygone)) return p;
    }
    return null;
  }

  void _tourner(_Piece p) {
    if (_cfg.pas == 0 || p.pose || _fini) return;
    HapticFeedback.selectionClick();
    setState(() => p.angle = (p.angle + _cfg.pas) % 360);
  }

  void _deposer(_Piece p) {
    final poly = tourner(p.forme, p.angle);
    int? proche;
    var bonSensAilleurs = false;
    for (var i = 0; i < _trous.length; i++) {
      if (_pleins[i]) continue;
      final d = (centre(_trous[i]) - p.pos).distance;
      if (d > 0.75) continue;
      if (!p.intrus && memeForme(poly, _trous[i])) {
        proche = i;
        break;
      }
      bonSensAilleurs = bonSensAilleurs || (!p.intrus && memeForme(p.forme, _trous[i]));
      proche ??= -1;
    }
    if (proche != null && proche >= 0) {
      HapticFeedback.lightImpact();
      p
        ..pos = centre(_trous[proche])
        ..pose = true;
      _pleins[proche] = true;
      // La pièce posée passe dessous : les autres restent faciles à prendre.
      _pieces
        ..remove(p)
        ..insert(0, p);
      if (_pleins.every((b) => b)) _terminer();
      return;
    }
    if (proche == -1 || _cadreFigure.inflate(0.2).contains(p.pos)) {
      _faux++;
      p
        ..secoue = _t
        ..aTourner = bonSensAilleurs && _cfg.pas > 0;
      HapticFeedback.selectionClick();
    }
  }

  void _terminer() {
    _fini = true;
    _finT = _t;
    _ok = _faux <= _cfg.fauxMax;
    if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
    final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _faux, lowerIsBetter: true, pause: _pause);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _result = r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final nom = nomsLanterne[_figure]!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GameHeader(info: info, level: _level),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                _cfg.pas > 0
                    ? 'Construis $nom. Touche une pièce pour la tourner.'
                    : 'Pose les pièces sur l\'ombre pour construire $nom.',
                textAlign: TextAlign.center,
                style: bodyStyle(15, weight: FontWeight.w700, color: AppColors.muted),
              ),
            ),
            Expanded(
              child: r != null
                  ? GameEnd(
                      ok: _ok,
                      title: _ok ? 'Tu as construit $nom !' : 'Tu as réussi, avec de l\'aide',
                      message: _ok
                          ? 'Bravo, tes yeux ont bien cherché la place de chaque pièce.\n\n$missionLanterne'
                          : 'Regarde bien la forme de l\'ombre avant de poser une pièce. Tu y arriveras !',
                      facts: [
                        GameFact('Pièces mal placées', '$_faux', good: _ok),
                        GameFact('Pour gagner', '${_cfg.fauxMax} au plus'),
                      ],
                      level: _level,
                      game: _id,
                      record: r.record,
                      change: r.change,
                      onReplay: () => setState(_nouvelle),
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : LayoutBuilder(builder: (context, box) {
                      _ranger(box.maxWidth > box.maxHeight * 1.15);
                      final marge = 16.0;
                      final s = math.min((box.maxWidth - 2 * marge) / _plateau.width,
                          (box.maxHeight - 2 * marge) / _plateau.height);
                      final o = Offset((box.maxWidth - _plateau.width * s) / 2, (box.maxHeight - _plateau.height * s) / 2);
                      Offset u(Offset px) => (px - o) / s;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) {
                          final p = _sous(u(d.localPosition));
                          if (p != null) _tourner(p);
                        },
                        onPanStart: (d) {
                          if (_fini) return;
                          final p = _sous(u(d.localPosition));
                          if (p == null) return;
                          setState(() {
                            _prise = p;
                            _pieces
                              ..remove(p)
                              ..add(p);
                          });
                        },
                        onPanUpdate: (d) {
                          final p = _prise;
                          if (p == null) return;
                          setState(() {
                            final n = p.pos + d.delta / s;
                            p.pos = Offset(n.dx.clamp(0.0, _plateau.width), n.dy.clamp(0.0, _plateau.height));
                          });
                        },
                        onPanEnd: (_) {
                          final p = _prise;
                          if (p == null) return;
                          setState(() {
                            _prise = null;
                            _deposer(p);
                          });
                        },
                        child: Semantics(
                          label: 'Construis $nom : ${_pleins.where((b) => b).length} pièces posées sur ${_trous.length}',
                          child: CustomPaint(
                            size: Size(box.maxWidth, box.maxHeight),
                            painter: _LanternePainter(
                              figure: _figure,
                              trous: _trous,
                              pleins: _pleins,
                              pieces: _pieces,
                              prise: _prise,
                              contours: _cfg.contours,
                              echelle: s,
                              origine: o,
                              t: _t,
                              finT: _finT,
                            ),
                          ),
                        ),
                      );
                    }),
            ),
          ],
        ),
      ),
    );
  }
}
