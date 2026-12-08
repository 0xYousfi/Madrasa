part of '../parents_screen.dart';

// La progression par univers, la dernière étape et l'histoire de la famille.

/// Étapes terminées par univers, d'après le programme et la progression enregistrée.
class _UniverseProgress extends StatelessWidget {
  const _UniverseProgress({required this.store});

  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Level>>(
      future: JourneyRepository.levels(),
      builder: (context, snap) {
        final levels = snap.data ?? const <Level>[];
        return Column(
          children: [
            for (final u in universes)
              Builder(builder: (context) {
                final steps = [
                  for (final l in levels)
                    for (final s in l.steps)
                      if (s.universe == u.id) s,
                ];
                final p = countProgress(steps, store.done);
                return _ProgressRow(u.label.replaceAll('Le ', '').replaceAll('Les ', ''),
                    p.done, p.available, u.fg);
              }),
            // « Je me souviens » : les révisions faites ces 7 derniers jours.
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _LabeledLine(
                label: 'Révisions cette semaine : ',
                text: '${revisions.seancesDepuis(DateTime.now().subtract(const Duration(days: 6)))} '
                    '(3 questions chacune ; après 3 nouvelles leçons sans révision, le chemin attend)',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow(this.label, this.done, this.total, this.color);

  final String label;
  final int done;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 128, child: Text(label, style: bodyStyle(14))),
          Expanded(
            child: ProgressBar(
              value: total == 0 ? 0 : done / total,
              color: color,
              track: const Color(0xFFEEF0F3),
              height: 10,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text('$done/$total', textAlign: TextAlign.right, style: bodyStyle(14)),
          ),
        ],
      ),
    );
  }
}

/// La dernière étape terminée par l'enfant, avec ses sources et un conseil pour la maison.
class _LastStepCard extends StatelessWidget {
  const _LastStepCard({required this.border, required this.store});

  final Color border;
  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    final last = store.last;
    if (last == null) {
      return _card('Dernière étape', [
        Text('Aucune étape terminée pour l\'instant. Les leçons s\'ouvrent depuis les cartes de l\'accueil.',
            style: bodyStyle(14, weight: FontWeight.w500, color: AppColors.muted)),
      ]);
    }
    if (last == 'jeu:ablutions') {
      return _card('Dernière étape : le jeu des ablutions', const [
        _LabeledLine(label: 'Statut : ', text: 'ordre simplifié pour les 6-7 ans, en attente du comité'),
        SizedBox(height: 4),
        _LabeledLine(
          label: 'À la maison : ',
          text: 'faites les ablutions côte à côte. Il nomme chaque étape à voix haute avant de la faire.',
        ),
      ]);
    }
    return FutureBuilder<Lesson?>(
      future: LessonRepository.byId(last),
      builder: (context, snap) {
        final lesson = snap.data;
        if (lesson == null) return const SizedBox.shrink();
        final sources = lesson.sources.map((s) => s.reference).join(' · ');
        final status = lesson.isValidated
            ? 'validée par ${lesson.validatedBy ?? 'le comité'}'
            : 'en attente de relecture par le comité';
        return _card('Dernière étape : ${lesson.title}', [
          _LabeledLine(label: 'Valeur : ', text: '${lesson.value.name}, ${lesson.value.meaning}'),
          const SizedBox(height: 4),
          _LabeledLine(label: 'Mission : ', text: lesson.mission),
          const SizedBox(height: 4),
          _LabeledLine(label: 'Sources : ', text: sources),
          const SizedBox(height: 4),
          _LabeledLine(label: 'Statut : ', text: status),
          const SizedBox(height: 4),
          _LabeledLine(label: 'À la maison : ', text: lesson.parentTip),
        ]);
      },
    );
  }

  Widget _card(String title, List<Widget> lines) {
    return SoftCard(
      borderColor: border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: titleStyle(18)),
          const SizedBox(height: 6),
          ...lines,
        ],
      ),
    );
  }
}

class _LabeledLine extends StatelessWidget {
  const _LabeledLine({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: bodyStyle(14, weight: FontWeight.w500, color: AppColors.muted, height: 1.4),
        children: [
          TextSpan(text: label, style: bodyStyle(14, weight: FontWeight.w800, height: 1.4)),
          TextSpan(text: text),
        ],
      ),
    );
  }
}


/// L'histoire de la famille (docs/histoire/famille.md), expliquée au parent.
class _FamilyCard extends StatelessWidget {
  const _FamilyCard({required this.border, required this.name});

  final Color border;
  final String name;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      borderColor: border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('L\'histoire de votre famille', style: titleStyle(18)),
          const SizedBox(height: 6),
          Text(
            'Dans les leçons, $name est le héros : la voix lui dit « tu », et son prénom s\'affiche à l\'écran. '
            'Une petite famille revient partout : Maman, Papa, Papi qui raconte les histoires du soir, '
            'parfois Mamie. Personne n\'est jamais dessiné, et aucune leçon ne suppose que l\'enfant vit '
            'avec ses deux parents. Les histoires des prophètes et de la vie du Prophète ﷺ avancent dans '
            'l\'ordre du temps : votre enfant peut les suivre sur la frise, dans la bibliothèque.',
            style: bodyStyle(14, weight: FontWeight.w600, color: AppColors.muted, height: 1.45),
          ),
        ],
      ),
    );
  }
}
