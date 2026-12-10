import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/game_shapes.dart';
import 'game_common.dart';

/// Les paires (docs/jeux/paires.md) : la mémoire de travail.
class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

/// Niveaux : nombre de paires, colonnes, essais maximum pour réussir, couleurs proches.
const memoryLevels = <int, ({int pairs, int cols, int maxTries, bool close})>{
  1: (pairs: 3, cols: 3, maxTries: 6, close: false),
  2: (pairs: 4, cols: 4, maxTries: 8, close: false),
  3: (pairs: 6, cols: 4, maxTries: 11, close: false),
  4: (pairs: 8, cols: 4, maxTries: 15, close: false),
  5: (pairs: 8, cols: 4, maxTries: 16, close: true),
  6: (pairs: 10, cols: 4, maxTries: 19, close: false),
  7: (pairs: 10, cols: 4, maxTries: 20, close: true),
  8: (pairs: 12, cols: 4, maxTries: 24, close: true),
  // Niveaux 9 à 12 (niveaux 6 à 10 du chemin) : la même grille, avec moins d'essais.
  9: (pairs: 12, cols: 4, maxTries: 22, close: true),
  10: (pairs: 12, cols: 4, maxTries: 21, close: true),
  11: (pairs: 12, cols: 4, maxTries: 20, close: true),
  12: (pairs: 12, cols: 4, maxTries: 19, close: true),
};

const _colors = [
  Color(0xFFE8705F), Color(0xFF4C7BD0), Color(0xFF3FA36B), Color(0xFFF5A524),
  Color(0xFF8E6CC9), Color(0xFF0F6B63), Color(0xFFC0504D), Color(0xFF5B8DB8),
];

/// Couleurs proches (niveaux 5, 7 et suivants) : il faut bien regarder.
const _closeColors = [Color(0xFF3FA36B), Color(0xFF2E8B57), Color(0xFF4C7BD0), Color(0xFF3A66B8)];

/// Le dessin de chaque paire : (rang de la forme, rang de la couleur), tous différents.
/// Mode normal : 8 formes × 8 couleurs ; la couleur glisse d'un cran à chaque tour des
/// formes (paire 8 : forme 0, couleur 1), donc jusqu'à 64 paires sans doublon.
/// Couleurs proches : 4 formes × 4 couleurs, jusqu'à 16 paires.
List<({int shape, int color})> memoryDesigns(int pairs, {required bool close}) {
  final n = close ? 4 : GameShape.values.length;
  final colors = close ? _closeColors.length : _colors.length;
  assert(pairs <= n * colors);
  return [for (var p = 0; p < pairs; p++) (shape: p % n, color: (p + p ~/ n) % colors)];
}

class _Card {
  _Card(this.shape, this.color, this.pair);

  final GameShape shape;
  final Color color;
  final int pair;
  bool open = false;
  bool found = false;
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  static const _info = 'paires';
  late int _level;
  late List<_Card> _cards;
  final List<int> _shown = [];
  int _tries = 0;
  bool _busy = false;

  /// La partie est finie (la fin s'affiche 700 ms plus tard) : plus aucune carte ne se retourne,
  /// pour ne pas compter la partie deux fois.
  bool _over = false;
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  Timer? _flipBack;

  GameInfo get info => games.firstWhere((g) => g.id == _info);

