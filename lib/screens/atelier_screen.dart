import 'package:flutter/material.dart';

import '../models/atelier.dart';
import '../models/progress.dart';
import '../models/revision.dart';
import '../models/revision_seance.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fin_atelier.dart';
import '../widgets/je_dis.dart';
import '../widgets/question_choix.dart';
import '../widgets/tracage.dart';
import '../widgets/tresors_ui.dart' show tresorsMomentCalme;
import '../widgets/voix.dart';

/// Un atelier d'arabe (docs/arabe/programme.md) : 7 exercices courts, tout en voix, sur les
/// lettres déjà vues. Réussi avec 5 bonnes réponses : l'étape est faite sur le chemin.
/// Sinon, on recommence tout de suite, avec d'autres exercices. Jamais de note affichée.
class AtelierScreen extends StatefulWidget {
  const AtelierScreen({super.key, required this.atelierId});

  final String atelierId;

  @override
  State<AtelierScreen> createState() => _AtelierScreenState();
}

class _AtelierScreenState extends State<AtelierScreen> {
  late Future<(AtelierDef, List<Object>)?> _serie = preparerAtelier(widget.atelierId);
  int _index = 0;
  int _justes = 0;
  bool? _reussi;
  int _tour = 0;
  int _ecrits = 0;
  int _dits = 0;
  String _appris = '';

  @override
  void dispose() {
    Voix.arreter();
    super.dispose();
  }

  Future<void> _suivant(AtelierDef def, int total, bool juste) async {
    if (juste) _justes++;
    if (_index + 1 < total) {
      setState(() => _index++);
      return;
    }
    final a = await Arabe.load();
    final ok = _justes >= (total < a.exercices ? total - 2 : a.reussi);
    final glyphes = [
      for (final id in def.nouvelles)
        for (final l in a.lettres)
          if (l.id == id) l.lettre,
    ];
    _appris = glyphes.isEmpty ? def.titre : glyphes.join(' ');
    if (ok) progressStore.markDone(def.cle);
    if (!mounted) return;
    setState(() => _reussi = ok);
    tresorsMomentCalme();   // un trésor gagné s'annonce sur l'écran de fin
    Voix.jouer([ok ? 'questions/atelier-reussi.mp3' : 'questions/atelier-encore.mp3']);
  }

  void _recommencer() {
    setState(() {
      _serie = preparerAtelier(widget.atelierId);
      _index = 0;
      _justes = 0;
      _reussi = null;
      _ecrits = 0;
      _dits = 0;
      _tour++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final couleur = universeById('arabe').fg;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EE),
      body: SafeArea(
        child: FutureBuilder(
          future: _serie,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snap.data;
            if (data == null || data.$2.isEmpty) {
              return _fin(context, 'Cet atelier arrive bientôt.', reussi: true);
            }
            final (def, questions) = data;
            if (_reussi != null) {
              final total = questions.length;
              return FinAtelier(
                reussi: _reussi!,
                etoiles: _justes >= total ? 3 : (_justes >= total - 1 ? 2 : 1),
                appris: _appris,
                justes: _justes,
                ecrits: _ecrits,
                dits: _dits,
                onContinuer: () => Navigator.of(context).maybePop(),
                onRecommencer: _recommencer,
              );
            }
            final item = questions[_index];
            return ListView(
              // Pendant « J'écris », l'écran ne défile pas : le doigt dessine.
              physics: item is TraceExercice ? const NeverScrollableScrollPhysics() : null,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Fermer',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                    ),
                    const SizedBox(width: 6),
                    // Où en est l'enfant : une petite barre par exercice (fait, en cours, à venir).
                    Expanded(
                      child: Semantics(
                        label: 'Exercice ${_index + 1} sur ${questions.length}',
                        child: Row(
                          children: [
                            for (var i = 0; i < questions.length; i++)
                              Expanded(
                                child: Container(
                                  height: 10,
                                  margin: const EdgeInsets.symmetric(horizontal: 2),
                                  decoration: BoxDecoration(
                                    color: i < _index
                                        ? const Color(0xFF2E8B57)
                                        : (i == _index ? AppColors.sun : const Color(0xFFF0E2D0)),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.abc_rounded, color: couleur, size: 30),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Atelier d\'arabe', style: titleStyle(24, color: couleur))),
                  ],
                ),
                const SizedBox(height: 6),
                if (item is DisExercice)
                  JeDis(
                    key: ValueKey('d$_tour-$_index'),
                    texte: item.texte,
                    dit: item.dit,
                    sens: item.sens,
                    voix: item.voix,
                    couleur: couleur,
                    onFini: (juste) {
                      if (item.lettre != null) revisions.repondreLettre(item.lettre!, juste: juste);
                      _dits++;
                      _suivant(def, questions.length, juste);
                    },
                  )
                else if (item is TraceExercice)
                  TracageLettre(
                    key: ValueKey('t$_tour-$_index'),
                    texte: item.texte,
                    mode: item.mode,
                    consigne: item.consigne,
                    voixConsigne: item.voixConsigne,
                    voix: item.voix,
                    couleur: couleur,
                    onFini: (juste) {
                      if (item.lettre != null) revisions.repondreLettre(item.lettre!, juste: juste);
                      _ecrits++;
                      _suivant(def, questions.length, juste);
                    },
                  )
                else
                  QuestionChoix(
                    key: ValueKey('a$_tour-$_index'),
                    q: item as QuestionRevision,
                    dernier: _index + 1 >= questions.length,
                    couleur: couleur,
                    onFini: (juste) => _suivant(def, questions.length, juste),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _fin(BuildContext context, String message, {required bool reussi}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(reussi ? Icons.emoji_events_rounded : Icons.refresh_rounded, color: AppColors.sunInk, size: 64),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: titleStyle(22)),
          const SizedBox(height: 24),
          if (reussi)
            PillButton(label: 'Continuer mon chemin', onPressed: () => Navigator.of(context).maybePop())
          else ...[
            PillButton(label: 'Recommencer', onPressed: _recommencer),
            const SizedBox(height: 10),
            TextButton(onPressed: () => Navigator.of(context).maybePop(), child: const Text('Plus tard')),
          ],
        ],
      ),
    );
  }
}
