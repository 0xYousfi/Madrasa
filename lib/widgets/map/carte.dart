part of '../journey_map.dart';

// La carte animée : le chemin, l'avatar qui marche, la fête quand un univers est complet.

const _xPattern = [0.5, 0.27, 0.5, 0.73];
const _spacing = 124.0;

/// La hauteur d'un passage de chapitre (l'arc de jardin et son panneau).
const _bannerHeight = 176.0;

// La barre du haut et la pilule du bas flottent sur le jardin : on garde de la place.
const _topPad = 130.0;
const _bottomPad = 120.0;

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
    // Les arcs et les arrêts, dans l'ordre du chemin : le chemin passe sous chaque arc.
    final stopNode = <int>[];
    final nodeYs = <double>[];
    final portalNode = <int, int>{};
    {
      var k = 0;
      for (var i = 0; i < sections.length; i++) {
        if (bannerYs[i] != null) {
          portalNode[i] = nodeYs.length;
          nodeYs.add(bannerYs[i]!);
        }
        for (var j = 0; j < sections[i].stops.length; j++) {
          stopNode.add(nodeYs.length);
          nodeYs.add(stopYs[k++]);
        }
      }
    }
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
      final nodes = <Offset>[];
      {
        var k = 0;
        for (var n = 0; n < nodeYs.length; n++) {
          final isStop = k < stopNode.length && stopNode[k] == n;
          nodes.add(isStop ? centers[k++] : Offset(width / 2, height - nodeYs[n]));
        }
      }
      // Un morceau est parcouru quand l'arrêt qui le suit est atteint.
      final walkedNodes = <bool>[];
      {
        var k = 0;
        for (var n = 0; n < nodes.length; n++) {
          while (k < stopNode.length && stopNode[k] < n) {
            k++;
          }
          final reached = k < stops.length &&
              (stops[k].state == StopState.done || stops[k].state == StopState.current || stops[k].state == StopState.open);
          walkedNodes.add(n == 0 ? false : reached);
        }
      }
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
                    // Le jardin : collines, arbres, fleurs près des étapes faites.
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _JardinPainter(
                            centers: centers,
                            states: [for (final s in stops) s.state],
                            phase: skyPhase(),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PathPainter(
                          nodes: nodes,
                          reached: walkedNodes,
                          night: skyPhase() == SkyPhase.nuit,
                          walkFrom: walking ? stopNode[walkFrom] : -1,
                          walkTo: walking ? stopNode[walkTo] : -1,
                          walk: _move,
                        ),
                      ),
                    ),
                    for (final e in portalNode.entries)
                      ...this._portail(sections[e.key], nodes[e.value], width),
                    for (var i = 0; i < stops.length; i++)
                      ...this._stop(stops[i], i, centers[i], width, popping: walking && i == walkTo),
                    ...this._critters(stops, centers, width),
                    if (widget.avatarId != null && home >= 0)
                      this._avatar(centers, home, walking ? _route(nodes.sublist(stopNode[walkFrom], stopNode[walkTo] + 1)) : null,
                          lift: stops[home].state == StopState.current ? 46.0 : 35.0),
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
}
