import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/curriculum.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import 'avatar.dart';
import 'sky.dart';

/// Un arrêt sur la carte.
class MapStop {
  const MapStop({
    required this.step,
    required this.state,
    required this.color,
    required this.onTap,
    this.hint,
  });

  final PathStep step;
  final StopState state;
  final Color color;
  final VoidCallback onTap;

  /// Le petit texte sous le titre, s'il faut autre chose que « Commencer », « Terminé »…
  final String? hint;
}

/// Une étape ouverte depuis la bibliothèque, pour la **revoir** : rien ne change sur le chemin,
/// et l'enfant revient à la bibliothèque à la fin. Passée en argument de la route.
class Review {
  const Review(this.id);

  final String id;
}

/// Un groupe d'arrêts précédé d'une bannière (un niveau). Sans titre : pas de bannière.
class MapSection {
  const MapSection({
    required this.stops,
    this.title,
    this.subtitle,
    this.icon,
    this.note,
    this.locked = false,
    this.teaser = false,
  });

  final List<MapStop> stops;
  final String? title;
  final String? subtitle;
  final IconData? icon;

  /// Message sous la bannière (ex. « Feu vert de papa ou maman nécessaire »).
  final String? note;
  final bool locked;

  /// Aperçu du niveau suivant, caché dans les nuages : son nom, sans ses étapes.
  final bool teaser;
}

/// Après une étape terminée : retour à « Mon chemin » (l'accueil), où l'avatar
/// marche jusqu'à l'étape suivante. Les écrans ouverts entre-temps sont refermés.
void backToPath(BuildContext context) => backToPathWith(Navigator.of(context));

/// Comme [backToPath], avec un navigateur gardé avant une attente.
void backToPathWith(NavigatorState nav) {
  if (!nav.mounted) return;
  var found = false;
  nav.popUntil((route) {
    if (route.settings.name == '/carte') found = true;
    return found || route.isFirst;
  });
  if (!found) nav.pushNamed('/carte');
}

/// Ouvre une étape selon son état : leçon, jeu ou défi.
///
/// Depuis la bibliothèque ([review]) : une étape terminée s'ouvre pour la revoir ; l'étape
/// où en est l'enfant l'attend sur son chemin (on n'avance que sur le chemin).
void openStop(BuildContext context, PathStep step, StopState state,
    {String lockedMessage = 'Termine d\'abord l\'étape précédente pour ouvrir celle-ci.', bool review = false}) {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  if (review && (state == StopState.current || state == StopState.open)) {
    say('Cette étape t\'attend sur ton chemin : on y va !');
    backToPath(context);
    return;
  }
  if (review && state == StopState.done) {
    final nav = Navigator.of(context);
    if (step.lessonId != null) {
      nav.pushNamed('/lecon', arguments: Review(step.lessonId!));
    } else if (step.isPause) {
      nav.pushNamed('/jeux/${step.game}');   // sans pause-jeu : la partie ne compte pas sur le chemin
    } else if (step.game == 'ablutions') {
      nav.pushNamed('/jeu', arguments: const Review('ablutions'));
    } else if (step.challengeLevel != null) {
      say('Le défi se revoit sur ton chemin.');
    }
    return;
  }
  switch (state) {
    case StopState.soon:
      say('Cette étape arrive bientôt.');
    case StopState.locked:
      say(lockedMessage);
    case StopState.done:
    case StopState.current:
    case StopState.open:
      if (step.lessonId != null) {
        Navigator.of(context).pushNamed('/lecon', arguments: step.lessonId);
      } else if (step.isPause) {
        Navigator.of(context).pushNamed('/jeux/${step.game}', arguments: step.pause);
      } else if (step.game == 'ablutions') {
        Navigator.of(context).pushNamed('/jeu');
      } else if (step.challengeLevel != null) {
        Navigator.of(context).pushNamed('/defi', arguments: step.challengeLevel);
      }
  }
}

const _xPattern = [0.5, 0.27, 0.5, 0.73];
const _spacing = 124.0;
const _bannerHeight = 112.0;
const _topPad = 40.0;
const _bottomPad = 48.0;

