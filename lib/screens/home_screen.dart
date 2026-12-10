import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/curriculum.dart';
import '../models/frise.dart';
import '../models/journey.dart';
import '../models/missions.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/avatar.dart';
import '../widgets/intention_banner.dart';
import '../widgets/journey_map.dart';
import '../widgets/mission_card.dart';
import '../models/revision.dart';
import '../models/tresors.dart';
import '../widgets/tresors_ui.dart';
import '../widgets/voix.dart';
import '../widgets/montgolfiere.dart';
import '../widgets/repere_parent.dart';
import '../widgets/sky.dart';
import 'parent_gate.dart';

part 'home/progression.dart';
part 'home/navigation.dart';
part 'home/barre.dart';

/// Icône de chaque niveau : l'enfant grandit comme un arbre.
const levelIcons = {
  'graine': Icons.grass_rounded,
  'pousse': Icons.eco_rounded,
  'jeune-arbre': Icons.park_rounded,
  'arbre-fleurs': Icons.local_florist_rounded,
  'arbre-fruits': Icons.forest_rounded,
  'grand-arbre': Icons.nature_rounded,
};

/// L'accueil : le jardin de l'enfant, plein écran. Le chemin monte, chapitre après chapitre.
///
/// Peu de choses à l'écran (3 à 5) : la barre du haut (l'enfant, « Je me souviens »,
/// ses trésors, ses bonnes actions, le cadenas des parents), le jardin, la lanterne de Papi
/// quand une histoire attend, et la pilule du bas. Le texte du chapitre s'ouvre en touchant
/// son panneau.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Level>>(
        future: JourneyRepository.levels(),
        builder: (context, snap) {
          final levels = snap.data;
          if (levels == null) {
            return const Center(child: CircularProgressIndicator(color: AppColors.green));
          }
          return ListenableBuilder(
            listenable: Listenable.merge([appState, progressStore]),
            builder: (context, _) {
              final views = journeyOf(levels, progressStore);
              final visible = visibleLevelCount(views);
              return Stack(
                children: [
                  Positioned.fill(
                    child: JourneyMap(
                      walkedColor: AppColors.green,
                      avatarId: profileStore.active?.avatar,
                      sections: [
                        for (var i = 0; i < visible; i++) _section(context, views, i),
                        if (visible < views.length) _teaser(views, visible),
                      ],
                    ),
                  ),
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _BarreHaut(),
                          IntentionBanner(),
                        ],
                      ),
                    ),
                  ),
                  // La lanterne de Papi : en bas à droite, là où arrive le pouce (loin des bulles).
                  Positioned(
                    right: 0,
                    bottom: 96 + MediaQuery.of(context).padding.bottom,
                    child: _LanternePapi(pathLessons: [for (final l in levels) ...l.lessonIds]),
                  ),
                  const Positioned(left: 0, right: 0, bottom: 0, child: _BottomNav()),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Le niveau suivant, dans les nuages : on voit son nom, pas ses étapes.
  MapSection _teaser(List<LevelView> views, int i) {
    final previous = views[i - 1];
    return MapSection(
      title: 'Chapitre ${i + 1} · ${views[i].level.title}',
      subtitle: 'Un nouveau chapitre t\'attend…',
      number: i + 1,
      shortTitle: views[i].level.title,
      locked: true,
      teaser: true,
      note: previous.status == LevelStatus.waitingParent
          ? 'Fais valider tes missions pour l\'ouvrir'
          : 'Réussis le défi pour le découvrir',
      stops: const [],
    );
  }

  MapSection _section(BuildContext context, List<LevelView> views, int i) {
    final v = views[i];
    final previous = i > 0 ? views[i - 1] : null;
    final String? note = switch (v.status) {
      LevelStatus.locked when previous?.status == LevelStatus.waitingParent =>
        'Fais valider tes missions du niveau précédent',
      LevelStatus.locked => 'Termine le niveau précédent',
      LevelStatus.waitingParent =>
        'Défi réussi ! Missions validées : ${v.level.missionsValidated(progressStore.done)} sur ${v.level.missionsNeeded} nécessaires',
      _ => null,
    };
    return MapSection(
      title: 'Chapitre ${i + 1} · ${v.level.title}',
      subtitle: v.level.subtitle,
      number: i + 1,
      shortTitle: v.level.title,
      onOpen: v.status == LevelStatus.locked ? null : () => _ouvrirChapitre(context, v, i + 1),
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

/// Le chapitre, en touchant son panneau : son histoire (avec la voix), où en est l'enfant,
/// ses missions. C'est ici que va le texte qui chargeait le haut de l'écran.
void _ouvrirChapitre(BuildContext context, LevelView view, int number) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [_LevelProgress(view: view, number: number)]),
      ),
    ),
  );
}
