import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/curriculum.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Espace parents (dans la vraie appli : derrière une « porte parentale »).
class ParentsScreen extends StatelessWidget {
  const ParentsScreen({super.key});

  static const _border = Color(0xFFDDE1E7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([appState, progressStore]),
          builder: (context, _) {
            final validated = appState.missionValidated;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              children: [
                Row(
                  children: [
                    const RoundBackButton(label: 'Retour à l\'espace enfant', borderColor: _border),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Espace parents', style: titleStyle(24))),
                    const Icon(Icons.lock_outline_rounded, color: AppColors.muted),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('${appState.childName} · 7 ans'),
                      selected: true,
                      onSelected: (_) {},
                    ),
                    ChoiceChip(
                      label: const Text('Nour · 4 ans'),
                      selected: false,
                      onSelected: (_) {},
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SoftCard(
                  color: AppColors.sunBg,
                  borderColor: AppColors.sunLine,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('MISSION À VALIDER',
                          style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.sunInk)),
                      const SizedBox(height: 8),
                      Text(
                        appState.missionClaimed
                            ? '${appState.childName} dit avoir remercié 3 personnes aujourd\'hui.'
                            : 'Mission du jour : dire « merci » à 3 personnes. Pas encore terminée.',
                        style: bodyStyle(16, weight: FontWeight.w800, height: 1.3),
                      ),
                      const SizedBox(height: 10),
                      validated
                          ? OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                foregroundColor: AppColors.green,
                                backgroundColor: AppColors.goodBg,
                                side: const BorderSide(color: AppColors.green, width: 2),
                                shape: const StadiumBorder(),
                                textStyle: bodyStyle(15, weight: FontWeight.w800),
                              ),
                              onPressed: appState.toggleValidation,
                              child: const Text('Validée : une feuille pousse sur son arbre'),
                            )
                          : PillButton(
                              label: 'Valider la mission',
                              background: AppColors.sun,
                              foreground: AppColors.sunText,
                              height: 48,
                              onPressed: appState.toggleValidation,
                            ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  borderColor: _border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Progression par univers', style: titleStyle(18)),
                      const SizedBox(height: 10),
                      const _UniverseProgress(),
                      const Divider(height: 20),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Débloquer toutes les étapes', style: bodyStyle(15)),
                        subtitle: Text('Sinon, chaque étape s\'ouvre quand la précédente est terminée.',
                            style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
                        value: progressStore.unlockAll,
                        activeTrackColor: AppColors.green,
                        onChanged: progressStore.setUnlockAll,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                          onPressed: progressStore.reset,
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: const Text('Recommencer la progression'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const _LastStepCard(border: _border),
                const SizedBox(height: 12),
                SoftCard(
                  borderColor: _border,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_rounded, color: AppColors.muted),
                      const SizedBox(width: 12),
                      Expanded(child: Text('Temps d\'écran par jour', style: bodyStyle(15))),
                      Text('15 min',
                          style: bodyStyle(15, weight: FontWeight.w800, color: AppColors.green)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Étapes terminées par univers, d'après le programme et la progression enregistrée.
class _UniverseProgress extends StatelessWidget {
  const _UniverseProgress();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, List<PathStep>>>(
      future: CurriculumRepository.all(),
      builder: (context, snap) {
        final curriculum = snap.data ?? const <String, List<PathStep>>{};
        return Column(
          children: [
            for (final u in universes)
              Builder(builder: (context) {
                final p = countProgress(curriculum[u.id] ?? const [], progressStore.done);
                return _ProgressRow(u.label.replaceAll('Le ', '').replaceAll('Les ', ''),
                    p.done, p.available, u.fg);
              }),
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
  const _LastStepCard({required this.border});

  final Color border;

  @override
  Widget build(BuildContext context) {
    final last = progressStore.last;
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
