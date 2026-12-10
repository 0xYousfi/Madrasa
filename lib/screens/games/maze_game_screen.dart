import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/game_shapes.dart';
import '../../widgets/three_d.dart';
import 'game_common.dart';

part 'maze_game/dessins.dart';

/// Le labyrinthe en relief (docs/jeux/labyrinthe.md) : la datte glisse jusqu'à un mur ;
/// il faut prévoir ses mouvements pour la mener au panier. Logique et planification ;
/// on apprend aussi les directions (haut, bas, gauche, droite).
class MazeGameScreen extends StatefulWidget {
  const MazeGameScreen({super.key});

  @override
  State<MazeGameScreen> createState() => _MazeGameScreenState();
}

/// Niveaux : taille du plateau, nombre de coups minimal (de… à…), murs.
const _levels = <int, ({int n, int minMoves, int maxMoves, int walls})>{
  1: (n: 4, minMoves: 1, maxMoves: 2, walls: 3),
  2: (n: 5, minMoves: 2, maxMoves: 3, walls: 5),
  3: (n: 5, minMoves: 3, maxMoves: 4, walls: 7),
  4: (n: 6, minMoves: 4, maxMoves: 5, walls: 10),
  5: (n: 7, minMoves: 5, maxMoves: 7, walls: 14),
  6: (n: 7, minMoves: 6, maxMoves: 8, walls: 16),
  7: (n: 8, minMoves: 7, maxMoves: 9, walls: 20),
  8: (n: 8, minMoves: 8, maxMoves: 11, walls: 22),
  // Niveaux 9 à 12 : réglés par simulation du générateur (un plateau trouvé à chaque fois).
  9: (n: 8, minMoves: 9, maxMoves: 12, walls: 24),
  10: (n: 9, minMoves: 10, maxMoves: 13, walls: 28),
  11: (n: 9, minMoves: 11, maxMoves: 15, walls: 30),
  12: (n: 10, minMoves: 12, maxMoves: 16, walls: 36),
};

const _boards = 3;

enum Dir { haut, bas, gauche, droite }

extension on Dir {
  (int, int) get d => switch (this) {
        Dir.haut => (0, -1),
        Dir.bas => (0, 1),
        Dir.gauche => (-1, 0),
        Dir.droite => (1, 0),
      };
  IconData get icon => switch (this) {
        Dir.haut => Icons.arrow_upward_rounded,
        Dir.bas => Icons.arrow_downward_rounded,
        Dir.gauche => Icons.arrow_back_rounded,
        Dir.droite => Icons.arrow_forward_rounded,
      };
}

/// Un plateau : des blocs (cases pleines), un départ, un panier.
class Board {
  Board(this.n, this.blocks, this.start, this.goal);

  final int n;
  final Set<(int, int)> blocks;
  final (int, int) start;
  final (int, int) goal;

  bool free((int, int) c) => c.$1 >= 0 && c.$2 >= 0 && c.$1 < n && c.$2 < n && !blocks.contains(c);

  /// La datte glisse jusqu'au mur (ou au bord). Elle tombe dans le panier si elle passe dessus.
  ({(int, int) end, List<(int, int)> path, bool goal}) slide((int, int) from, Dir dir) {
    final (dx, dy) = dir.d;
    var c = from;
    final path = <(int, int)>[from];
    while (true) {
      final nxt = (c.$1 + dx, c.$2 + dy);
      if (!free(nxt)) break;
      c = nxt;
      path.add(c);
      if (c == goal) return (end: c, path: path, goal: true);
    }
    return (end: c, path: path, goal: false);
  }

  /// Le plus petit nombre de coups pour arriver au panier (null : impossible).
  int? minMoves() {
    final seen = <(int, int)>{start};
    final q = Queue<((int, int), int)>()..add((start, 0));
    while (q.isNotEmpty) {
      final (c, k) = q.removeFirst();
      for (final d in Dir.values) {
        final s = slide(c, d);
        if (s.goal) return k + 1;
        if (seen.add(s.end)) q.add((s.end, k + 1));
      }
    }
    return null;
  }

  /// Un plateau au hasard, avec une solution de la bonne longueur.
  static Board generate(math.Random rnd, ({int n, int minMoves, int maxMoves, int walls}) cfg) {
    for (var attempt = 0; attempt < 4000; attempt++) {
      final n = cfg.n;
      final blocks = <(int, int)>{};
      while (blocks.length < cfg.walls) {
        blocks.add((rnd.nextInt(n), rnd.nextInt(n)));
      }
      final start = (rnd.nextInt(n), rnd.nextInt(n));
      final goal = (rnd.nextInt(n), rnd.nextInt(n));
      if (blocks.contains(start) || blocks.contains(goal) || start == goal) continue;
      final b = Board(n, blocks, start, goal);
      final m = b.minMoves();
      if (m != null && m >= cfg.minMoves && m <= cfg.maxMoves) return b;
    }
    // Secours : un plateau vide, panier dans le coin opposé.
    return Board(cfg.n, {}, (0, 0), (cfg.n - 1, cfg.n - 1));
  }
}