/// La carte : un chemin sinueux de bas en haut. Elle s'ouvre sur l'étape en cours.
///
/// Animations (toutes dessinées dans le code, aucun fichier à télécharger) :
/// - l'étape en cours respire (un halo doux) ;
/// - après une leçon, l'avatar de l'enfant marche jusqu'à l'étape suivante,
///   le chemin se colore derrière lui, puis le nouveau rond rebondit ;
/// - des nuages glissent et un oiseau passe de temps en temps ;
/// - quand un univers est terminé, des feuilles tombent.
///
/// Pour la batterie : une seule horloge pour le décor, arrêtée après 40 s sans
/// toucher l'écran et quand la carte est cachée ; le décor a la taille de l'écran,
/// pas celle de la carte. Rien ne bouge si « réduire les animations » est activé.
class JourneyMap extends StatefulWidget {
  const JourneyMap({
    super.key,
    required this.sections,
    required this.walkedColor,
    this.avatarId,
  });

  final List<MapSection> sections;
  final Color walkedColor;

  /// Le dessin de l'enfant, posé sur son étape (null : pas d'avatar).
  final String? avatarId;

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

const _ambientSeconds = skySeconds;
const _idleAfter = Duration(seconds: 40);
const _avatarSize = 40.0;

class _JourneyMapState extends State<JourneyMap> with TickerProviderStateMixin {
  final _controller = ScrollController();
  bool _focused = false;

  /// Le décor (nuages, oiseau, halo) : tourne en boucle tant que l'enfant joue.
  late final AnimationController _ambient = AnimationController(
      vsync: this, duration: Duration(milliseconds: (_ambientSeconds * 1000).round()));

