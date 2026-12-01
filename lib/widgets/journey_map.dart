import 'package:flutter/material.dart';

import '../models/curriculum.dart';
import '../theme.dart';

/// Un arrêt sur la carte.
class MapStop {
  const MapStop({
    required this.step,
    required this.state,
    required this.color,
    required this.onTap,
  });

  final PathStep step;
  final StopState state;
  final Color color;
  final VoidCallback onTap;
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

/// Ouvre une étape selon son état : leçon, jeu ou défi.
void openStop(BuildContext context, PathStep step, StopState state,
    {String lockedMessage = 'Termine d\'abord l\'étape précédente pour ouvrir celle-ci.'}) {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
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
class JourneyMap extends StatefulWidget {
  const JourneyMap({super.key, required this.sections, required this.walkedColor});

  final List<MapSection> sections;
  final Color walkedColor;

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

class _JourneyMapState extends State<JourneyMap> {
  final _controller = ScrollController();
  bool _focused = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
      final width = viewport.maxWidth;
      final centers = [
        for (var i = 0; i < stops.length; i++)
          Offset(width * _xPattern[i % _xPattern.length], height - stopYs[i]),
      ];
      return SingleChildScrollView(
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
              for (var i = 0; i < stops.length; i++) ..._stop(stops[i], i, centers[i], width),
            ],
          ),
        ),
      );
    });
  }

  List<Widget> _stop(MapStop stop, int i, Offset c, double width) {
    final big = stop.state == StopState.current || stop.step.isChallenge;
    final size = big ? 74.0 : 58.0;
    final labelOnRight = c.dx <= width / 2;
    const labelWidth = 150.0;
    final labelLeft = labelOnRight ? c.dx + size / 2 + 10 : c.dx - size / 2 - 10 - labelWidth;
    return [
      Positioned(
        left: c.dx - size / 2,
        top: c.dy - size / 2,
        child: _StopButton(stop: stop, size: size),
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
    final hint = switch (state) {
      StopState.current => stop.step.isChallenge ? 'Relever le défi' : 'Commencer',
      StopState.soon => 'Bientôt',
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
    final (Color fill, Color border, Color iconColor, IconData icon) = switch (stop.state) {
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
          challenge ? Icons.emoji_events_rounded : Icons.play_arrow_rounded
        ),
      StopState.open => (
          Colors.white,
          color,
          color,
          challenge ? Icons.emoji_events_outlined : Icons.play_arrow_rounded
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

/// Le chemin : une courbe entre chaque arrêt, colorée jusqu'à l'étape en cours.
class _PathPainter extends CustomPainter {
  _PathPainter({
    required this.centers,
    required this.states,
    required this.trail,
    required this.walked,
  });

  final List<Offset> centers;
  final List<StopState> states;
  final Color trail;
  final Color walked;

  @override
  void paint(Canvas canvas, Size size) {
    final bush = Paint()..color = const Color(0xFF97C459).withValues(alpha: 0.5);
    for (var i = 0; i < centers.length; i += 2) {
      final c = centers[i];
      final side = c.dx < size.width / 2 ? size.width - 30 : 30.0;
      canvas.drawCircle(Offset(side, c.dy + 18), 12, bush);
    }
    for (var i = 0; i < centers.length - 1; i++) {
      final a = centers[i];
      final b = centers[i + 1];
      final mid = (a.dy - b.dy) / 2;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, a.dy - mid, b.dx, b.dy + mid, b.dx, b.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = states[i] == StopState.done ? walked : trail
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) => true;
}
