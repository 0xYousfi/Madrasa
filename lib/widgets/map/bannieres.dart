part of '../journey_map.dart';

// Les bannières des niveaux, la fête, les étiquettes et les boutons des arrêts.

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
          challenge ? Icons.emoji_events_rounded : (pause ? Icons.extension_rounded : (stop.step.isAtelier ? Icons.abc_rounded : Icons.play_arrow_rounded))
        ),
      StopState.open => (
          Colors.white,
          color,
          color,
          challenge ? Icons.emoji_events_outlined : (pause ? Icons.extension_rounded : (stop.step.isAtelier ? Icons.abc_rounded : Icons.play_arrow_rounded))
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
