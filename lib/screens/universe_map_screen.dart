import 'package:flutter/material.dart';

import '../models/curriculum.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';

/// La carte d'un univers : un chemin sinueux de bas en haut, chaque arrêt est une étape.
class UniverseMapScreen extends StatelessWidget {
  const UniverseMapScreen({super.key, required this.universeId});

  final String universeId;

  @override
  Widget build(BuildContext context) {
    final u = universeById(universeId);
    return Scaffold(
      backgroundColor: u.bg,
      body: FutureBuilder<List<PathStep>>(
        future: CurriculumRepository.of(universeId),
        builder: (context, snap) {
          final steps = snap.data;
          return ListenableBuilder(
            listenable: progressStore,
            builder: (context, _) {
              final states = steps == null
                  ? const <StepState>[]
                  : computeStepStates(steps, progressStore.done,
                      unlockAll: progressStore.unlockAll);
              return Column(
                children: [
                  _MapHeader(universe: u, steps: steps ?? const []),
                  Expanded(
                    child: steps == null
                        ? Center(child: CircularProgressIndicator(color: u.fg))
                        : _PathMap(universe: u, steps: steps, states: states),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({required this.universe, required this.steps});

  final Universe universe;
  final List<PathStep> steps;

  @override
  Widget build(BuildContext context) {
    final p = countProgress(steps, progressStore.done);
    final subtitle = p.available == 0
        ? 'Les étapes arrivent bientôt'
        : p.done == p.available
            ? 'Toutes les étapes terminées, bravo !'
            : '${p.done} étape${p.done > 1 ? 's' : ''} sur ${p.available} · continue !';
    return Container(
      color: universe.fg,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 14),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Retour à l\'accueil',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(universe.label, style: titleStyle(20, color: Colors.white)),
                    Text(subtitle, style: bodyStyle(13, color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              Icon(universe.icon, color: Colors.white, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}

/// Positions horizontales du chemin (fraction de la largeur), répétées.
const _xPattern = [0.5, 0.27, 0.5, 0.73];
const _spacing = 132.0;
const _topPad = 40.0;
const _bottomPad = 56.0;

class _PathMap extends StatelessWidget {
  const _PathMap({required this.universe, required this.steps, required this.states});

  final Universe universe;
  final List<PathStep> steps;
  final List<StepState> states;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return Center(child: Text('Les étapes arrivent bientôt.', style: bodyStyle(16)));
    }
    final height = _topPad + _bottomPad + steps.length * _spacing;
    return SingleChildScrollView(
      reverse: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final centers = [
            for (var i = 0; i < steps.length; i++)
              Offset(width * _xPattern[i % _xPattern.length],
                  height - _bottomPad - _spacing / 2 - i * _spacing),
          ];
          return SizedBox(
            height: height,
            width: width,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PathPainter(
                      centers: centers,
                      states: states,
                      trail: universe.fg.withValues(alpha: 0.18),
                      walked: universe.fg,
                    ),
                  ),
                ),
                for (var i = 0; i < steps.length; i++)
                  ..._stop(context, i, centers[i], width),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _stop(BuildContext context, int i, Offset c, double width) {
    final state = states[i];
    final size = state == StepState.current ? 76.0 : 60.0;
    final labelOnRight = c.dx <= width / 2;
    const labelWidth = 150.0;
    final labelLeft = labelOnRight ? c.dx + size / 2 + 10 : c.dx - size / 2 - 10 - labelWidth;
    return [
      Positioned(
        left: c.dx - size / 2,
        top: c.dy - size / 2,
        child: _StopButton(
          index: i,
          step: steps[i],
          state: state,
          size: size,
          color: universe.fg,
        ),
      ),
      Positioned(
        left: labelLeft.clamp(4.0, width - labelWidth - 4),
        top: c.dy - 22,
        width: labelWidth,
        child: ExcludeSemantics(
          child: _StopLabel(
            index: i,
            title: steps[i].title,
            state: state,
            alignRight: !labelOnRight,
          ),
        ),
      ),
    ];
  }
}

class _StopLabel extends StatelessWidget {
  const _StopLabel({
    required this.index,
    required this.title,
    required this.state,
    required this.alignRight,
  });

  final int index;
  final String title;
  final StepState state;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final hint = switch (state) {
      StepState.current => 'Commencer',
      StepState.soon => 'Bientôt',
      StepState.done => 'Terminé',
      StepState.open => 'Ouvert',
      StepState.locked => null,
    };
    final muted = state == StepState.locked || state == StepState.soon;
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
              '${index + 1}. $title',
              textAlign: alignRight ? TextAlign.right : TextAlign.left,
              style: bodyStyle(13,
                  weight: FontWeight.w800,
                  color: muted ? AppColors.muted : AppColors.ink,
                  height: 1.25),
            ),
            if (hint != null)
              Text(
                hint,
                style: bodyStyle(12,
                    color: state == StepState.current ? AppColors.sunInk : AppColors.muted),
              ),
          ],
        ),
      ),
    );
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({
    required this.index,
    required this.step,
    required this.state,
    required this.size,
    required this.color,
  });

  final int index;
  final PathStep step;
  final StepState state;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color border, Color iconColor, IconData icon) = switch (state) {
      StepState.done => (AppColors.green, Colors.white, Colors.white, Icons.check_rounded),
      StepState.current => (AppColors.sun, Colors.white, AppColors.sunText, Icons.play_arrow_rounded),
      StepState.open => (Colors.white, color, color, Icons.play_arrow_rounded),
      StepState.locked => (Colors.white, const Color(0xFFCBD3DC), AppColors.muted, Icons.lock_outline_rounded),
      StepState.soon => (const Color(0xFFF4F5F7), const Color(0xFFCBD3DC), AppColors.muted, Icons.hourglass_empty_rounded),
    };
    final status = switch (state) {
      StepState.done => 'terminée',
      StepState.current => 'à commencer',
      StepState.open => 'ouverte',
      StepState.locked => 'verrouillée',
      StepState.soon => 'bientôt disponible',
    };
    return Semantics(
      button: true,
      label: 'Étape ${index + 1} : ${step.title}, $status',
      child: GestureDetector(
        onTap: () => _open(context),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: border, width: state == StepState.current ? 5 : 4),
            boxShadow: state == StepState.current
                ? [BoxShadow(color: AppColors.sun.withValues(alpha: 0.45), spreadRadius: 6)]
                : null,
          ),
          child: Icon(icon, color: iconColor, size: size * 0.45),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }

    switch (state) {
      case StepState.soon:
        say('Cette étape arrive bientôt.');
      case StepState.locked:
        say('Termine d\'abord l\'étape précédente pour ouvrir celle-ci.');
      case StepState.done:
      case StepState.current:
      case StepState.open:
        if (step.lessonId != null) {
          Navigator.of(context).pushNamed('/lecon', arguments: step.lessonId);
        } else if (step.game == 'ablutions') {
          Navigator.of(context).pushNamed('/jeu');
        }
    }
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
  final List<StepState> states;
  final Color trail;
  final Color walked;

  @override
  void paint(Canvas canvas, Size size) {
    // Petits buissons décoratifs le long du chemin.
    final bush = Paint()..color = const Color(0xFF97C459).withValues(alpha: 0.55);
    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      final side = c.dx < size.width / 2 ? size.width - 34 : 34.0;
      if (i.isEven) canvas.drawCircle(Offset(side, c.dy + 20), 13, bush);
    }

    for (var i = 0; i < centers.length - 1; i++) {
      final a = centers[i];
      final b = centers[i + 1];
      final mid = (a.dy - b.dy) / 2;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, a.dy - mid, b.dx, b.dy + mid, b.dx, b.dy);
      final paint = Paint()
        ..color = states[i] == StepState.done ? walked : trail
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) =>
      old.centers != centers || old.states != states || old.walked != walked;
}
