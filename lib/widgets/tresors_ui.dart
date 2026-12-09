import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/tresors.dart';
import '../theme.dart';
import 'journey_map.dart' show Review;
import 'niche.dart';
import 'voix.dart';

/// Les icônes des trésors (champ « icone » de assets/tresors.json). Règle de l'appli : aucune
/// personne, aucun visage, aucune main ; les noms gardent ceux de Material, l'icône montrée est un objet.
const iconesTresors = <String, IconData>{
  'abc': Icons.abc_rounded,
  'auto_stories': Icons.auto_stories_rounded,
  'bedtime': Icons.bedtime_rounded,
  'calendar_month': Icons.calendar_month_rounded,
  'directions_walk': Icons.flag_rounded,
  'eco': Icons.eco_rounded,
  'emoji_events': Icons.emoji_events_rounded,
  'event_available': Icons.event_available_rounded,
  'extension': Icons.extension_rounded,
  'favorite': Icons.favorite_rounded,
  'filter_vintage': Icons.filter_vintage_rounded,
  'forest': Icons.forest_rounded,
  'graphic_eq': Icons.graphic_eq_rounded,
  'grass': Icons.grass_rounded,
  'hearing': Icons.graphic_eq_rounded,
  'lightbulb': Icons.lightbulb_rounded,
  'local_florist': Icons.local_florist_rounded,
  'menu_book': Icons.menu_book_rounded,
  'military_tech': Icons.military_tech_rounded,
  'mosque': Icons.mosque_rounded,
  'nature_people': Icons.nature_rounded,
  'nightlight': Icons.nightlight_rounded,
  'park': Icons.park_rounded,
  'psychology': Icons.lightbulb_circle_rounded,
  'psychology_alt': Icons.tips_and_updates_rounded,
  'route': Icons.route_rounded,
  'sailing': Icons.sailing_rounded,
  'self_improvement': Icons.wb_twilight_rounded,
  'spa': Icons.spa_rounded,
  'star': Icons.star_rounded,
  'timeline': Icons.timeline_rounded,
  'volunteer_activism': Icons.card_giftcard_rounded,
  'water_drop': Icons.water_drop_rounded,
  'waving_hand': Icons.forum_rounded,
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
    if (route is PageRoute) {
      courante = nom;
    } else {
      fenetres++;
    }
    calme = false;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) {
      if (previousRoute is PageRoute) TresorsObserver.courante = previousRoute.settings.name;
    } else if (TresorsObserver.fenetres > 0) {
      TresorsObserver.fenetres--;
    }
    TresorsObserver.calme = false;
    tresors.rappeler();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute is PageRoute) TresorsObserver.courante = newRoute.settings.name;
    TresorsObserver.calme = false;
    tresors.rappeler();
  }

  /// L'écran devant les yeux de l'enfant, et les fenêtres (feuilles, dialogues) ouvertes dessus.
  static String? courante;
  static int fenetres = 0;

  /// Une activité vient de finir (fin d'atelier, de jeu, de révision) : on peut annoncer.
  static bool calme = false;

  /// Les écrans où l'on peut annoncer un trésor tout de suite (pas au milieu d'un exercice).
  static const calmes = {'/carte', '/tresors', '/bibliotheque', '/arbre', '/univers', '/frise', '/papi', '/jeux'};

  static bool get peutAnnoncer => fenetres == 0 && (calme || calmes.contains(courante));
}

/// Une activité vient de finir (fin d'atelier, de jeu, de révision, de leçon) : le trésor gagné
/// s'annonce maintenant, sans attendre le retour sur le chemin.
void tresorsMomentCalme() {
  TresorsObserver.calme = true;
  tresors.rappeler();
}