  /// La marche de l'avatar vers l'étape suivante, puis le rebond du nouveau rond.
  late final AnimationController _move =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200), value: 1)
        ..addStatusListener(_onMoveStatus);

  /// L'arc-en-ciel (ou l'étoile filante la nuit) après une leçon.
  late final AnimationController _reward =
      AnimationController(vsync: this, duration: const Duration(seconds: 7));

  /// La pluie de feuilles d'un univers terminé.
  late final AnimationController _party =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))
        ..addStatusListener(_onPartyStatus);

  Timer? _idle;
  bool _reduced = false;
  bool _started = false;

  // La carte telle que l'enfant l'a vue la dernière fois.
  bool _seen = false;
  String? _seenAvatar;
  String? _seenCurrent;
  Set<String> _seenUniverses = const {};

  // Ce qu'il reste à jouer.
  bool _pending = false;
  String? _walkFrom;
  String? _walkTo;

  /// L'étape d'où part la marche (gardée pour choisir la récompense).
  String? _rewardFrom;
  String? _partyUniverse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.of(context).disableAnimations;
    if (_reduced) {
      _idle?.cancel();
      _ambient.stop();
    } else if (!_started) {
      _started = true;
      _wake();
    }
  }

  @override
  void dispose() {
    _idle?.cancel();
    _ambient.dispose();
    _move.dispose();
    _reward.dispose();
    _party.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// L'enfant touche l'écran : le décor reprend, pour 40 secondes.
  void _wake() {
    if (_reduced) return;
    if (!_ambient.isAnimating) _ambient.repeat();
    _idle?.cancel();
    _idle = Timer(_idleAfter, () {
      if (mounted) _ambient.stop();
    });
  }

  void _onMoveStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() {
      _walkFrom = null;
      _walkTo = null;
    });
    if (_partyUniverse != null) _party.forward(from: 0);
  }

  void _onPartyStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _partyUniverse = null);
    }
  }

  /// Les univers dont toutes les étapes de la carte sont terminées.
  static Set<String> _completeUniverses(List<MapStop> stops) {
    final count = <String, int>{};
    final done = <String, int>{};
    for (final s in stops) {
      final u = s.step.universe;
      if (u == null) continue;
      count[u] = (count[u] ?? 0) + 1;
      if (s.state == StopState.done) done[u] = (done[u] ?? 0) + 1;
    }
    return {
      for (final e in count.entries)
        if (e.value >= 2 && done[e.key] == e.value) e.key,
    };
  }

  /// Compare la carte à celle que l'enfant a vue, et prépare les animations.
  void _noticeChanges(List<MapStop> stops, int focusIndex) {
    final current = focusIndex >= 0 ? stops[focusIndex].step.key : null;
    final complete = _completeUniverses(stops);
    if (!_seen || widget.avatarId != _seenAvatar) {
      // Première fois, ou un autre enfant : pas d'animation.
      _seen = true;
      _seenAvatar = widget.avatarId;
      _seenCurrent = current;
      _seenUniverses = complete;
      return;
    }
    final newUniverses = complete.difference(_seenUniverses);
    if (current != _seenCurrent && current != null && !_reduced) {
      final from = stops.indexWhere((s) => s.step.key == _seenCurrent);
      if (from >= 0 && focusIndex == from + 1 && stops[from].state == StopState.done) {
        _walkFrom = _seenCurrent;
        _rewardFrom = _seenCurrent;
        _walkTo = current;
        _pending = true;
        // Remettre la marche au départ après ce dessin (pas pendant la construction).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _walkTo != null && !_move.isAnimating) _move.value = 0;
        });
      }
    }
    if (newUniverses.isNotEmpty && !_reduced) {
      _partyUniverse = newUniverses.first;
      _pending = true;
    }
    _seenCurrent = current;
    _seenUniverses = complete;
  }

  /// Lance les animations préparées, une fois la carte de nouveau visible
  /// (après le retour de la leçon).
  void _playPending(List<double> stopYs, List<MapStop> stops, double viewportHeight) {
    if (!_pending || !TickerMode.of(context)) return;
    _pending = false;
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      _wake();
      final to = stops.indexWhere((s) => s.step.key == _walkTo);
      if (_walkTo != null && to >= 0) {
        if (_controller.hasClients) {
          final target = (stopYs[to] - viewportHeight / 2)
              .clamp(0.0, _controller.position.maxScrollExtent);
          _controller.animateTo(target,
              duration: const Duration(milliseconds: 900), curve: Curves.easeInOut);
        }
        _move.forward(from: 0);
        // L'arc-en-ciel récompense une leçon, ou une pause-jeu gagnée ; une pause-jeu jouée
        // sans gagner fait seulement avancer l'avatar (sans reproche).
        PathStep? fromStep;
        for (final s in stops) {
          if (s.step.key == _rewardFrom) fromStep = s.step;
        }
        if (fromStep == null || !fromStep.isPause || progressStore.pauseWon(fromStep.pause!)) {
          _reward.forward(from: 0);
        }
      } else if (_partyUniverse != null) {
        _party.forward(from: 0);
      }
    });
  }

  /// Avancement de la marche (0 à 1) et du rebond (0 à 1).
  double get _walkT => const Interval(0.0, 0.7, curve: Curves.easeInOut).transform(_move.value);
  double get _popT => const Interval(0.7, 1.0).transform(_move.value);

  @override
  Widget build(BuildContext context) {
    final sections = widget.sections;
    // Hauteur totale et position de chaque élément (de bas en haut).
    var cursor = _bottomPad;
    final bannerYs = <double?>[];
    final stopYs = <double>[];
    final stops = <MapStop>[];
    for (final s in sections) {
      if (s.title != null) {
        bannerYs.add(cursor + _bannerHeight / 2);
        cursor += _bannerHeight;
      } else {
        bannerYs.add(null);
      }
      for (final stop in s.stops) {
        stopYs.add(cursor + _spacing / 2);
        stops.add(stop);
        cursor += _spacing;
      }
    }
    final height = cursor + _topPad;
    final focusIndex = stops.indexWhere((s) => s.state == StopState.current);
    _noticeChanges(stops, focusIndex);

    return LayoutBuilder(builder: (context, viewport) {
      if (!_focused && focusIndex > 0) {
        _focused = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_controller.hasClients) return;
          final target = (stopYs[focusIndex] - viewport.maxHeight / 2)
              .clamp(0.0, _controller.position.maxScrollExtent);
          _controller.jumpTo(target);
        });
      }
      _playPending(stopYs, stops, viewport.maxHeight);
      final width = viewport.maxWidth;
      final centers = [
        for (var i = 0; i < stops.length; i++)
          Offset(width * _xPattern[i % _xPattern.length], height - stopYs[i]),
      ];
      final walkFrom = _walkFrom == null ? -1 : stops.indexWhere((s) => s.step.key == _walkFrom);
      final walkTo = _walkTo == null ? -1 : stops.indexWhere((s) => s.step.key == _walkTo);
      final walking = walkFrom >= 0 && walkTo == walkFrom + 1;
      // L'avatar se pose sur l'étape en cours, sinon sur la dernière terminée.
      final home = focusIndex >= 0 ? focusIndex : stops.lastIndexWhere((s) => s.state == StopState.done);

      return Listener(
        onPointerDown: (_) => _wake(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Le ciel : à la taille de l'écran, redessiné seul.
            RepaintBoundary(
              child: CustomPaint(
                  painter: SkyPainter(ambient: _ambient, scroll: _controller, reward: _reward)),
            ),
            SingleChildScrollView(
              controller: _controller,
              reverse: true,
              child: SizedBox(
                height: height,
                width: width,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PathPainter(
                          centers: centers,
                          states: [for (final s in stops) s.state],
                          trail: const Color(0x22000000),
                          walked: widget.walkedColor,
                          walkIndex: walking ? walkFrom : -1,
                          walk: _move,
                        ),
                      ),
                    ),
                    for (var i = 0; i < sections.length; i++)
                      if (bannerYs[i] != null)
                        Positioned(
                          left: 20,
                          right: 20,
                          top: height - bannerYs[i]! - (_bannerHeight - 16) / 2,
                          height: _bannerHeight - 16,
                          child: _Banner(section: sections[i]),
                        ),
                    for (var i = 0; i < stops.length; i++)
                      ..._stop(stops[i], i, centers[i], width, popping: walking && i == walkTo),
                    ..._critters(stops, centers, width),
                    if (widget.avatarId != null && home >= 0)
                      _avatar(centers, home, walking ? walkFrom : -1),
                  ],
                ),
              ),
            ),
            // La pluie de feuilles et le bravo, par-dessus, sans bloquer les doigts.
            if (_partyUniverse != null)
              IgnorePointer(
                child: RepaintBoundary(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(painter: _LeavesPainter(_party)),
                      _PartyBanner(animation: _party, universe: _partyUniverse!),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  /// Deux papillons (des lucioles la nuit) près des dernières étapes finies.
  List<Widget> _critters(List<MapStop> stops, List<Offset> centers, double width) {
    if (_reduced) return const [];
    final done = [
      for (var i = stops.length - 1; i >= 0; i--)
        if (stops[i].state == StopState.done) i,
    ].take(2);
    return [
      for (final i in done)
        Positioned(
          left: (centers[i].dx < width / 2 ? centers[i].dx + 30 : centers[i].dx - 100)
              .clamp(0.0, width - 70),
          top: centers[i].dy - 70,
          width: 70,
          height: 60,
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: CritterPainter(ambient: _ambient, color: stops[i].color, seed: i),
              ),
            ),
          ),
        ),
    ];
  }

  /// L'avatar, au-dessus de son étape ; pendant la marche, il suit le chemin en sautillant.
  Widget _avatar(List<Offset> centers, int home, int walkFrom) {
    return AnimatedBuilder(
      animation: _move,
      builder: (context, child) {
        var c = centers[home];
        var hop = 0.0;
        if (walkFrom >= 0) {
          final t = _walkT;
          final metric = _segment(centers[walkFrom], centers[walkFrom + 1]).computeMetrics().first;
          c = metric.getTangentForOffset(metric.length * t)?.position ?? c;
          hop = (math.sin(t * math.pi * 6)).abs() * 8;
        }
        return Positioned(
          left: c.dx - _avatarSize / 2,
          top: c.dy - 37 - _avatarSize - 4 - hop,
          width: _avatarSize,
          height: _avatarSize,
          child: child!,
        );
      },
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3))],
            ),
            child: Avatar(id: widget.avatarId!, size: _avatarSize),
          ),
        ),
      ),
    );
  }

  List<Widget> _stop(MapStop stop, int i, Offset c, double width, {bool popping = false}) {
    final current = stop.state == StopState.current;
    final big = current || stop.step.isChallenge;
    final size = big ? 74.0 : 58.0;
    final labelOnRight = c.dx <= width / 2;
    const labelWidth = 150.0;
    final labelLeft = labelOnRight ? c.dx + size / 2 + 10 : c.dx - size / 2 - 10 - labelWidth;
    Widget button = _StopButton(stop: stop, size: size);
    if (popping) {
      // Le nouveau rond apparaît avec un petit rebond, une fois le chemin tracé.
      button = AnimatedBuilder(
        animation: _move,
        builder: (context, child) {
          final p = _popT;
          final scale = _move.value < 0.7 ? 0.6 : 0.6 + 0.4 * Curves.elasticOut.transform(p);
          return Transform.scale(scale: scale, child: child);
        },
        child: button,
      );
    }
    const halo = 28.0;
    return [
      if (current)
        Positioned(
          left: c.dx - size / 2 - halo,
          top: c.dy - size / 2 - halo,
          width: size + 2 * halo,
          height: size + 2 * halo,
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _HaloPainter(_ambient, reduced: _reduced)),
            ),
          ),
        ),
      Positioned(
        left: c.dx - size / 2,
        top: c.dy - size / 2,
        child: button,
      ),
      Positioned(
        left: labelLeft.clamp(4.0, width - labelWidth - 4),
        top: c.dy - 22,
        width: labelWidth,
        child: ExcludeSemantics(child: _StopLabel(stop: stop, alignRight: !labelOnRight)),
      ),
    ];
  }
}

