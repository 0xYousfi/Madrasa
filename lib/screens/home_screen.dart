import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/curriculum.dart';
import '../models/frise.dart';
import '../models/journey.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/avatar.dart';
import '../widgets/intention_banner.dart';
import '../widgets/journey_map.dart';
import '../widgets/mission_card.dart';
import 'parent_gate.dart';

/// Icône de chaque niveau : l'enfant grandit comme un arbre.
const levelIcons = {
  'graine': Icons.grass_rounded,
  'pousse': Icons.eco_rounded,
  'jeune-arbre': Icons.park_rounded,
  'arbre-fleurs': Icons.local_florist_rounded,
  'arbre-fruits': Icons.forest_rounded,
};

/// L'accueil : le chemin unique de l'enfant, niveau après niveau.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<Level>>(
          future: JourneyRepository.levels(),
          builder: (context, snap) {
            final levels = snap.data;
            if (levels == null) {
              return const Center(child: CircularProgressIndicator(color: AppColors.green));
            }
            return ListenableBuilder(
              listenable: Listenable.merge([appState, progressStore]),
              builder: (context, _) {
                final views = computeJourney(levels, progressStore.done,
                    unlockAll: progressStore.unlockAll);
                final currentIndex = currentLevelIndex(views);
                final visible = visibleLevelCount(views);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                      child: _Header(
                        name: appState.childName,
                        levelNumber: currentIndex + 1,
                        levelTitle: views[currentIndex].level.title,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _LevelProgress(view: views[currentIndex], number: currentIndex + 1),
                    ),
                    _PapiTonight(pathLessons: [for (final l in levels) ...l.lessonIds]),
                    const SizedBox(height: 6),
                    const IntentionBanner(),
                    const SizedBox(height: 2),
                    Expanded(
                      child: JourneyMap(
                        walkedColor: AppColors.green,
                        avatarId: profileStore.active?.avatar,
                        sections: [
                          for (var i = 0; i < visible; i++) _section(context, views, i),
                          if (visible < views.length) _teaser(views, visible),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }

  /// Le niveau suivant, dans les nuages : on voit son nom, pas ses étapes.
  MapSection _teaser(List<LevelView> views, int i) {
    final previous = views[i - 1];
    return MapSection(
      title: 'Niveau ${i + 1} · ${views[i].level.title}',
      subtitle: 'Un nouveau niveau t\'attend…',
      locked: true,
      teaser: true,
      note: previous.status == LevelStatus.waitingParent
          ? 'Feu vert de Papa ou Maman nécessaire'
          : 'Réussis le défi pour le découvrir',
      stops: const [],
    );
  }

  MapSection _section(BuildContext context, List<LevelView> views, int i) {
    final v = views[i];
    final previous = i > 0 ? views[i - 1] : null;
    final String? note = switch (v.status) {
      LevelStatus.locked when previous?.status == LevelStatus.waitingParent =>
        'Feu vert de Papa ou Maman nécessaire',
      LevelStatus.locked => 'Termine le niveau précédent',
      LevelStatus.waitingParent => 'Défi réussi ! Demande le feu vert à Papa ou Maman',
      _ => null,
    };
    return MapSection(
      title: 'Niveau ${i + 1} · ${v.level.title}',
      subtitle: v.level.subtitle,
      icon: levelIcons[v.level.id] ?? Icons.eco_rounded,
      locked: v.status == LevelStatus.locked,
      note: note,
      stops: [
        for (var j = 0; j < v.level.steps.length; j++)
          MapStop(
            step: v.level.steps[j],
            state: v.states[j],
            color: v.level.steps[j].universe != null
                ? universeById(v.level.steps[j].universe!).fg
                : AppColors.sunInk,
            onTap: () => openStop(
              context,
              v.level.steps[j],
              v.states[j],
              lockedMessage: v.status == LevelStatus.locked
                  ? 'Ce niveau s\'ouvrira après le niveau précédent.'
                  : 'Termine d\'abord l\'étape précédente pour ouvrir celle-ci.',
            ),
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.levelNumber, required this.levelTitle});

  final String name;
  final int levelNumber;
  final String levelTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Toucher son dessin : revenir à « Qui joue ? » pour changer d'enfant.
        Semantics(
          button: true,
          label: 'Changer de profil',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).pushReplacementNamed('/'),
            child: profileStore.active != null
                ? Avatar(id: profileStore.active!.avatar, size: 48)
                : ExcludeSemantics(
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
                      child: Text(name.isEmpty ? '?' : name.substring(0, 1),
                          style: titleStyle(24, color: Colors.white)),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name.isEmpty ? 'Salam !' : 'Salam $name !', maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle(24)),
              Text('Niveau $levelNumber · $levelTitle',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(14, color: AppColors.muted)),
            ],
          ),
        ),
        _RoundIcon(
          icon: Icons.track_changes_rounded,
          label: 'Mission du jour',
          color: AppColors.sunInk,
          background: AppColors.sunBg,
          onTap: () => showMissionOfDay(context),
        ),
        const SizedBox(width: 8),
        _RoundIcon(
          icon: Icons.lock_outline_rounded,
          label: 'Espace parents',
          color: AppColors.green,
          background: Colors.white,
          onTap: () async {
            if (await openParentGate(context) && context.mounted) {
              await Navigator.of(context).pushNamed('/parents');
            }
          },
        ),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: background,
        shape: const CircleBorder(side: BorderSide(color: AppColors.line, width: 1.5)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 20, color: color)),
        ),
      ),
    );
  }
}

/// La progression dans le niveau en cours.
class _LevelProgress extends StatelessWidget {
  const _LevelProgress({required this.view, required this.number});

  final LevelView view;
  final int number;

  @override
  Widget build(BuildContext context) {
    final p = countProgress(view.level.steps, progressStore.done);
    final text = switch (view.status) {
      LevelStatus.waitingParent => 'Défi réussi ! Papa ou Maman doit donner le feu vert.',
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
                  Text('CHAPITRE $number · ${view.level.chapterTitle!.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(11, weight: FontWeight.w800, color: AppColors.green)),
                  if (view.level.chapterText != null)
                    Text(view.level.chapterText!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(14, weight: FontWeight.w700, height: 1.3)),
                  const SizedBox(height: 4),
                ],
                Text(text, style: bodyStyle(13)),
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
                      const Icon(Icons.auto_stories_rounded, size: 20, color: AppColors.sunInk),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Ce soir, Papi raconte : $title',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.sunText)),
                      ),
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

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line, width: 1.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.route_rounded, label: 'Mon chemin', active: true, onTap: () {}),
              _NavItem(
                icon: Icons.park_outlined,
                label: 'Mon arbre',
                onTap: () => Navigator.of(context).pushNamed('/arbre'),
              ),
              _NavItem(
                icon: Icons.local_library_outlined,
                label: 'Bibliothèque',
                onTap: () => Navigator.of(context).pushNamed('/bibliotheque'),
              ),
              _NavItem(
                icon: Icons.nightlight_round,
                label: 'Histoire du soir',
                onTap: () => _openBedtimeStory(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// L'histoire du soir : une histoire déjà apprise, au calme, sans question.
  void _openBedtimeStory(BuildContext context) {
    Navigator.of(context).pushNamed('/soir');
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.green : AppColors.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            Text(label,
                style: bodyStyle(12,
                    weight: active ? FontWeight.w800 : FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}
