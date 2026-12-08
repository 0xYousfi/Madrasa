import 'package:flutter/material.dart';

import '../models/tresors.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tresors_ui.dart';
import '../widgets/voix.dart';

/// « Mes trésors » : par famille, les trésors trouvés (en couleur) et ceux qui attendent (en ombre).
/// Toucher un trésor : son nom, comment le trouver (avec la voix), et « J'y vais » pour les découvertes.
class TresorsScreen extends StatefulWidget {
  const TresorsScreen({super.key});

  @override
  State<TresorsScreen> createState() => _TresorsScreenState();
}

class _TresorsScreenState extends State<TresorsScreen> {
  final _catalogue = TresorsStore.catalogue();

  @override
  void initState() {
    super.initState();
    // Les trésors comptent aussi ce que l'enfant a fait avant leur arrivée.
    tresors.verifier();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<(List<Famille>, List<Tresor>)>(
          future: _catalogue,
          builder: (context, snap) {
            final data = snap.data;
            if (data == null) {
              return const Center(child: CircularProgressIndicator(color: AppColors.green));
            }
            final (familles, tous) = data;
            return ListenableBuilder(
              listenable: tresors,
              builder: (context, _) {
                final gagnes = tresors.gagnes;
                final n = tous.where((t) => gagnes.containsKey(t.id)).length;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  children: [
                    Row(
                      children: [
                        const RoundBackButton(),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Mes trésors', style: titleStyle(24)),
                              Text('$n trouvés sur ${tous.length}', style: bodyStyle(14, color: AppColors.muted)),
                            ],
                          ),
                        ),
                        Text('كُنُوزِي', textDirection: TextDirection.rtl, style: arabeTresor(24, color: couleurTresor)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Touche un trésor pour savoir comment le trouver.',
                        style: bodyStyle(14, color: AppColors.muted)),
                    for (final f in familles) ...[
                      const SizedBox(height: 18),
                      Text(f.titre, style: bodyStyle(16, weight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.78,
                        children: [
                          for (final t in tous.where((t) => t.famille == f.id))
                            _Case(tresor: t, trouve: gagnes.containsKey(t.id), prefere: tresors.prefere == t.id),
                        ],
                      ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Case extends StatelessWidget {
  const _Case({required this.tresor, required this.trouve, required this.prefere});

  final Tresor tresor;
  final bool trouve;
  final bool prefere;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${tresor.fr}${trouve ? ', trouvé' : ', à trouver'}',
      child: Material(
        color: trouve ? fondTresor : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: prefere ? couleurTresor : AppColors.line, width: prefere ? 2.5 : 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _detail(context, tresor, trouve),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(iconeTresor(tresor.icone), size: 34, color: trouve ? couleurTresor : const Color(0xFFC3CEC7)),
                const SizedBox(height: 2),
                Text(tresor.ar,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: arabeTresor(14, color: trouve ? AppColors.ink : AppColors.muted)),
                Text(tresor.fr,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(12, color: trouve ? AppColors.ink : AppColors.muted, height: 1.15)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _date(String jour) {
  const mois = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre',
    'novembre', 'décembre'];
  final d = DateTime.tryParse(jour);
  return d == null ? '' : '${d.day} ${mois[d.month - 1]} ${d.year}';
}

void _detail(BuildContext context, Tresor t, bool trouve) {
  Voix.jouer([if (trouve) t.voixAnnonce else t.voixComment]);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(color: trouve ? fondTresor : AppColors.ground, shape: BoxShape.circle),
              child: Icon(iconeTresor(t.icone), size: 42, color: trouve ? couleurTresor : const Color(0xFFA9B7AE)),
            ),
            const SizedBox(height: 6),
            Text(t.ar, textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: arabeTresor(24)),
            Text(t.fr, textAlign: TextAlign.center, style: titleStyle(20)),
            const SizedBox(height: 8),
            Text(trouve ? 'Trouvé le ${_date(tresors.gagnes[t.id] ?? '')}.' : t.comment,
                textAlign: TextAlign.center, style: bodyStyle(16, color: AppColors.muted)),
            const SizedBox(height: 16),
            Row(
              children: [
                VoiceButton(chemins: [if (trouve) t.voixAnnonce, t.voixComment], color: couleurTresor),
                const Spacer(),
                if (trouve)
                  FilledButton.icon(
                    onPressed: () {
                      tresors.choisirPrefere(tresors.prefere == t.id ? null : t.id);
                      Navigator.of(sheet).pop();
                    },
                    icon: Icon(tresors.prefere == t.id ? Icons.star_outline_rounded : Icons.star_rounded),
                    label: Text(tresors.prefere == t.id ? 'Ne plus le montrer' : 'Mon préféré'),
                    style: FilledButton.styleFrom(backgroundColor: couleurTresor),
                  )
                else if (t.lien != null)
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheet).pop();
                      if (t.lien == '/carte') {
                        Navigator.of(context).popUntil((r) => r.settings.name == '/carte' || r.isFirst);
                      } else {
                        Navigator.of(context).pushNamed(t.lien!);
                      }
                    },
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text("J'y vais"),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.green),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