/// Le bravo d'un univers terminé.
class _PartyBanner extends StatelessWidget {
  const _PartyBanner({required this.animation, required this.universe});

  final Animation<double> animation;
  final String universe;

  @override
  Widget build(BuildContext context) {
    final u = universeById(universe);
    return Align(
      alignment: const Alignment(0, -0.75),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final v = animation.value;
          final opacity = v < 0.15 ? v / 0.15 : (v > 0.8 ? (1 - v) / 0.2 : 1.0);
          return Opacity(opacity: opacity.clamp(0.0, 1.0), child: child);
        },
        child: Semantics(
          liveRegion: true,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: u.fg, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(u.icon, color: u.fg, size: 26),
                const SizedBox(width: 10),
                Flexible(
                  child: Text('Bravo ! Tu as fini ${u.label}',
                      textAlign: TextAlign.center, style: titleStyle(17, color: u.fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.section});

  final MapSection section;

  @override
  Widget build(BuildContext context) {
    final locked = section.locked;
    return Semantics(
      header: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFF1F3F5) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: locked ? const Color(0xFFDDE1E7) : AppColors.line, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: locked ? const Color(0xFFDDE1E7) : AppColors.goodBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                  section.teaser
                      ? Icons.cloud_rounded
                      : (locked ? Icons.lock_outline_rounded : section.icon),
                  color: locked ? AppColors.muted : AppColors.green, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle(18, color: locked ? AppColors.muted : AppColors.ink)),
                  if (section.subtitle != null)
                    Text(section.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(13, color: AppColors.muted)),
                  if (section.note != null)
                    Text(section.note!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.sunInk)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopLabel extends StatelessWidget {
  const _StopLabel({required this.stop, required this.alignRight});

  final MapStop stop;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final state = stop.state;
    final hint = stop.hint ?? switch (state) {
      StopState.current => stop.step.isChallenge ? 'Relever le défi' : 'Commencer',
      StopState.soon => 'Bientôt',
      StopState.done when stop.step.isPause =>
        progressStore.pauseWon(stop.step.pause!) ? 'Gagné, une étoile !' : 'Joué · rejoue pour l\'étoile',
      StopState.done => 'Terminé',
      StopState.open => 'Ouvert',
      StopState.locked => null,
    };
    final muted = state == StopState.locked || state == StopState.soon;
    return Align(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: muted ? 0.6 : 0.95),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              stop.step.title,
              textAlign: alignRight ? TextAlign.right : TextAlign.left,
              style: bodyStyle(13,
                  weight: FontWeight.w800,
                  color: muted ? AppColors.muted : AppColors.ink,
                  height: 1.25),
            ),
            if (hint != null)
              Text(hint,
                  style: bodyStyle(12,
                      color: state == StopState.current ? AppColors.sunInk : AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({required this.stop, required this.size});

  final MapStop stop;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = stop.color;
    final challenge = stop.step.isChallenge;
    final pause = stop.step.isPause;
    final (Color fill, Color border, Color iconColor, IconData icon) = switch (stop.state) {
      // Une pause-jeu gagnée brille d'une étoile ; jouée sans gagner, on peut la rejouer.
      StopState.done when pause && progressStore.pauseWon(stop.step.pause!) => (
          AppColors.sun,
          Colors.white,
          AppColors.sunText,
          Icons.star_rounded
        ),
      StopState.done when pause => (
          AppColors.green,
          Colors.white,
          Colors.white,
          Icons.extension_rounded
        ),
      StopState.done => (
          AppColors.green,
          Colors.white,
          Colors.white,
          challenge ? Icons.emoji_events_rounded : Icons.check_rounded
        ),
      StopState.current => (
          AppColors.sun,
          Colors.white,
          AppColors.sunText,
          challenge ? Icons.emoji_events_rounded : (pause ? Icons.extension_rounded : Icons.play_arrow_rounded)
        ),
      StopState.open => (
          Colors.white,
          color,
          color,
          challenge ? Icons.emoji_events_outlined : (pause ? Icons.extension_rounded : Icons.play_arrow_rounded)
        ),
      StopState.locked => (
          Colors.white,
          color.withValues(alpha: 0.35),
          AppColors.muted,
          challenge ? Icons.emoji_events_outlined : Icons.lock_outline_rounded
        ),
      StopState.soon => (
          const Color(0xFFF4F5F7),
          const Color(0xFFCBD3DC),
          AppColors.muted,
          Icons.hourglass_empty_rounded
        ),
    };
    final status = switch (stop.state) {
      StopState.done => 'terminée',
      StopState.current => 'à commencer',
      StopState.open => 'ouverte',
      StopState.locked => 'verrouillée',
      StopState.soon => 'bientôt disponible',
    };
    return Semantics(
      button: true,
      label: '${stop.step.title}, $status',
      child: GestureDetector(
        onTap: stop.onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: border, width: stop.state == StopState.current ? 5 : 4),
            boxShadow: stop.state == StopState.current
                ? [BoxShadow(color: AppColors.sun.withValues(alpha: 0.45), spreadRadius: 6)]
                : null,
          ),
          child: Icon(icon, color: iconColor, size: size * 0.45),
        ),
      ),
    );
  }
}

/// Une courbe douce entre deux arrêts.
Path _segment(Offset a, Offset b) {
  final mid = (a.dy - b.dy) / 2;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..cubicTo(a.dx, a.dy - mid, b.dx, b.dy + mid, b.dx, b.dy);
}

/// Le chemin : une courbe entre chaque arrêt, colorée jusqu'à l'étape en cours.
/// Pendant la marche de l'avatar, le morceau parcouru se colore peu à peu.
class _PathPainter extends CustomPainter {
  _PathPainter({
    required this.centers,
    required this.states,
    required this.trail,
    required this.walked,
    required this.walkIndex,
    required this.walk,
  }) : super(repaint: walkIndex >= 0 ? walk : null);

