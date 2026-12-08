part of '../home_screen.dart';

// La progression du niveau (son chapitre) et « Ce soir, Papi raconte ».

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

/// « Ce soir, Papi raconte… » : l'épisode de la frise qui attend l'enfant à la veillée.
/// Rien ne s'affiche tant que Papi n'a pas d'histoire nouvelle à raconter.
class _PapiTonight extends StatelessWidget {
  const _PapiTonight({required this.pathLessons});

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
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: Semantics(
            button: true,
            label: 'Ce soir, Papi raconte : $title',
            child: Material(
              color: AppColors.sunBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.sunLine),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).pushNamed('/soir', arguments: 'histoire'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_stories_rounded, size: 24, color: AppColors.sunInk),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ce soir, Papi raconte',
                                style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.sunInk)),
                            Text(title, style: bodyStyle(15, weight: FontWeight.w800, color: AppColors.sunText)),
                          ],
                        ),
                      ),
                      const Icon(Icons.play_circle_fill_rounded, size: 30, color: AppColors.sunInk),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// La bulle « Je me souviens » (models/revision.dart) : 3 questions de leçons déjà faites.
/// Quand trois nouvelles leçons ont été faites sans réviser, elle dit que le chemin attend.
class _JeMeSouviens extends StatelessWidget {
  const _JeMeSouviens();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([revisions, progressStore]),
      builder: (context, _) {
        if (!revisions.montrerBulle()) return const SizedBox.shrink();
        final bloque = revisions.bloque;
        final titre = bloque ? 'Pour continuer ton chemin' : 'Je me souviens';
        const texte = '3 questions de tes leçons';
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: Semantics(
            button: true,
            label: '$titre : $texte',
            child: Material(
              color: bloque ? const Color(0xFFFFE3C2) : const Color(0xFFF3F7FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: bloque ? AppColors.sun : const Color(0xFFBFD0F2), width: bloque ? 2 : 1),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).pushNamed('/revision'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Row(
                    children: [
                      Icon(Icons.psychology_alt_rounded,
                          size: 26, color: bloque ? AppColors.sunInk : const Color(0xFF3558A8)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(titre,
                                style: bodyStyle(12,
                                    weight: FontWeight.w800,
                                    color: bloque ? AppColors.sunInk : const Color(0xFF3558A8))),
                            Text(bloque ? 'Je me souviens : $texte' : texte,
                                style: bodyStyle(15, weight: FontWeight.w800, color: AppColors.ink)),
                          ],
                        ),
                      ),
                      Icon(Icons.play_circle_fill_rounded,
                          size: 30, color: bloque ? AppColors.sunInk : const Color(0xFF3558A8)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
