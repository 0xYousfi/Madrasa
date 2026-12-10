import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../models/atelier.dart';
import '../models/revision.dart';
import '../models/revision_seance.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/montgolfiere.dart';
import '../widgets/tresors_ui.dart' show tresorsMomentCalme;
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
      tresorsMomentCalme();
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
              return _fin(context, 'Rien à réviser pour l\'instant', sous: 'Continue ton chemin !');
            }
            if (_fini) {
              return _fin(
                  context,
                  _justes == s.taille ? 'Tu te souviens de tout !' : 'Révision faite !',
                  sous: _justes == s.taille
                      ? 'Ton chemin continue.'
                      : 'Les questions difficiles reviendront bientôt, pour bien les retenir.',
                  etoiles: _justes.clamp(0, 3).toInt(),
                  total: s.taille.clamp(1, 3).toInt());
            }
            final Widget corps;
            if (_index < s.questions.length && s.questions[_index].ordre != null) {
              final q = s.questions[_index];
              corps = _Ordre(
                key: ValueKey('q$_index'),
                o: q.ordre!,
                onFini: (juste) {
                  if (q.lecon != null) revisions.repondre(q.lecon!, juste: juste);
                  _suivant(s, juste: juste);
                },
              );
            } else if (_index < s.questions.length) {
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

  /// La fin (maquette 23) : la montgolfière s'envole avec ses souvenirs, une étoile par bonne réponse.
  Widget _fin(BuildContext context, String message, {String? sous, int etoiles = 0, int total = 0}) {
    final reduit = MediaQuery.of(context).disableAnimations;
    Widget ballon = const Montgolfiere(height: 180);
    if (!reduit) {
      ballon = TweenAnimationBuilder<double>(
        tween: Tween(begin: 120, end: 0),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeOutCubic,
        builder: (context, y, child) => Transform.translate(offset: Offset(0, y), child: child),
        child: ballon,
      );
    }
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFE9D6), Color(0xFFFFF6E6)]),
      ),
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        children: [
          ballon,
          const SizedBox(height: 20),
          if (total > 0)
            Semantics(
              label: '$etoiles étoile${etoiles > 1 ? 's' : ''} sur $total',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var k = 0; k < total; k++)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: reduit ? 1 : 0, end: 1),
                      duration: Duration(milliseconds: 500 + 250 * k),
                      curve: Curves.elasticOut,
                      builder: (context, t, child) => Transform.scale(scale: t, child: child),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(Icons.star_rounded,
                            size: 58, color: k < etoiles ? const Color(0xFFFFD25A) : const Color(0xFFF1E2CF)),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: titleStyle(28, color: const Color(0xFFB0562A))),
          if (sous != null) ...[
            const SizedBox(height: 6),
            Text(sous, textAlign: TextAlign.center, style: bodyStyle(17, color: const Color(0xFF5A3A00))),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: PillButton(label: 'Continuer mon chemin', height: 62, onPressed: () => Navigator.of(context).maybePop()),
          ),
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
            const Montgolfiere(height: 30),
            const SizedBox(width: 8),
            Text('Je me souviens', style: titleStyle(24, color: AppColors.sunInk)),
          ],
        ),
      ],
    );
  }
}
