import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/journey.dart';
import '../models/missions.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/screen_time.dart';
import '../models/tree_stats.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/niche.dart';
import '../widgets/repere_parent.dart';
import '../widgets/tree.dart';
import 'parent_gate.dart';

/// « Qui joue aujourd'hui ? » : l'enfant touche son dessin. Premier écran de l'appli.
class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  Future<void> _play(BuildContext context, ChildProfile p) async {
    profileStore.select(p.id);
    await progressStore.useProfile(p.id);
    screenTime.useProfile(p.id);
    appState.childName = p.name;
    if (context.mounted) Navigator.of(context).pushReplacementNamed('/carte');
  }

  Future<void> _add(BuildContext context) async {
    if (!await openParentGate(context)) return;
    if (context.mounted) await Navigator.of(context).pushNamed('/profil/nouveau');
  }

  Future<void> _parents(BuildContext context) async {
    if (!await openParentGate(context)) return;
    if (context.mounted) await Navigator.of(context).pushNamed('/parents');
  }

  @override
  Widget build(BuildContext context) {
    return _EndSession(
      child: Scaffold(
      // Le ciel et les collines du jardin (maquette 18).
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD7ECFA), Color(0xFFEAF5E1)],
            stops: [0, 0.5],
          ),
        ),
        child: CustomPaint(
          painter: const _Collines(),
          child: SafeArea(
        child: FutureBuilder<List<Level>>(
          future: JourneyRepository.levels(),
          builder: (context, snap) {
            final levels = snap.data ?? const <Level>[];
            return ListenableBuilder(
              listenable: Listenable.merge([profileStore, progressStore]),
              builder: (context, _) {
                final profiles = profileStore.profiles;
                if (profiles.isEmpty) return _Welcome(onStart: () => _add(context));
                final prefs = progressStore.prefs;
                final stats = {
                  for (final p in profiles)
                    p.id: prefs == null
                        ? TreeStats.empty
                        : TreeStats.of(levels, ProgressStore.doneOf(prefs, p.id)),
                };
                final family = stats.values.fold<int>(0, (n, s) => n + s.leaves);
                // Le repère du parent : les missions de toute la famille s'accumulent.
                final relance = RelanceParent.famille([
                  for (final p in profiles) prefs == null ? RelanceParent.rien : RelanceParent.duProfil(prefs, p.id),
                ]);
                final signal = relance.aRelancer(DateTime.now());
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                  children: [
                    const SizedBox(height: 40),
                    Text('Qui joue aujourd\'hui ?',
                        textAlign: TextAlign.center, style: titleStyle(30)),
                    Text('Touche ton dessin',
                        textAlign: TextAlign.center,
                        style: bodyStyle(15, color: AppColors.muted)),
                    const SizedBox(height: 22),
                    // Une seule carte reste au centre ; deux par rang ensuite.
                    LayoutBuilder(builder: (context, box) {
                      final w = (box.maxWidth - 14) / 2;
                      return Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (final p in profiles)
                            SizedBox(
                              width: w,
                              height: w / 0.68,
                              child: _ProfileCard(
                                profile: p,
                                leaves: stats[p.id]!.leaves,
                                onTap: () => _play(context, p),
                              ),
                            ),
                        ],
                      );
                    }),
                    const SizedBox(height: 8),
                    Center(child: _AddCard(onTap: () => _add(context))),
                    const SizedBox(height: 20),
                    if (profiles.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.goodBg,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.park_rounded, color: AppColors.green, size: 30),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Le jardin de la famille : $family feuille${family > 1 ? 's' : ''}, ensemble !',
                                style: bodyStyle(14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    Center(
                      child: _AvecRepere(
                        n: signal ? relance.enAttente : 0,
                        semantique: signal ? 'Parents : ${relance.phrase}' : null,
                        child: OutlinedButton.icon(
                          onPressed: () => _parents(context),
                          icon: const Icon(Icons.lock_outline_rounded),
                          label: const Text('Parents'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            backgroundColor: Colors.white.withValues(alpha: 0.75),
                            minimumSize: const Size(140, 48),
                            side: const BorderSide(color: AppColors.line, width: 2),
                            textStyle: bodyStyle(15, weight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
        ),
      ),
    ),
    );
  }
}

/// Les collines du jardin, en bas de l'écran.
class _Collines extends CustomPainter {
  const _Collines();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    for (final (y, c) in [(h * 0.66, const Color(0xFFDDEFC8)), (h * 0.78, const Color(0xFFB5DE98)), (h * 0.9, const Color(0xFF8ECB6E))]) {
      canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(w * 0.3, y - 50, w * 0.55, y - 10)
            ..quadraticBezierTo(w * 0.8, y + 20, w, y - 20)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(covariant _Collines old) => false;
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.leaves, required this.onTap});

  final ChildProfile profile;
  final int leaves;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Jouer avec le profil de ${profile.name}, $leaves feuilles',
      child: GestureDetector(
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            children: [
              NicheTresor(
                icone: Icons.star_rounded,
                trouve: true,
                largeur: 150,
                hauteur: 168,
                child: Avatar(id: profile.avatar, size: 92),
              ),
              Transform.translate(
                offset: const Offset(0, -14),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFC98E52), Color(0xFFA06A34)]),
                    border: Border.all(color: const Color(0xFF6F4520), width: 2),
                  ),
                  child: Text(profile.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle(20, color: const Color(0xFFFFF6E6))),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.eco_rounded, size: 16, color: AppColors.green),
                    const SizedBox(width: 4),
                    Text('$leaves feuille${leaves > 1 ? 's' : ''}',
                        style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.green)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddCard extends StatelessWidget {
  const _AddCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ajouter un enfant',
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add_rounded, size: 26),
        label: const Text('Ajouter un enfant'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          foregroundColor: AppColors.green,
          backgroundColor: Colors.white.withValues(alpha: 0.7),
          side: const BorderSide(color: Color(0xFF8FA39C), width: 2.5),
          shape: const StadiumBorder(),
          textStyle: bodyStyle(16, weight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// Premier lancement : aucun profil encore.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
      child: Column(
        children: [
          const Spacer(),
          const TreeIllustration(flowers: 5, size: Size(150, 170)),
          const SizedBox(height: 18),
          Text('Les Explorateurs', textAlign: TextAlign.center, style: titleStyle(34)),
          const SizedBox(height: 8),
          Text(
            'Bienvenue ! Un parent crée d\'abord l\'espace de la famille : un code parent, puis un profil par enfant.',
            textAlign: TextAlign.center,
            style: bodyStyle(16, color: AppColors.muted),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                textStyle: titleStyle(22, color: Colors.white),
              ),
              child: const Text('Commencer'),
            ),
          ),
          const SizedBox(height: 10),
          Text('Tout reste sur cet appareil.',
              textAlign: TextAlign.center, style: bodyStyle(13, color: AppColors.muted)),
        ],
      ),
    );
  }
}

/// Sur « Qui joue ? », personne ne joue : le temps d'écran ne compte pas.
/// Seulement si cet écran est vraiment au-dessus : sur le web, un rechargement de #/carte
/// construit aussi « Qui joue ? » en dessous, et l'enfant continue de jouer (son temps compte).
class _EndSession extends StatefulWidget {
  const _EndSession({required this.child});

  final Widget child;

  @override
  State<_EndSession> createState() => _EndSessionState();
}

class _EndSessionState extends State<_EndSession> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent ?? true) screenTime.useProfile(null);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Le bouton « Parents » avec son repère quand des missions s'accumulent (models/missions.dart).
class _AvecRepere extends StatelessWidget {
  const _AvecRepere({required this.n, required this.child, this.semantique});

  final int n;
  final String? semantique;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (n == 0) return child;
    return Semantics(label: semantique, child: RepereParent(n: n, child: child));
  }
}
