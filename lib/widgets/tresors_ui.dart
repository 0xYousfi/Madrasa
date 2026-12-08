import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/tresors.dart';
import '../theme.dart';
import 'journey_map.dart' show Review;
import 'voix.dart';

/// Les icônes des trésors (champ « icone » de assets/tresors.json).
const iconesTresors = <String, IconData>{
  'abc': Icons.abc_rounded,
  'auto_stories': Icons.auto_stories_rounded,
  'bedtime': Icons.bedtime_rounded,
  'calendar_month': Icons.calendar_month_rounded,
  'directions_walk': Icons.directions_walk_rounded,
  'eco': Icons.eco_rounded,
  'emoji_events': Icons.emoji_events_rounded,
  'event_available': Icons.event_available_rounded,
  'extension': Icons.extension_rounded,
  'favorite': Icons.favorite_rounded,
  'filter_vintage': Icons.filter_vintage_rounded,
  'forest': Icons.forest_rounded,
  'graphic_eq': Icons.graphic_eq_rounded,
  'grass': Icons.grass_rounded,
  'hearing': Icons.hearing_rounded,
  'lightbulb': Icons.lightbulb_rounded,
  'local_florist': Icons.local_florist_rounded,
  'menu_book': Icons.menu_book_rounded,
  'military_tech': Icons.military_tech_rounded,
  'mosque': Icons.mosque_rounded,
  'nature_people': Icons.nature_people_rounded,
  'nightlight': Icons.nightlight_rounded,
  'park': Icons.park_rounded,
  'psychology': Icons.psychology_rounded,
  'psychology_alt': Icons.psychology_alt_rounded,
  'route': Icons.route_rounded,
  'sailing': Icons.sailing_rounded,
  'self_improvement': Icons.self_improvement_rounded,
  'spa': Icons.spa_rounded,
  'star': Icons.star_rounded,
  'timeline': Icons.timeline_rounded,
  'volunteer_activism': Icons.volunteer_activism_rounded,
  'water_drop': Icons.water_drop_rounded,
  'waving_hand': Icons.waving_hand_rounded,
  'yard': Icons.yard_rounded,
};

IconData iconeTresor(String nom) => iconesTresors[nom] ?? Icons.diamond_rounded;

/// Le nom arabe d'un trésor (avec ses voyelles).
TextStyle arabeTresor(double size, {Color color = AppColors.ink}) =>
    GoogleFonts.getFont('Amiri', fontSize: size, color: color, height: 1.6, fontWeight: FontWeight.w700);

const couleurTresor = Color(0xFFB07A10);
const fondTresor = Color(0xFFFFF6DE);

/// Les écrans ouverts qui comptent pour un trésor de découverte.
class TresorsObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final nom = route.settings.name;
    final evenement = switch (nom) {
      '/soir' => 'veillee',
      '/frise' => 'frise',
      '/arbre' => 'arbre',
      '/lecon' when route.settings.arguments is Review => 'revoir',
      _ when nom != null && nom.startsWith('/jeux/') && previousRoute?.settings.name == '/jeux' => 'salle-jeux',
      _ => null,
    };
    if (evenement != null) tresors.noter(evenement, parJour: evenement == 'veillee');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute?.settings.name == '/carte') tresors.rappeler();
  }
}

/// Sur l'accueil : annonce les trésors trouvés, un à la fois, avec la voix.
class TresorAnnonceur extends StatefulWidget {
  const TresorAnnonceur({super.key, required this.child});

  final Widget child;

  @override
  State<TresorAnnonceur> createState() => _TresorAnnonceurState();
}

class _TresorAnnonceurState extends State<TresorAnnonceur> {
  bool _ouvert = false;

  @override
  void initState() {
    super.initState();
    tresors.addListener(_peutEtre);
    WidgetsBinding.instance.addPostFrameCallback((_) => _peutEtre());
  }

  @override
  void dispose() {
    tresors.removeListener(_peutEtre);
    super.dispose();
  }

  Future<void> _peutEtre() async {
    final id = tresors.prochaineAnnonce;
    // Seulement quand l'accueil est devant les yeux de l'enfant (pas pendant une leçon).
    if (_ouvert || id == null || !mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final (_, tous) = await TresorsStore.catalogue();
    final t = tous.where((x) => x.id == id).firstOrNull;
    if (!mounted) return;
    if (t == null) {
      tresors.annonce(id);
      return;
    }
    _ouvert = true;
    HapticFeedback.mediumImpact();
    Voix.jouer([t.voixAnnonce]);
    await showDialog<void>(context: context, builder: (_) => _Annonce(tresor: t));
    _ouvert = false;
    tresors.annonce(id);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Annonce extends StatelessWidget {
  const _Annonce({required this.tresor});

  final Tresor tresor;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tu as trouvé un trésor !', textAlign: TextAlign.center, style: titleStyle(22, color: couleurTresor)),
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, s, child) => Transform.scale(scale: s, child: child),
              child: Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(color: fondTresor, shape: BoxShape.circle),
                child: Icon(iconeTresor(tresor.icone), size: 52, color: couleurTresor),
              ),
            ),
            const SizedBox(height: 10),
            Text(tresor.ar, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: arabeTresor(26)),
            Text(tresor.fr, textAlign: TextAlign.center, style: titleStyle(20)),
            const SizedBox(height: 16),
            Row(
              children: [
                VoiceButton(chemins: [tresor.voixAnnonce], color: couleurTresor),
                const SizedBox(width: 10),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed('/tresors');
                    },
                    child: Text('Mes trésors', style: bodyStyle(15, color: couleurTresor)),
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.green),
                  child: const Text('Super !'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