  /// Pause-jeu du chemin qui a ouvert ce jeu (null : depuis la salle de jeux).
  String? _pause;

  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    // La pause-jeu du chemin fixe le niveau : on prépare la partie une fois qu'on la connaît.
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
    _deal();
  }

  @override
  void dispose() {
    _flipBack?.cancel();
    super.dispose();
  }

  void _start() => setState(_deal);

  /// Une nouvelle partie, au niveau actuel de l'enfant.
  void _deal() {
    _level = gameStats.levelFor(_info, _pause);
    final cfg = memoryLevels[_level]!;
    final rnd = math.Random();
    final pairs = <_Card>[];
    final shapes = [...GameShape.values]..shuffle(rnd);
    final designs = memoryDesigns(cfg.pairs, close: cfg.close);
    for (var p = 0; p < cfg.pairs; p++) {
      final shape = shapes[designs[p].shape];
      final color = (cfg.close ? _closeColors : _colors)[designs[p].color];
      pairs
        ..add(_Card(shape, color, p))
        ..add(_Card(shape, color, p));
    }
    pairs.shuffle(rnd);
    _flipBack?.cancel();
    _cards = pairs;
    _shown.clear();
    _tries = 0;
    _busy = false;
    _over = false;
    _result = null;
  }

  void _tap(int i) {
    final card = _cards[i];
    if (_over || _busy || card.open || card.found || _result != null) return;
    setState(() {
      card.open = true;
      _shown.add(i);
    });
    if (_shown.length < 2) return;
    _tries++;
    final a = _cards[_shown[0]];
    final b = _cards[_shown[1]];
    if (a.pair == b.pair) {
      setState(() {
        a.found = true;
        b.found = true;
        _shown.clear();
      });
      if (_cards.every((c) => c.found)) {
        _finish();
      } else if (_tries >= memoryLevels[_level]!.maxTries) {
        _finish(); // plus d'essais : la partie s'arrête
      }
    } else {
      _busy = true;
      _flipBack = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() {
          a.open = false;
          b.open = false;
          _shown.clear();
          _busy = false;
        });
        if (_tries >= memoryLevels[_level]!.maxTries) _finish(); // plus d'essais : la partie s'arrête
      });
    }
  }

  void _finish() {
    if (_over) return;
    _over = true;
    _flipBack?.cancel();
    final cfg = memoryLevels[_level]!;
    _ok = _cards.every((c) => c.found) && _tries <= cfg.maxTries;
    // Une pause-jeu ne compte que gagnée (progressStore.markPause).
    if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
    final r = gameStats.recordGame(_info, level: _level, ok: _ok, score: _tries, lowerIsBetter: true, pause: _pause);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _result = r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cfg = memoryLevels[_level]!;
    final r = _result;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GameHeader(info: info, level: _level),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Retrouve les cartes jumelles.', style: bodyStyle(15, weight: FontWeight.w700, color: AppColors.muted)),
            ),
            const SizedBox(height: 8),
            Text('Essais : $_tries sur ${cfg.maxTries}',
                style: titleStyle(18, color: _tries >= cfg.maxTries - 2 ? const Color(0xFFD9822B) : info.color)),
            Expanded(
              child: r != null
                  ? GameEnd(
                      ok: _ok,
                      title: _ok ? 'Toutes les paires trouvées !' : 'Plus d\'essais !',
                      message: _ok
                          ? 'Bravo, ta mémoire a bien travaillé.'
                          : 'Pour gagner, souviens-toi où sont les cartes déjà retournées : tu feras moins d\'essais.',
                      facts: [
                        GameFact('Tes essais', '$_tries', good: _ok),
                        GameFact('Pour gagner', '${memoryLevels[_level]!.maxTries} essais ou moins'),
                      ],
                      level: _level,
                      game: _info,
                      record: r.record,
                      change: r.change,
                      onReplay: _start,
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: cfg.cols / (_cards.length / cfg.cols).ceil(),
                          child: GridView.count(
                            crossAxisCount: cfg.cols,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [for (var i = 0; i < _cards.length; i++) _CardView(card: _cards[i], onTap: () => _tap(i))],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.card, required this.onTap});

  final _Card card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final open = card.open || card.found;
    return Semantics(
      button: true,
      label: open ? 'Carte ouverte' : 'Carte cachée',
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: open ? 1 : 0),
          duration: const Duration(milliseconds: 280),
          builder: (context, v, _) {
            final showFace = v > 0.5;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(math.pi * v),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(showFace ? math.pi : 0),
                child: AnimatedScale(
                  scale: card.found ? 1.06 : 1,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  child: Container(
                    decoration: BoxDecoration(
                      color: showFace ? Colors.white : const Color(0xFF5B3A9E),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: card.found ? AppColors.green : const Color(0xFFDCD3EE), width: card.found ? 4 : 2),
                    ),
                    child: showFace
                        ? CustomPaint(painter: ShapePainter(card.shape, card.color))
                        : const Center(child: Icon(Icons.star_rounded, color: Color(0xFFB9A5E0), size: 28)),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
