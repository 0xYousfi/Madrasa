import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'game_common.dart';

part 'ark_game/dessins.dart';
part 'ark_game/animaux.dart';

/// Deux par deux (docs/jeux/arche.md) : le premier jeu tiré d'un récit (Nouh, Coran 11:40).
/// L'enfant joue avec son arche en bois : il fait monter les animaux par couples, et, aux
/// niveaux 4 et 5, il garde l'arche droite en mettant les couples lourds d'un côté puis de
/// l'autre. Nouh n'est jamais montré ; le jeu ne montre ni la pluie ni l'eau qui monte.
class ArkGameScreen extends StatefulWidget {
  const ArkGameScreen({super.key});

  @override
  State<ArkGameScreen> createState() => _ArkGameScreenState();
}

/// Niveaux : nombre d'espèces, équilibre à garder, erreurs permises pour gagner.
const arkLevels = <int, ({int species, bool balance, int errors})>{
  1: (species: 2, balance: false, errors: 4),
  2: (species: 3, balance: false, errors: 4),
  3: (species: 4, balance: false, errors: 3),
  4: (species: 5, balance: true, errors: 3),
  5: (species: 6, balance: true, errors: 2),
};

/// L'arche penche trop quand un côté porte plus de [arkTolerance] de plus que l'autre.
/// Le couple le plus lourd pèse 8 : en mettant toujours un couple du côté le plus léger,
/// on ne dépasse jamais 8, donc chaque partie a une solution.
const arkTolerance = 8;

/// Les espèces d'une partie, dans l'ordre des niveaux (les plus faciles à reconnaître d'abord).
List<Species> arkSpecies(int level) => Species.values.take(arkLevels[level]!.species).toList();

enum _Etat { home, door, moving, boarded }

class _Animal {
  _Animal(this.species, this.home);

  final Species species;

  /// Sa place dans le pré (fractions de l'aire de jeu).
  final Offset home;
  _Etat etat = _Etat.home;
  Offset? drag;

  /// Côté de l'arche une fois monté (-1 gauche, 1 droite), et sa place sur le pont.
  int side = 0;
  int slot = 0;
  double shake = 0;
}