/// Au-dessus de tous les écrans : annonce les trésors trouvés, un à la fois, avec la voix,
/// dès que l'enfant est sur un écran calme (le chemin, la bibliothèque…) ou qu'une activité
/// vient de finir. Au milieu d'un exercice, ou sous une fenêtre ouverte, on attend un peu.
class TresorAnnonceur extends StatefulWidget {
  const TresorAnnonceur({super.key, required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<TresorAnnonceur> createState() => _TresorAnnonceurState();
}

class _TresorAnnonceurState extends State<TresorAnnonceur> {
  bool _ouvert = false;
  Timer? _attente;

  @override
  void initState() {
    super.initState();
    tresors.addListener(_peutEtre);
    WidgetsBinding.instance.addPostFrameCallback((_) => _peutEtre());
  }

  @override
  void dispose() {
    _attente?.cancel();
    tresors.removeListener(_peutEtre);
    super.dispose();
  }

  Future<void> _peutEtre() async {
    final id = tresors.prochaineAnnonce;
    if (_ouvert || id == null || !mounted) return;
    final nav = widget.navigatorKey.currentState;
    if (nav == null || !TresorsObserver.peutAnnoncer) {
      // Pas maintenant : on revérifie dans un instant (sans rien perdre).
      _attente?.cancel();
      _attente = Timer(const Duration(seconds: 2), _peutEtre);
      return;
    }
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
    await nav.push(PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, __, ___) => AnnonceTresor(tresor: t),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
    _ouvert = false;
    tresors.annonce(id);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Un trésor trouvé (maquette 6) : la même niche que la salle aux trésors, en grand.
/// Elle s'ouvre, le trésor monte dans la lumière, puis la plaque dorée glisse avec son nom
/// arabe. Derrière, des rayons tournent lentement et des étincelles brillent.
class AnnonceTresor extends StatefulWidget {
  const AnnonceTresor({super.key, required this.tresor});

  final Tresor tresor;

  @override
  State<AnnonceTresor> createState() => _AnnonceTresorState();
}

class _AnnonceTresorState extends State<AnnonceTresor> with TickerProviderStateMixin {
  late final AnimationController _entree =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  late final AnimationController _rayons = AnimationController(vsync: this, duration: const Duration(seconds: 16));
  bool _demarre = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_demarre) return;
    _demarre = true;
    if (MediaQuery.of(context).disableAnimations) {
      _entree.value = 1;
    } else {
      _rayons.repeat();
    }
  }

  @override
  void dispose() {
    _entree.dispose();
    _rayons.dispose();
    super.dispose();
  }

  double _phase(double debut, double fin, [Curve courbe = Curves.easeOut]) =>
      courbe.transform(((_entree.value - debut) / (fin - debut)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final t = widget.tresor;
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.28),
            radius: 1.1,
            colors: [Color(0xFF2F6F62), vertProfond, Color(0xFF143832)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: ZelligePainter(couleur: Color(0xFFFFE7A0), opacite: 0.07))),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                child: AnimatedBuilder(
                  animation: Listenable.merge([_entree, _rayons]),
                  builder: (context, _) {
                    final ouvre = _phase(0, 0.3);
                    final monte = _phase(0.2, 0.7, Curves.easeOutBack);
                    final plaque = _phase(0.55, 1);
                    return Column(
                      children: [
                        Text('TU AS TROUVÉ UN TRÉSOR !',
                            textAlign: TextAlign.center,
                            style: bodyStyle(15, weight: FontWeight.w800, color: const Color(0xFFFFD25A))
                                .copyWith(letterSpacing: 1.2)),
                        const Spacer(),
                        SizedBox(
                          width: 320,
                          height: 320,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Positioned.fill(
                                child: Transform.rotate(
                                  angle: _rayons.value * 2 * math.pi,
                                  child: const CustomPaint(painter: _RayonsPainter()),
                                ),
                              ),
                              Transform(
                                alignment: Alignment.bottomCenter,
                                transform: Matrix4.diagonal3Values(1, ouvre, 1),
                                child: NicheTresor(
                                  icone: iconeTresor(t.icone),
                                  trouve: true,
                                  largeur: 196,
                                  hauteur: 256,
                                  lumiere: ouvre,
                                  child: Opacity(
                                    opacity: monte.clamp(0.0, 1.0),
                                    child: Transform.translate(
                                      offset: Offset(0, 60 * (1 - monte)),
                                      child: Transform.scale(
                                        scale: 0.5 + 0.5 * monte,
                                        child: Icon(iconeTresor(t.icone), size: 110, color: brunTresor),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(0, -20 + 16 * (1 - plaque)),
                          child: Opacity(
                            opacity: plaque,
                            child: PlaqueDoree(texte: t.ar, largeur: 280, taille: 32),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(t.fr, textAlign: TextAlign.center, style: titleStyle(28, color: Colors.white)),
                            ),
                            const SizedBox(width: 12),
                            VoiceButton(chemins: [t.voixAnnonce], color: const Color(0xFFFFD25A), size: 44, label: 'Écouter son nom'),
                          ],
                        ),
                        const Spacer(flex: 2),
                        Row(
                          children: [
                            Expanded(
                              flex: 10,
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pushNamed('/tresors');
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(58),
                                  side: const BorderSide(color: Color(0x59FFFFFF), width: 2),
                                  shape: const StadiumBorder(),
                                ),
                                child: Text('Ma vitrine', style: bodyStyle(17, weight: FontWeight.w800, color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 13,
                              child: FilledButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(58),
                                  backgroundColor: AppColors.sun,
                                  shape: const StadiumBorder(),
                                ),
                                child: Text('Super !', style: bodyStyle(19, weight: FontWeight.w800, color: AppColors.sunText)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Huit rayons dorés, très légers.
class _RayonsPainter extends CustomPainter {
  const _RayonsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final p = Paint()..color = const Color(0x21FFD25A);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a - 0.07) * r, c.dy + math.sin(a - 0.07) * r)
        ..lineTo(c.dx + math.cos(a + 0.07) * r, c.dy + math.sin(a + 0.07) * r)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant _RayonsPainter old) => false;
}
