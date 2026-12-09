part of '../home_screen.dart';

// Le chapitre (ouvert depuis son panneau) et la lanterne de Papi.

/// La progression dans le niveau en cours.
class _LevelProgress extends StatelessWidget {
  const _LevelProgress({required this.view, required this.number});

  final LevelView view;
  final int number;

  @override
  Widget build(BuildContext context) {
    final p = countProgress(view.level.steps, progressStore.done);
    final text = switch (view.status) {
      LevelStatus.waitingParent =>
        'Défi réussi ! Encore ${view.level.missionsNeeded - view.level.missionsValidated(progressStore.done)} mission(s) à faire valider par Papa ou Maman.',
      LevelStatus.complete => 'Niveau terminé, bravo !',
      _ => p.available == 0
          ? 'Les étapes de ce niveau arrivent bientôt.'
          : '${p.done} étape${p.done > 1 ? 's' : ''} sur ${p.available} · continue ton chemin !',
    };
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(levelIcons[view.level.id] ?? Icons.eco_rounded, color: AppColors.green, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (view.level.chapterTitle != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Le texte du chapitre en entier (il était coupé par « … »).
                            Text('CHAPITRE $number · ${view.level.chapterTitle!.toUpperCase()}',
                                style: bodyStyle(11, weight: FontWeight.w800, color: AppColors.green)),
                            if (view.level.chapterText != null)
                              Text(view.level.chapterText!, style: bodyStyle(14, weight: FontWeight.w700, height: 1.3)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      VoiceButton(
                          label: 'Écouter le chapitre', size: 36, chemins: [Voix.chapitre(view.level.id)]),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                Text(text, style: bodyStyle(13)),
                if (view.level.lessonIds.isNotEmpty)
                  Text(
                      'Missions validées : ${view.level.missionsValidated(progressStore.done)} · '
                      'il en faut ${view.level.missionsNeeded} pour le niveau suivant',
                      style: bodyStyle(12, weight: FontWeight.w700, color: AppColors.sunInk)),
                const SizedBox(height: 6),
                Semantics(
                  label: 'Progression du niveau : ${p.done} sur ${p.available}',
                  child: ProgressBar(
                    value: p.available == 0 ? 0 : p.done / p.available,
                    color: AppColors.green,
                    height: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// La lanterne de Papi, posée au bord du jardin : elle s'allume quand une histoire attend
/// l'enfant à la veillée. Le soir, elle est plus grande et dit « Papi raconte ».
class _LanternePapi extends StatelessWidget {
  const _LanternePapi({required this.pathLessons});

  final List<String> pathLessons;

  static final Future<(Frise, Map<String, String>)> _data =
      Future.wait([Frise.load(), Frise.storyTitles()]).then((r) => (r[0] as Frise, r[1] as Map<String, String>));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(Frise, Map<String, String>)>(
      future: _data,
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) return const SizedBox.shrink();
        final (frise, titles) = data;
        final next = progressStore.papiNext(frise.papiQueue(pathLessons, progressStore.done));
        final title = next == null ? null : titles[next];
        if (title == null) return const SizedBox.shrink();
        final soir = skyPhase() == SkyPhase.soir || skyPhase() == SkyPhase.nuit;
        final taille = soir ? 68.0 : 58.0;
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Semantics(
            button: true,
            label: 'Ce soir, Papi raconte : $title',
            child: GestureDetector(
              onTap: () => Navigator.of(context).pushNamed('/soir', arguments: 'histoire'),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: taille,
                      height: taille,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1D6),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                              color: soir ? const Color(0x99FFD25A) : const Color(0x408A4B00),
                              blurRadius: soir ? 24 : 12,
                              spreadRadius: soir ? 4 : 0,
                              offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Center(child: CustomPaint(size: Size.square(taille * 0.52), painter: const _LanternePainter())),
                    ),
                    if (soir) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9)),
                        child: Text('Papi raconte', style: bodyStyle(11, weight: FontWeight.w800, color: AppColors.sunInk)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// La lanterne de Papi (dessinée sur 24 × 24), sa flamme orange.
class _LanternePainter extends CustomPainter {
  const _LanternePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final trait = Paint()
      ..color = AppColors.sunInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(9, 3), const Offset(15, 3), trait);
    canvas.drawLine(const Offset(10, 3), const Offset(10, 5), trait);
    canvas.drawLine(const Offset(14, 3), const Offset(14, 5), trait);
    final corps = RRect.fromRectAndCorners(const Rect.fromLTWH(7, 5, 10, 15),
        topLeft: const Radius.circular(5), topRight: const Radius.circular(5),
        bottomLeft: const Radius.circular(3), bottomRight: const Radius.circular(3));
    canvas.drawRRect(corps, Paint()..color = const Color(0xFFFFD25A));
    canvas.drawRRect(corps, trait);
    canvas.drawPath(
        Path()
          ..moveTo(12, 9.5)
          ..quadraticBezierTo(9.6, 12.5, 12, 15.5)
          ..quadraticBezierTo(14.4, 12.5, 12, 9.5)
          ..close(),
        Paint()..color = const Color(0xFFF07A2A));
  }

  @override
  bool shouldRepaint(covariant _LanternePainter old) => false;
}
