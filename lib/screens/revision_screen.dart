import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../models/atelier.dart';
import '../models/revision.dart';
import '../models/revision_seance.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/je_dis.dart';
import '../widgets/question_choix.dart';
import '../widgets/tracage.dart';
import '../widgets/voix.dart';

part 'revision/ordre.dart';

/// « Je me souviens » : 3 questions de leçons déjà faites, puis un bonus (« Écoute et
/// retrouve » ou « Remets dans l'ordre »), tout en voix. La question et les réponses sont
/// lues dès qu'elles s'affichent ; le retour est dit après chaque réponse. Pas de note :
/// une erreur fait seulement revenir la leçon plus tôt (models/revision.dart).
class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key});

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

const _bleu = Color(0xFF3558A8);

class _RevisionScreenState extends State<RevisionScreen> {
  late final Future<SeanceRevision> _seance = SeanceRevision.preparer();
  int _index = 0;
  bool _fini = false;
  int _justes = 0;

  @override
  void dispose() {
    Voix.arreter();
    super.dispose();
  }

  void _suivant(SeanceRevision s, {required bool juste}) {
    if (juste) _justes++;
    if (_index + 1 >= s.taille) {
      revisions.terminer();
      setState(() => _fini = true);
      Voix.jouer([Voix.bravo()]);
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
        child: FutureBuilder<SeanceRevision>(
          future: _seance,
          builder: (context, snap) {
            final s = snap.data;
            if (s == null) return const Center(child: CircularProgressIndicator());
            if (s.taille == 0) {
              WidgetsBinding.instance.addPostFrameCallback((_) => revisions.terminer());
              return _fin(context, 'Rien à réviser pour l\'instant : continue ton chemin !');
            }
            if (_fini) {
              return _fin(
                  context,
                  _justes == s.taille
                      ? 'Bravo, tu te souviens de tout ! Ton chemin continue.'
                      : 'Révision faite ! Les questions difficiles reviendront bientôt, pour bien les retenir.');
            }
            final Widget corps;
            if (_index < s.questions.length) {
              corps = QuestionChoix(
                key: ValueKey('q$_index'),
                q: s.questions[_index],
                dernier: _index + 1 >= s.taille,
                onFini: (juste) => _suivant(s, juste: juste),
              );
            } else if (s.pratique case final DisExercice d when _index == s.questions.length) {
              corps = JeDis(
                key: const ValueKey('dire'),
                texte: d.texte,
                dit: d.dit,
                sens: d.sens,
                voix: d.voix,
                couleur: _bleu,
                onFini: (juste) {
                  if (d.lettre != null) revisions.repondreLettre(d.lettre!, juste: juste);
                  _suivant(s, juste: juste);
                },
              );
            } else if (s.pratique case final TraceExercice t when _index == s.questions.length) {
              corps = TracageLettre(
                key: const ValueKey('ecriture'),
                texte: t.texte,
                mode: t.mode,
                consigne: t.consigne,
                voixConsigne: t.voixConsigne,
                voix: t.voix,
                couleur: _bleu,
                onFini: (juste) {
                  if (t.lettre != null) revisions.repondreLettre(t.lettre!, juste: juste);
                  _suivant(s, juste: juste);
                },
              );
            } else if (s.bonus case final QuestionRevision q) {
              corps = QuestionChoix(
                  key: const ValueKey('bonus'), q: q, dernier: true, onFini: (juste) => _suivant(s, juste: juste));
            } else {
              corps = _Ordre(
                  key: const ValueKey('ordre'),
                  o: s.bonus! as OrdreRevision,
                  onFini: (juste) => _suivant(s, juste: juste));
            }
            return ListView(
              // Pendant « J'écris », l'écran ne défile pas : le doigt dessine.
              physics: corps is TracageLettre ? const NeverScrollableScrollPhysics() : null,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [_EnTete(index: _index, total: s.taille), const SizedBox(height: 6), corps],
            );
          },
        ),
      ),
    );
  }

  Widget _fin(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome_rounded, color: AppColors.sunInk, size: 64),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: titleStyle(22)),
          const SizedBox(height: 24),
          PillButton(label: 'Continuer mon chemin', onPressed: () => Navigator.of(context).maybePop()),
        ],
      ),
    );
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete({required this.index, required this.total});

  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Fermer',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close_rounded, color: AppColors.muted),
            ),
            const Spacer(),
            Text('Question ${index + 1} sur $total',
                style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.muted)),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.psychology_alt_rounded, color: AppColors.sunInk, size: 26),
            const SizedBox(width: 8),
            Text('Je me souviens', style: titleStyle(24, color: AppColors.sunInk)),
          ],
        ),
      ],
    );
  }
}
