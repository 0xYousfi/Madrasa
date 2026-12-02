import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/journey.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/screen_time.dart';
import '../models/tree_stats.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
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
      body: SafeArea(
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
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                  children: [
                    const Center(child: TreeIllustration(flowers: 3, size: Size(64, 72))),
                    const SizedBox(height: 6),
                    Text('Qui joue aujourd\'hui ?',
                        textAlign: TextAlign.center, style: titleStyle(30)),
                    Text('Touche ton dessin',
                        textAlign: TextAlign.center,
                        style: bodyStyle(15, color: AppColors.muted)),
                    const SizedBox(height: 22),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.86,
                      children: [
                        for (final p in profiles)
                          _ProfileCard(
                            profile: p,
                            leaves: stats[p.id]!.leaves,
                            onTap: () => _play(context, p),
                          ),
                        _AddCard(onTap: () => _add(context)),
                      ],
                    ),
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
                      child: OutlinedButton.icon(
                        onPressed: () => _parents(context),
                        icon: const Icon(Icons.lock_outline_rounded),
                        label: const Text('Parents'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          minimumSize: const Size(140, 48),
                          side: const BorderSide(color: AppColors.line, width: 2),
                          textStyle: bodyStyle(15, weight: FontWeight.w800),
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
    );
  }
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
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: AppColors.line, width: 3),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Avatar(id: profile.avatar, size: 92),
                  const SizedBox(height: 8),
                  Text(profile.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle(22)),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.eco_rounded, size: 16, color: AppColors.green),
                      const SizedBox(width: 4),
                      Text('$leaves feuille${leaves > 1 ? 's' : ''}',
                          style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.green)),
                    ],
                  ),
                ],
              ),
            ),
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
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFB9CBBF), width: 3),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(color: AppColors.goodBg, shape: BoxShape.circle),
                  child: const Icon(Icons.add_rounded, size: 34, color: AppColors.green),
                ),
                const SizedBox(height: 8),
                Text('Ajouter un enfant', style: bodyStyle(15, weight: FontWeight.w800)),
              ],
            ),
          ),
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
    WidgetsBinding.instance.addPostFrameCallback((_) => screenTime.useProfile(null));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