  final List<Offset> centers;
  final List<StopState> states;
  final Color trail;
  final Color walked;

  /// Le morceau en train d'être parcouru (-1 : aucun).
  final int walkIndex;
  final Animation<double> walk;

  @override
  void paint(Canvas canvas, Size size) {
    // Un buisson à côté de chaque étape ; il fleurit quand l'étape est finie.
    final bush = Paint()..color = const Color(0xFF97C459).withValues(alpha: 0.5);
    final petal = Paint()..color = Colors.white;
    final heart = Paint()..color = AppColors.sun;
    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      final side = c.dx < size.width / 2 ? size.width - 30 : 30.0;
      final b = Offset(side, c.dy + 18);
      canvas.drawCircle(b, 12, bush);
      if (i.isOdd) canvas.drawCircle(b + const Offset(10, 6), 8, bush);
      if (states[i] != StopState.done) continue;
      final bloom = i == walkIndex
          ? Curves.easeOutBack.transform(const Interval(0.0, 0.5).transform(walk.value))
          : 1.0;
      if (bloom <= 0) continue;
      for (final f in const [Offset(-6, -6), Offset(7, -3), Offset(0, 6)]) {
        final o = b + f;
        for (var k = 0; k < 5; k++) {
          final a = k * 2 * math.pi / 5;
          canvas.drawCircle(o + Offset(math.cos(a), math.sin(a)) * 3.2 * bloom, 2.4 * bloom, petal);
        }
        canvas.drawCircle(o, 1.9 * bloom, heart);
      }
    }
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < centers.length - 1; i++) {
      final path = _segment(centers[i], centers[i + 1]);
      if (i == walkIndex) {
        canvas.drawPath(path, stroke(trail));
        final t = const Interval(0.0, 0.7, curve: Curves.easeInOut).transform(walk.value);
        if (t > 0) {
          final metric = path.computeMetrics().first;
          canvas.drawPath(metric.extractPath(0, metric.length * t), stroke(walked));
        }
      } else {
        canvas.drawPath(path, stroke(states[i] == StopState.done ? walked : trail));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) =>
      old.walked != walked ||
      old.trail != trail ||
      old.walkIndex != walkIndex ||
      !listEquals(old.centers, centers) ||
      !listEquals(old.states, states);
}

/// Le halo qui respire autour de l'étape en cours (une respiration toutes les 2 s).
class _HaloPainter extends CustomPainter {
  _HaloPainter(this.ambient, {required this.reduced}) : super(repaint: reduced ? null : ambient);

