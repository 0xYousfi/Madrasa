import 'package:flutter/material.dart';

import '../models/tresors.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/niche.dart';
import '../widgets/tresors_ui.dart';
import '../widgets/voix.dart';

part 'tresors/vitrine.dart';

/// « Mes trésors » : la salle aux trésors (maquette 5).
///
/// En haut, le trésor préféré sous la lumière (ou le dernier trouvé), avec son nom arabe et
/// sa voix. Puis une famille à la fois (des onglets), ses trésors dans des niches posées sur
/// des étagères. Toucher un trésor : son nom, comment le trouver, « Mon préféré ».
class TresorsScreen extends StatefulWidget {
  const TresorsScreen({super.key});

  @override
  State<TresorsScreen> createState() => _TresorsScreenState();
}

class _TresorsScreenState extends State<TresorsScreen> {
  final _catalogue = TresorsStore.catalogue();
  String? _famille;

  @override
  void initState() {
    super.initState();
    // Les trésors comptent aussi ce que l'enfant a fait avant leur arrivée.
    tresors.verifier();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF2),
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF3DC), Color(0xFFFFFBF2)]),
              ),
              child: CustomPaint(painter: ZelligePainter()),
            ),
          ),
          SafeArea(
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
                  builder: (context, _) => _salle(context, familles, tous),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _salle(BuildContext context, List<Famille> familles, List<Tresor> tous) {
    final gagnes = tresors.gagnes;
    final n = tous.where((t) => gagnes.containsKey(t.id)).length;
    final famille = _famille ?? familles.first.id;
    final ici = tous.where((t) => t.famille == famille).toList();
    // Sous la lumière : le préféré, sinon le dernier trésor trouvé.
    Tresor? vedette = tous.where((t) => t.id == tresors.prefere && gagnes.containsKey(t.id)).firstOrNull;
    if (vedette == null) {
      final trouves = tous.where((t) => gagnes.containsKey(t.id)).toList()
        ..sort((a, b) => (gagnes[b.id] ?? '').compareTo(gagnes[a.id] ?? ''));
      vedette = trouves.firstOrNull;
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            const RoundBackButton(),
            const SizedBox(width: 12),
            Expanded(child: Text('Mes trésors', style: titleStyle(26))),
            Text('كُنُوزِي', textDirection: TextDirection.rtl, style: arabeTresor(28, color: couleurTresor)),
          ],
        ),
        const SizedBox(height: 12),
        _Vedette(tresor: vedette, prefere: vedette != null && vedette.id == tresors.prefere),
        const SizedBox(height: 14),
        // Les familles : une à la fois, pour ne pas charger l'écran.
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final f in familles)
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 4),
                  child: _Onglet(
                    titre: f.titre,
                    compte: '${tous.where((t) => t.famille == f.id && gagnes.containsKey(t.id)).length}'
                        '/${tous.where((t) => t.famille == f.id).length}',
                    actif: f.id == famille,
                    onTap: () => setState(() => _famille = f.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Les niches, trois par étagère.
        for (var r = 0; r < ici.length; r += 3) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var k = r; k < r + 3; k++)
                k < ici.length
                    ? _Case(tresor: ici[k], trouve: gagnes.containsKey(ici[k].id), prefere: tresors.prefere == ici[k].id)
                    : const SizedBox(width: 104),
            ],
          ),
          Container(
            height: 12,
            margin: const EdgeInsets.only(top: 2, bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: const LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFC98E52), Color(0xFF9A6230)]),
              boxShadow: const [BoxShadow(color: Color(0x405A320A), blurRadius: 8, offset: Offset(0, 5))],
            ),
          ),
        ],
        const SizedBox(height: 4),
        // En bas, le compte, discret : le coffre se remplit.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: AppColors.sunBg, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              const Icon(Icons.inventory_2_rounded, color: couleurTresor, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$n trésor${n > 1 ? 's' : ''} trouvé${n > 1 ? 's' : ''}',
                        style: bodyStyle(16, weight: FontWeight.w800, color: AppColors.sunInk)),
                    const SizedBox(height: 4),
                    ProgressBar(value: tous.isEmpty ? 0 : n / tous.length, color: AppColors.sun, height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Une niche : le trésor, sa plaque dorée avec son nom arabe, son nom en français dessous.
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
      child: GestureDetector(
        onTap: () => _detail(context, tresor, trouve),
        child: ExcludeSemantics(
          child: SizedBox(
            width: 104,
            child: Column(
              children: [
                NicheTresor(icone: iconeTresor(tresor.icone), trouve: trouve, favori: prefere),
                Transform.translate(
                  offset: const Offset(0, -12),
                  child: PlaqueDoree(texte: tresor.ar, vide: !trouve),
                ),
                Transform.translate(
                  offset: const Offset(0, -7),
                  child: Text(trouve ? tresor.fr : 'À trouver',
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(13, weight: FontWeight.w800, color: trouve ? const Color(0xFF5A3A00) : const Color(0xFF8FA39C), height: 1.1)),
                ),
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