class _ArkGameScreenState extends State<ArkGameScreen> with TickerProviderStateMixin {
  static const _id = 'arche';
  late int _level;
  List<_Animal> _animals = [];
  _Animal? _door;
  int _left = 0, _right = 0, _errors = 0, _pairs = 0;
  String? _hint;
  bool _playing = false, _ready = false, _ok = false;
  ({int level, bool record, int change})? _result;
  String? _pause;
  Size _area = Size.zero;
  late final AnimationController _wobble =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  GameInfo get info => games.firstWhere((g) => g.id == _id);
  ({int species, bool balance, int errors}) get _cfg => arkLevels[_level]!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
    _level = gameStats.levelFor(_id, _pause);
  }

  @override
  void dispose() {
    _wobble.dispose();
    super.dispose();
  }

  void _start() {
    _level = gameStats.levelFor(_id, _pause);
    final rnd = math.Random();
    final list = [for (final s in arkSpecies(_level)) ...[s, s]]..shuffle(rnd);
    // Le pré : 4 animaux par rangée, dans le haut de l'aire de jeu.
    _animals = [
      for (var i = 0; i < list.length; i++)
        _Animal(list[i], Offset(0.14 + (i % 4) * 0.24, 0.1 + (i ~/ 4) * 0.19)),
    ];
    _door = null;
    _left = _right = _errors = _pairs = 0;
    _hint = 'Choisis un animal et fais-le monter dans l\'arche.';
    _result = null;
    setState(() => _playing = true);
  }

  // ---------------------------------------------------------------- géométrie

  /// Écran large (paysage, projection sur une table ou un mur) : le pré à gauche, l'arche à droite.
  bool get _wide => _area.width > _area.height * 1.3;
  double get _s => math.min(92.0, (_wide ? _area.width / 2 : _area.width) / 5.2);
  Rect get _ark {
    final w = math.min(_area.width * (_wide ? 0.46 : 0.86), 520.0);
    final h = w * 0.36;
    final left = _wide ? _area.width * 0.52 : (_area.width - w) / 2;
    return Rect.fromLTWH(left, _area.height - h - 18, w, h);
  }

  Offset _homeOf(_Animal a) =>
      Offset(a.home.dx * _area.width * (_wide ? 0.5 : 1), a.home.dy * _area.height * (_wide ? 1.45 : 1) + _s / 2);
  Offset get _doorPos => Offset(_ark.center.dx, _ark.top - _s * 0.35);

  /// La place d'un animal monté sur le pont : de chaque côté, en partant du milieu.
  Offset _slotPos(int side, int slot) {
    final a = _ark;
    final col = slot % 4, row = slot ~/ 4;
    final pont = a.top + a.height * 0.42; // le haut de la coque
    return Offset(a.center.dx + side * a.width * (0.18 + col * 0.095),
        row == 0 ? pont - _s * 0.25 : pont + a.height * 0.2);
  }

  Offset _posOf(_Animal a) => switch (a.etat) {
        _Etat.home => a.drag ?? _homeOf(a),
        _Etat.door => _doorPos,
        _Etat.moving || _Etat.boarded => _slotPos(a.side, a.slot),
      };

  // ---------------------------------------------------------------- règles

  /// Un animal lâché au point [p] (null : touché, sans glisser).
  void _drop(_Animal a, Offset? p) {
    final onArk = p == null || _ark.inflate(_s * 0.4).contains(p);
    if (!onArk) {
      setState(() => a.drag = null);
      return;
    }
    final door = _door;
    if (door == null) {
      HapticFeedback.selectionClick();
      setState(() {
        a
          ..drag = null
          ..etat = _Etat.door;
        _door = a;
        _hint = 'Et son pareil ? Il faut deux ${a.species.pluriel}.';
      });
      return;
    }
    if (a.species != door.species) {
      _error(a, 'Pas celui-là : il cherche un autre ${door.species.nom}.');
      return;
    }
    // Le côté : celui où l'enfant a lâché le second animal ; sans équilibre, le plus léger.
    int side;
    if (!_cfg.balance) {
      side = _left <= _right ? -1 : 1;
    } else if (p == null) {
      setState(() {
        a.drag = null;
        _hint = 'Glisse-le à gauche ou à droite de l\'arche.';
      });
      return;
    } else {
      side = p.dx < _ark.center.dx ? -1 : 1;
    }
    final w = 2 * a.species.poids;
    final diff = (_left + (side < 0 ? w : 0)) - (_right + (side > 0 ? w : 0));
    if (_cfg.balance && diff.abs() > arkTolerance) {
      _wobble.forward(from: 0);
      _error(a, 'Oh ! L\'arche penche trop. Essaie de l\'autre côté.');
      return;
    }
    _board(door, a, side);
  }

  void _error(_Animal a, String hint) {
    HapticFeedback.lightImpact();
    setState(() {
      _errors++;
      a
        ..drag = null
        ..shake = 1;
      _hint = hint;
    });
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => a.shake = 0);
    });
  }

  void _board(_Animal x, _Animal y, int side) {
    HapticFeedback.mediumImpact();
    final count = _animals.where((b) => b.side == side && b.etat != _Etat.home && b.etat != _Etat.door).length;
    setState(() {
      for (final (i, b) in [x, y].indexed) {
        b
          ..drag = null
          ..side = side
          ..slot = count + i
          ..etat = _Etat.moving;
      }
      if (side < 0) {
        _left += 2 * x.species.poids;
      } else {
        _right += 2 * x.species.poids;
      }
      _pairs++;
      _door = null;
      _hint = _pairs == arkSpecies(_level).length ? null : 'Bravo ! Deux ${x.species.pluriel}. Au suivant !';
    });
    Future.delayed(const Duration(milliseconds: 480), () {
      if (!mounted) return;
      setState(() {
        x.etat = _Etat.boarded;
        y.etat = _Etat.boarded;
      });
      if (_pairs == arkSpecies(_level).length) Future.delayed(const Duration(milliseconds: 700), _finish);
    });
  }

  void _finish() {
    if (!mounted || !_playing) return;
    _ok = _errors <= _cfg.errors;
    if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
    final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _errors, lowerIsBetter: true, pause: _pause);
    setState(() {
      _playing = false;
      _result = r;
    });
  }

  // ---------------------------------------------------------------- écran

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final n = arkSpecies(_level).length;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GameHeader(info: info, level: _level),
            Expanded(
              child: r != null
                  ? GameEnd(
                      ok: _ok,
                      title: '$n couples dans l\'arche',
                      message: _ok
                          ? 'Bravo, tous les animaux sont montés deux par deux !\nDans la vraie vie : range tes jouets deux par deux, avec Papa ou Maman.'
                          : 'Tous les animaux sont montés, mais avec $_errors erreurs. Regarde bien qui attend à la porte !',
                      facts: [
                        GameFact('Couples montés', '$n / $n', good: true),
                        GameFact('Erreurs', '$_errors (au plus ${_cfg.errors})', good: _ok),
                        if (_cfg.balance) const GameFact('L\'arche', 'droite', good: true),
                      ],
                      level: _level,
                      game: _id,
                      record: r.record,
                      change: r.change,
                      onReplay: _start,
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : !_playing
                      ? _ArkIntro(onStart: _start, color: info.color, level: _level)
                      : Column(children: [
                          _ArkHud(pairs: _pairs, total: n, hint: _hint, color: info.color),
                          Expanded(child: LayoutBuilder(builder: (context, box) {
                            _area = box.biggest;
                            return _field();
                          })),
                        ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field() {
    final s = _s;
    return AnimatedBuilder(
      animation: _wobble,
      builder: (context, _) {
        final wob = math.sin(_wobble.value * math.pi * 4) * (1 - _wobble.value) * 0.06;
        final tilt = (_cfg.balance ? ((_right - _left) / arkTolerance) * 0.07 : 0.0) + wob;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _ArkPainter(
                  ark: _ark,
                  tilt: tilt,
                  balance: _cfg.balance,
                  boarded: [
                    for (final a in _animals)
                      if (a.etat == _Etat.boarded) (species: a.species, pos: _slotPos(a.side, a.slot), size: s * 0.56),
                  ],
                ),
              ),
            ),
            for (final a in _animals)
              if (a.etat != _Etat.boarded) _animalWidget(a, s),
          ],
        );
      },
    );
  }

  Widget _animalWidget(_Animal a, double s) {
    final p = _posOf(a);
    final small = a.etat == _Etat.moving;
    final size = small ? s * 0.56 : s;
    return AnimatedPositioned(
      key: ObjectKey(a),
      duration: a.drag != null ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      left: p.dx - size / 2 + a.shake * 10 * math.sin(a.shake * 20),
      top: p.dy - size / 2,
      width: size,
      height: size,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: a.etat == _Etat.home ? () => _drop(a, null) : null,
        onPanStart: a.etat == _Etat.home ? (_) => setState(() => a.drag = _homeOf(a)) : null,
        onPanUpdate: a.etat == _Etat.home ? (d) => setState(() => a.drag = (a.drag ?? _homeOf(a)) + d.delta) : null,
        onPanEnd: a.etat == _Etat.home ? (_) => _drop(a, a.drag) : null,
        child: Semantics(
          label: a.species.nom,
          button: true,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 200),
            scale: a.drag != null ? 1.12 : (a == _door ? 1.06 : 1),
            child: CustomPaint(painter: _AnimalPainter(a.species, glow: a == _door)),
          ),
        ),
      ),
    );
  }
}