  final Animation<double> ambient;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2 - 28;
    final s = ambient.value * _ambientSeconds;
    final p = reduced ? 0.5 : (math.sin(s * math.pi) + 1) / 2;
    canvas.drawCircle(
      center,
      base + 6 + 16 * p,
      Paint()..color = AppColors.sun.withValues(alpha: 0.28 * (1 - p) + 0.06),
    );
  }

  @override
  bool shouldRepaint(covariant _HaloPainter old) => old.reduced != reduced;
}

/// Des feuilles (et quelques pétales) qui tombent en se balançant.
class _LeavesPainter extends CustomPainter {
  _LeavesPainter(this.party) : super(repaint: party);

  final Animation<double> party;

  static const _colors = [
    Color(0xFF3B8B4E),
    Color(0xFF6DAE4F),
    Color(0xFF97C459),
    Color(0xFF1F6F4A),
    AppColors.sun,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final v = party.value;
    if (v <= 0 || v >= 1) return;
    final fade = v > 0.85 ? (1 - v) / 0.15 : 1.0;
    for (var i = 0; i < 26; i++) {
      final x0 = ((i * 37 + 11) % 100) / 100 * size.width;
      final delay = (i % 6) * 0.06;
      final t = ((v - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final y = -20 + t * (size.height + 40);
      final x = x0 + math.sin(t * 6 + i) * 18;
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(t * 5 + i) * 0.9);
      canvas.drawPath(
        Path()
          ..moveTo(0, -8)
          ..quadraticBezierTo(7, 0, 0, 8)
          ..quadraticBezierTo(-7, 0, 0, -8),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LeavesPainter old) => false;
}
