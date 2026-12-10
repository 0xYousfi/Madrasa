part of '../home_screen.dart';

// La barre du haut, posée sur le jardin : l'enfant, « Je me souviens » (la montgolfière),
// ses trésors, ses bonnes actions, et le cadenas des parents, discret.

class _BarreHaut extends StatelessWidget {
  const _BarreHaut();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          // Toucher son dessin : revenir à « Qui joue ? » pour changer d'enfant.
          Semantics(
            button: true,
            label: 'Changer de profil',
            child: GestureDetector(
              onTap: () => Navigator.of(context).pushReplacementNamed('/'),
              child: Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0xFFBFD9C3), offset: Offset(0, 3))],
                ),
                child: profileStore.active != null
                    ? Avatar(id: profileStore.active!.avatar, size: 40)
                    : const Icon(Icons.eco_rounded, color: AppColors.green),
              ),
            ),
          ),
          const Spacer(),
          const _Souvenirs(),
          const _MesTresors(),
          const SizedBox(width: 6),
          ListenableBuilder(
            listenable: progressStore,
            builder: (context, _) {
              // Les missions validées par Papa ou Maman : un nombre qui monte, jamais une dette.
              final n = bonnesActions(progressStore);
              return _Pastille(
                label: 'Mes bonnes actions : $n',
                encre: const Color(0xFFB4232A),
                ombre: const Color(0xFFF0C9C9),
                icone: const Icon(Icons.favorite_rounded, size: 22, color: Color(0xFFD8484E)),
                texte: n > 0 ? '$n' : null,
                onTap: () => showMissionOfDay(context),
              );
            },
          ),
          const SizedBox(width: 6),
          ListenableBuilder(
            listenable: progressStore,
            builder: (context, _) {
              // Le repère du parent : des missions s'accumulent (models/missions.dart).
              final relance = RelanceParent.duStore(progressStore);
              final signal = relance.aRelancer(DateTime.now());
              final bouton = Semantics(
                button: true,
                label: signal ? 'Espace parents : ${relance.phrase}' : 'Espace parents',
                child: GestureDetector(
                  onTap: () async {
                    if (await openParentGate(context) && context.mounted) {
                      await Navigator.of(context).pushNamed('/parents');
                    }
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.65), shape: BoxShape.circle),
                    child: const Icon(Icons.lock_outline_rounded, size: 17, color: AppColors.muted),
                  ),
                ),
              );
              return signal ? RepereParent(n: relance.enAttente, child: bouton) : bouton;
            },
          ),
        ],
      ),
    );
  }
}

/// Une pastille blanche de la barre du haut (même forme pour toutes).
class _Pastille extends StatelessWidget {
  const _Pastille({
    required this.label,
    required this.icone,
    required this.onTap,
    this.texte,
    this.encre = AppColors.sunInk,
    this.ombre = const Color(0xFFE7D2B0),
    this.fond = Colors.white,
  });

  final String label;
  final Widget icone;
  final String? texte;
  final VoidCallback onTap;
  final Color encre;
  final Color ombre;
  final Color fond;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: ExcludeSemantics(
          child: Container(
            height: 44,
            constraints: const BoxConstraints(minWidth: 44),
            padding: EdgeInsets.symmetric(horizontal: texte == null ? 10 : 11),
            decoration: BoxDecoration(
              color: fond,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [BoxShadow(color: ombre, offset: const Offset(0, 3))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icone,
                if (texte != null) ...[
                  const SizedBox(width: 5),
                  Text(texte!, style: bodyStyle(16, weight: FontWeight.w800, color: encre)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « Je me souviens » : une petite montgolfière en patchwork, à côté des trésors, toujours là.
/// Quand il faut réviser pour avancer, sa pastille se colore et la montgolfière flotte.
class _Souvenirs extends StatefulWidget {
  const _Souvenirs();

  @override
  State<_Souvenirs> createState() => _SouvenirsState();
}

class _SouvenirsState extends State<_Souvenirs> with SingleTickerProviderStateMixin {
  late final AnimationController _flotte =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void dispose() {
    _flotte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([revisions, progressStore]),
      builder: (context, _) {
        // Toujours là, à la même place (elle ne disparaît plus en avançant) : avec « 3 » quand
        // des souvenirs attendent, colorée et flottante quand le chemin attend une révision.
        final attend = revisions.montrerBulle();
        final bloque = revisions.bloque;
        final reduit = MediaQuery.of(context).disableAnimations;
        if (bloque && !reduit && !_flotte.isAnimating) {
          _flotte.repeat(reverse: true);
        } else if ((!bloque || reduit) && _flotte.isAnimating) {
          _flotte.stop();
        }
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: _Pastille(
            label: bloque
                ? 'Pour continuer ton chemin, je me souviens : 3 questions'
                : (attend ? 'Je me souviens : 3 questions de tes leçons' : 'Je me souviens : rien à réviser pour l\'instant'),
            encre: const Color(0xFFB0562A),
            ombre: bloque ? const Color(0xFFE39A5A) : const Color(0xFFF2D2BC),
            fond: bloque ? const Color(0xFFFFE3C2) : Colors.white,
            icone: AnimatedBuilder(
              animation: _flotte,
              builder: (context, child) =>
                  Transform.translate(offset: Offset(0, -4 * Curves.easeInOut.transform(_flotte.value)), child: child),
              child: const Montgolfiere(height: 30),
            ),
            texte: attend ? '3' : null,
            onTap: () => Navigator.of(context).pushNamed('/revision'),
          ),
        );
      },
    );
  }
}

/// Mes trésors : le trésor préféré (ou un diamant) et combien l'enfant en a trouvé.
class _MesTresors extends StatelessWidget {
  const _MesTresors();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tresors,
      builder: (context, _) => FutureBuilder(
        future: TresorsStore.catalogue(),
        builder: (context, snap) {
          final prefere = snap.data?.$2.where((t) => t.id == tresors.prefere).firstOrNull;
          final n = tresors.gagnes.length;
          return _Pastille(
            label: prefere == null ? 'Mes trésors : $n' : 'Mes trésors : $n, mon préféré : ${prefere.fr}',
            encre: AppColors.sunInk,
            icone: Icon(prefere == null ? Icons.diamond_rounded : iconeTresor(prefere.icone),
                size: 22, color: AppColors.sun),
            texte: '$n',
            onTap: () => Navigator.of(context).pushNamed('/tresors'),
          );
        },
      ),
    );
  }
}
