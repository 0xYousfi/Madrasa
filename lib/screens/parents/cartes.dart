part of '../parents_screen.dart';

// Les cartes du tableau de bord : temps d'écran, missions, niveaux et feux verts.

/// Le temps d'écran par jour de cet enfant : une limite au choix, et le temps joué aujourd'hui.
class _ScreenTimeCard extends StatelessWidget {
  const _ScreenTimeCard({required this.profile, required this.border});

  final ChildProfile profile;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final limit = screenTime.limitOf(profile.id);
    final used = screenTime.usedMinutesOf(profile.id);
    return SoftCard(
      borderColor: border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Temps d\'écran par jour', style: titleStyle(18)),
          const SizedBox(height: 4),
          Text(
            'Aujourd\'hui : $used min${limit > 0 ? ' sur $limit' : ''}. Une pause douce s\'affiche à la fin ; vous pouvez ajouter 15 minutes.',
            style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in ScreenTimeStore.choices)
                ChoiceChip(
                  label: Text(m == 0 ? 'Sans limite' : '$m min'),
                  selected: m == limit,
                  onSelected: (_) => screenTime.setLimit(profile.id, m),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Conseil de la charte : 10 à 15 minutes par séance pour les 6-7 ans.',
              style: bodyStyle(12, weight: FontWeight.w500, color: AppColors.muted)),
        ],
      ),
    );
  }
}

/// Les missions que l'enfant dit avoir faites : le parent les valide (une fleur sur l'arbre).
class _MissionsCard extends StatelessWidget {
  const _MissionsCard({required this.store, required this.profile, required this.border});

  final ProgressStore store;
  final ChildProfile profile;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final pending = store.pendingMissions;
    final validated = store.validatedMissions.length;
    return SoftCard(
      color: AppColors.sunBg,
      borderColor: AppColors.sunLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('MISSIONS À VALIDER',
              style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.sunInk)),
          const SizedBox(height: 8),
          if (pending.isEmpty)
            Text(
              '${profile.name} n\'a pas de mission en attente. $validated mission${validated > 1 ? 's' : ''} validée${validated > 1 ? 's' : ''} : autant de fleurs sur son arbre.',
              style: bodyStyle(15, weight: FontWeight.w700, height: 1.35),
            )
          else
            FutureBuilder<List<Lesson>>(
              future: LessonRepository.all(),
              builder: (context, snap) {
                final lessons = {for (final l in snap.data ?? const <Lesson>[]) l.id: l};
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final id in pending)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${profile.name} dit avoir fait : ${lessons[id]?.mission ?? id}',
                                style: bodyStyle(15, weight: FontWeight.w800, height: 1.3),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.green,
                                shape: const StadiumBorder(),
                                minimumSize: const Size(0, 44),
                              ),
                              onPressed: () => store.validateMission(id),
                              child: const Text('Valider'),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Les niveaux du chemin : le niveau suivant s'ouvre quand 75 % des missions sont validées ;
/// le parent peut aussi l'ouvrir lui-même.
class _LevelsCard extends StatelessWidget {
  const _LevelsCard({required this.border, required this.store});

  final Color border;
  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Level>>(
      future: JourneyRepository.levels(),
      builder: (context, snap) {
        final levels = snap.data;
        if (levels == null) return const SizedBox.shrink();
        final views = journeyOf(levels, store);
        return SoftCard(
          borderColor: border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Niveaux du chemin', style: titleStyle(18)),
              const SizedBox(height: 4),
              Text(
                'Le niveau suivant s\'ouvre quand toutes les étapes sont faites et que vous avez validé '
                '75 % des missions du niveau. Vous pouvez aussi l\'ouvrir vous-même.',
                style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < views.length; i++) _row(views[i], i),
            ],
          ),
        );
      },
    );
  }

  Widget _row(LevelView v, int i) {
    final status = switch (v.status) {
      LevelStatus.locked => 'Pas encore ouvert',
      LevelStatus.active => 'En cours',
      LevelStatus.waitingParent =>
        'Défi réussi : ${v.level.missionsValidated(store.done)} mission(s) validée(s) sur ${v.level.missionsNeeded} nécessaires',
      LevelStatus.complete => 'Terminé',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${i + 1}. ${v.level.title}', style: bodyStyle(15, weight: FontWeight.w800)),
                Text(status,
                    style: bodyStyle(13,
                        color: v.status == LevelStatus.waitingParent
                            ? AppColors.sunInk
                            : AppColors.muted)),
              ],
            ),
          ),
          if (v.status == LevelStatus.waitingParent)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                shape: const StadiumBorder(),
                minimumSize: const Size(0, 44),
              ),
              onPressed: () => store.approve(v.level.approvalKey),
              child: const Text('Ouvrir quand même'),
            )
          else if (v.status == LevelStatus.complete)
            const Icon(Icons.check_circle_rounded, color: AppColors.green),
        ],
      ),
    );
  }
}

/// Les trésors de l'enfant : combien, et les derniers trouvés (models/tresors.dart).
class _TresorsCard extends StatelessWidget {
  const _TresorsCard({required this.border, required this.store});

  final Color border;
  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    final gagnes = TresorsStore.gagnesDe(store);
    return SoftCard(
      borderColor: border,
      child: FutureBuilder(
        future: TresorsStore.catalogue(),
        builder: (context, snap) {
          final tous = snap.data?.$2 ?? const <Tresor>[];
          final derniers = [for (final t in tous) if (gagnes.containsKey(t.id)) t]
            ..sort((a, b) => gagnes[b.id]!.compareTo(gagnes[a.id]!));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ses trésors', style: titleStyle(18)),
              const SizedBox(height: 6),
              Text(
                  tous.isEmpty
                      ? '${gagnes.length} trouvés'
                      : '${gagnes.length} trouvés sur ${tous.length}. Ils récompensent la découverte de l\'appli, '
                          'les missions validées, les chapitres et la régularité (jamais une série perdue).',
                  style: bodyStyle(14, weight: FontWeight.w500, color: AppColors.muted)),
              for (final t in derniers.take(3)) ...[
                const SizedBox(height: 6),
                Text('• ${t.fr} (${t.ar})', style: bodyStyle(14)),
              ],
            ],
          );
        },
      ),
    );
  }
}