class _MazeGameScreenState extends State<MazeGameScreen> with SingleTickerProviderStateMixin {
  static const _id = 'labyrinthe';
  late int _level;
  int _index = 0;
  int _good = 0;
  late Board _board;
  late int _best;
  (int, int) _pos = (0, 0);
  int _moves = 0;
  bool _won = false;
  List<(int, int)> _path = [];
  Dir? _tilt;
  late final AnimationController _anim = AnimationController(vsync: this)..addListener(() => setState(() {}));
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  String? _pause;
  final _rnd = math.Random();

  GameInfo get info => games.firstWhere((g) => g.id == _id);

  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    // La pause-jeu du chemin fixe le niveau : on prépare la partie une fois qu'on la connaît.
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
    _level = gameStats.levelFor(_id, _pause);
    _newBoard();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _newBoard() {
    _board = Board.generate(_rnd, _levels[_level]!);
    _best = _board.minMoves() ?? 1;
    _restart();
  }

  void _restart() {
    _pos = _board.start;
    _moves = 0;
    _won = false;
    _path = [];
    _tilt = null;
    _anim.value = 0;
  }

  void _move(Dir d) {
    if (_won || _anim.isAnimating) return;
    final s = _board.slide(_pos, d);
    if (s.path.length < 2) {
      HapticFeedback.selectionClick();
      return;
    }
    setState(() {
      _moves++;
      _path = s.path;
      _tilt = d;
    });
    _anim
      ..duration = Duration(milliseconds: 140 * (s.path.length - 1) + 120)
      ..forward(from: 0).whenComplete(() {
        if (!mounted) return;
        setState(() {
          _pos = s.end;
          _path = [];
          _tilt = null;
          if (s.goal) {
            _won = true;
            // Plateau réussi si l'enfant a trouvé un chemin proche du plus court.
            if (_moves <= _best + 2) _good++;
            HapticFeedback.mediumImpact();
          }
        });
      });
  }

  void _next() {
    if (_index + 1 >= _boards) {
      _ok = _good >= 2;
      if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
      final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _good, pause: _pause);
      setState(() => _result = r);
      return;
    }
    setState(() {
      _index++;
      _newBoard();
    });
  }

  void _replay() => setState(() {
        _level = gameStats.levelFor(_id, _pause);
        _index = 0;
        _good = 0;
        _result = null;
        _newBoard();
      });

  /// Position actuelle de la datte (pendant la glissade, entre deux cases).
  Offset get _datePos {
    if (_path.length < 2) return Offset(_pos.$1.toDouble(), _pos.$2.toDouble());
    final f = Curves.easeIn.transform(_anim.value) * (_path.length - 1);
    final i = f.floor().clamp(0, _path.length - 2);
    final k = f - i;
    final a = _path[i], b = _path[i + 1];
    return Offset(a.$1 + (b.$1 - a.$1) * k, a.$2 + (b.$2 - a.$2) * k);
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GameHeader(info: info, level: _level),
            Expanded(
              child: r != null
                  ? GameEnd(
                      ok: _ok,
                      title: '$_good labyrinthes bien menés sur $_boards',
                      facts: [
                        GameFact('Labyrinthes réussis', '$_good / $_boards', good: _ok),
                        const GameFact('Pour gagner', '2 labyrinthes en peu de coups'),
                      ],
                      level: _level,
                      game: _id,
                      message: _ok
                          ? 'Bravo ! Tu as bien prévu le chemin de la datte.'
                          : 'Avant de glisser, regarde où la datte va s\'arrêter.',
                      record: r.record,
                      change: r.change,
                      onReplay: _replay,
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : Column(
                      children: [
                        Text('Labyrinthe ${_index + 1} sur $_boards · coups : $_moves (objectif : ${_best + 2} au plus)',
                            style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.muted)),
                        Text('Mène la datte au panier !', style: titleStyle(22, color: info.color)),
                        Text('Elle glisse jusqu\'au mur.', style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                        Expanded(
                          child: GestureDetector(
                            onPanEnd: (d) {
                              final v = d.velocity.pixelsPerSecond;
                              if (v.distance < 120) return;
                              _move(v.dx.abs() > v.dy.abs()
                                  ? (v.dx > 0 ? Dir.droite : Dir.gauche)
                                  : (v.dy > 0 ? Dir.bas : Dir.haut));
                            },
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _BoardPainter(_board, _datePos, _tilt, _anim.value, _won),
                            ),
                          ),
                        ),
                        if (_won)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(_moves <= _best
                                      ? 'Parfait, en $_moves coups !'
                                      : (_moves <= _best + 2
                                          ? 'Réussi, en $_moves coups !'
                                          : 'Arrivée, mais en trop de coups : ce labyrinthe ne compte pas.'),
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
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                            child: Row(
                              children: [
                                for (final d in [Dir.gauche, Dir.haut, Dir.bas, Dir.droite])
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: FilledButton(
                                        onPressed: () => _move(d),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: info.color,
                                          side: BorderSide(color: info.color, width: 2),
                                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(d.icon, size: 26),
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(d.name, style: bodyStyle(12, weight: FontWeight.w800, color: info.color)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                IconButton(
                                  tooltip: 'Recommencer',
                                  onPressed: () => setState(_restart),
                                  icon: Icon(Icons.replay_rounded, color: info.color, size: 30),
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
