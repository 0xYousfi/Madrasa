import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/curriculum.dart';
import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/screen_time.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';

/// Espace parents (derrière la porte parentale) : un onglet par enfant.
/// Missions à valider, feu vert des niveaux, progression, gestion du profil.
class ParentsScreen extends StatefulWidget {
  const ParentsScreen({super.key});

  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  static const _border = Color(0xFFDDE1E7);

  String? _viewedId;
  ProgressStore? _other;

  @override
  void initState() {
    super.initState();
    // Le temps passé dans l'espace parents ne compte pas pour l'enfant
    // (après l'image : on ne prévient pas les écouteurs pendant la construction).
    WidgetsBinding.instance.addPostFrameCallback((_) => screenTime.pause());
    final p = profileStore.active ?? (profileStore.profiles.isEmpty ? null : profileStore.profiles.first);
    if (p != null) _load(p.id);
  }

  @override
  void dispose() {
    _other?.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) => screenTime.resume());
    super.dispose();
  }

  /// L'enfant qui joue garde la progression partagée ; un autre enfant est chargé à part,
  /// pour que l'espace enfant ne change pas de profil.
  void _load(String id) {
    _other?.dispose();
    _other = null;
    if (id != progressStore.profileId) {
      _other = ProgressStore()..load(profileId: id);
    }
    _viewedId = id;
  }

  void _view(String id) => setState(() => _load(id));

  ProgressStore get _store => _other ?? progressStore;

  Future<void> _rename(ChildProfile p) async {
    final controller = TextEditingController(text: p.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renommer'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(labelText: 'Prénom ou surnom'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    profileStore.rename(p.id, name);
    if (p.id == progressStore.profileId) appState.childName = name.trim();
  }

  Future<void> _delete(ChildProfile p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le profil de ${p.name} ?'),
        content: const Text(
            'Sa progression, son arbre et ses missions seront effacés de cet appareil. On ne peut pas revenir en arrière.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB4232A)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final wasPlaying = p.id == progressStore.profileId;
    profileStore.remove(p.id);
    screenTime.forget(p.id);
    if (wasPlaying) await progressStore.useProfile(null);
    final next = profileStore.profiles;
    if (next.isEmpty) {
      if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
      return;
    }
    if (mounted) _view(next.first.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([profileStore, _store, screenTime]),
          builder: (context, _) {
            final profiles = profileStore.profiles;
            final viewed = _viewedId == null ? null : profileStore.byId(_viewedId!);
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
                  runSpacing: 8,
                  children: [
                    for (final p in profiles)
                      ChoiceChip(
                        avatar: Avatar(id: p.avatar, size: 24),
                        label: Text('${p.name} · ${p.age.label}'),
                        selected: p.id == _viewedId,
                        onSelected: (_) => _view(p.id),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (viewed == null)
                  Text('Aucun profil pour l\'instant.', style: bodyStyle(15, color: AppColors.muted))
                else ...[
                  _MissionsCard(store: _store, profile: viewed, border: _border),
                  const SizedBox(height: 12),
                  _FamilyCard(border: _border, name: viewed.name),
                  const SizedBox(height: 12),
                  _LevelsCard(border: _border, store: _store),
                  const SizedBox(height: 12),
                  SoftCard(
                    borderColor: _border,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Progression par univers', style: titleStyle(18)),
                        const SizedBox(height: 10),
                        _UniverseProgress(store: _store),
                        const Divider(height: 20),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Débloquer toutes les étapes', style: bodyStyle(15)),
                          subtitle: Text('Sinon, chaque étape s\'ouvre quand la précédente est terminée.',
                              style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
                          value: _store.unlockAll,
                          activeTrackColor: AppColors.green,
                          onChanged: _store.setUnlockAll,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LastStepCard(border: _border, store: _store),
                  const SizedBox(height: 12),
                  _ScreenTimeCard(profile: viewed, border: _border),
                  const SizedBox(height: 12),
                  SoftCard(
                    borderColor: _border,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profil de ${viewed.name}', style: titleStyle(18)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                              onPressed: () => _rename(viewed),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Renommer'),
                            ),
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                              onPressed: _store.reset,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: const Text('Recommencer sa progression'),
                            ),
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: const Color(0xFFB4232A)),
                              onPressed: () => _delete(viewed),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Supprimer le profil'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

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

/// Les niveaux du chemin : c'est ici que le parent donne le feu vert.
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
        final views = computeJourney(levels, store.done, unlockAll: store.unlockAll);
        return SoftCard(
          borderColor: border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Niveaux du chemin', style: titleStyle(18)),
              const SizedBox(height: 4),
              Text(
                'Après le défi d\'un niveau, donnez le feu vert quand les missions ont bien été vécues à la maison.',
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
      LevelStatus.waitingParent => 'Défi réussi : en attente de votre feu vert',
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
              child: const Text('Donner le feu vert'),
            )
          else if (v.status == LevelStatus.complete)
            const Icon(Icons.check_circle_rounded, color: AppColors.green),
        ],
      ),
    );
  }
}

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
