part of '../journey_map.dart';

// Les arrêts du chemin, et ce qui se passe quand on en touche un (ouvrir, revoir, revenir au chemin).

/// Un arrêt sur la carte.
class MapStop {
  const MapStop({
    required this.step,
    required this.state,
    required this.color,
    required this.onTap,
    this.hint,
  });

  final PathStep step;
  final StopState state;
  final Color color;
  final VoidCallback onTap;

  /// Le petit texte sous le titre, s'il faut autre chose que « Commencer », « Terminé »…
  final String? hint;
}

/// Une étape ouverte depuis la bibliothèque, pour la **revoir** : rien ne change sur le chemin,
/// et l'enfant revient à la bibliothèque à la fin. Passée en argument de la route.
class Review {
  const Review(this.id);

  final String id;
}

/// Un groupe d'arrêts précédé d'un arc de jardin et de son panneau (un niveau). Sans titre : pas d'arc.
class MapSection {
  const MapSection({
    required this.stops,
    this.title,
    this.subtitle,
    this.icon,
    this.note,
    this.locked = false,
    this.teaser = false,
    this.number,
    this.shortTitle,
    this.onOpen,
  });

  final List<MapStop> stops;
  final String? title;
  final String? subtitle;
  final IconData? icon;

  /// Message sous la bannière (ex. « Feu vert de Papa ou Maman nécessaire »).
  final String? note;
  final bool locked;

  /// Aperçu du niveau suivant, caché dans les nuages : son nom, sans ses étapes.
  final bool teaser;

  /// Le numéro du chapitre, dans le médaillon du panneau.
  final int? number;

  /// Le nom écrit sur le panneau (« La pousse »).
  final String? shortTitle;

  /// Toucher le panneau : ouvrir le chapitre.
  final VoidCallback? onOpen;
}

/// Après une étape terminée : retour à « Mon chemin » (l'accueil), où l'avatar
/// marche jusqu'à l'étape suivante. Les écrans ouverts entre-temps sont refermés.
void backToPath(BuildContext context) => backToPathWith(Navigator.of(context));

/// Comme [backToPath], avec un navigateur gardé avant une attente.
void backToPathWith(NavigatorState nav) {
  if (!nav.mounted) return;
  var found = false;
  nav.popUntil((route) {
    if (route.settings.name == '/carte') found = true;
    return found || route.isFirst;
  });
  if (!found) nav.pushNamed('/carte');
}

/// Ouvre une étape selon son état : leçon, jeu ou défi.
///
/// Depuis la bibliothèque ([review]) : une étape terminée s'ouvre pour la revoir ; l'étape
/// où en est l'enfant l'attend sur son chemin (on n'avance que sur le chemin).
void openStop(BuildContext context, PathStep step, StopState state,
    {String lockedMessage = 'Termine d\'abord l\'étape précédente pour ouvrir celle-ci.', bool review = false}) {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  if (review && (state == StopState.current || state == StopState.open)) {
    say('Cette étape t\'attend sur ton chemin : on y va !');
    backToPath(context);
    return;
  }
  if (review && state == StopState.done) {
    final nav = Navigator.of(context);
    if (step.lessonId != null) {
      nav.pushNamed('/lecon', arguments: Review(step.lessonId!));
    } else if (step.isAtelier) {
      nav.pushNamed('/atelier', arguments: step.atelier);   // refaire un atelier, pour s'entraîner
    } else if (step.isPause) {
      nav.pushNamed('/jeux/${step.game}');   // sans pause-jeu : la partie ne compte pas sur le chemin
    } else if (step.game == 'ablutions') {
      nav.pushNamed('/jeu', arguments: const Review('ablutions'));
    } else if (step.challengeLevel != null) {
      say('Le défi se revoit sur ton chemin.');
    }
    return;
  }
  switch (state) {
    case StopState.soon:
      say('Cette étape arrive bientôt.');
    case StopState.locked:
      say(lockedMessage);
    case StopState.done:
    case StopState.current:
    case StopState.open:
      if (step.lessonId != null && state != StopState.done && revisions.bloque) {
        // Trois nouvelles leçons sans réviser : d'abord « Je me souviens » (models/revision.dart).
        _avantDeReviser(context);
      } else if (step.lessonId != null) {
        Navigator.of(context).pushNamed('/lecon', arguments: step.lessonId);
      } else if (step.isAtelier) {
        Navigator.of(context).pushNamed('/atelier', arguments: step.atelier);
      } else if (step.isPause) {
        Navigator.of(context).pushNamed('/jeux/${step.game}', arguments: step.pause);
      } else if (step.game == 'ablutions') {
        Navigator.of(context).pushNamed('/jeu');
      } else if (step.challengeLevel != null) {
        Navigator.of(context).pushNamed('/defi', arguments: step.challengeLevel);
      }
  }
}

/// Trois nouvelles leçons sans réviser : la montgolfière « Je me souviens » descend,
/// en grand, et propose 3 questions avant la leçon (au lieu d'un petit texte en bas).
void _avantDeReviser(BuildContext context) {
  final nav = Navigator.of(context);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheet) => SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        decoration: BoxDecoration(color: const Color(0xFFFFF6E6), borderRadius: BorderRadius.circular(28)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: -60, end: 0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutBack,
              builder: (context, y, child) => Transform.translate(offset: Offset(0, y), child: child),
              child: const Montgolfiere(height: 96),
            ),
            const SizedBox(height: 10),
            Text('D\'abord, je me souviens !', textAlign: TextAlign.center, style: titleStyle(24, color: const Color(0xFFB0562A))),
            const SizedBox(height: 4),
            Text('3 petites questions, puis ta leçon.', textAlign: TextAlign.center, style: bodyStyle(16, color: AppColors.muted)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(sheet).pop();
                  nav.pushNamed('/revision');
                },
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE08A5A), shape: const StadiumBorder()),
                child: Text('On y va !', style: bodyStyle(18, weight: FontWeight.w800, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
