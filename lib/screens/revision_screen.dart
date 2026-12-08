import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../models/lesson.dart';
import '../models/revision.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/voix.dart';

/// « Je me souviens » : 3 questions de leçons déjà faites, tout en voix. La question et les
/// réponses sont lues dès qu'elles s'affichent ; le retour est dit après chaque réponse.
/// Pas de note : une erreur fait seulement revenir la leçon plus tôt (models/revision.dart).
class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key});

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  late final Future<List<Lesson>> _lecons = _charger();
  int _index = 0;
  int? _choisi;
  int? _lue;
  bool _fini = false;
  int _justes = 0;

  static Future<List<Lesson>> _charger() async {
    final ids = revisions.seance();
    final out = <Lesson>[];
    for (final id in ids) {
      final l = await LessonRepository.byId(id);
      if (l != null) out.add(l);
    }
    return out;
  }

  @override
  void dispose() {
    Voix.arreter();
    super.dispose();
  }

  static final _latin = RegExp(r'[A-Za-zÀ-ÿ]');

  List<String> _lecture(Lesson l) => [
        Voix.question(l.id),
        for (var i = 0; i < l.choices.length; i++)
          if (_latin.hasMatch(l.choices[i].text)) Voix.reponse(l.id, i),
      ];

  /// Lit la question et les réponses (en montrant celle qui est lue).
  void _lire(Lesson l) {
    final chemins = _lecture(l);
    final index = [
      -1,
      for (var i = 0; i < l.choices.length; i++)
        if (_latin.hasMatch(l.choices[i].text)) i,
    ];
    Voix.jouer(chemins, quand: (k) {
      if (mounted) setState(() => _lue = k >= 0 && k < index.length && index[k] >= 0 ? index[k] : null);
    });
  }

  void _annoncer(List<Lesson> lecons) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _index < lecons.length) _lire(lecons[_index]);
    });
  }

  void _repondre(Lesson l, int i) {
    if (_choisi != null) return;
    final juste = l.choices[i].correct;
    juste ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    revisions.repondre(l.id, juste: juste);
    setState(() {
      _choisi = i;
      _lue = null;
      if (juste) _justes++;
    });
    Voix.jouer([Voix.retour(l.id, i), if (juste) Voix.bravo()]);
  }

  void _suivant(List<Lesson> lecons) {
    if (_index + 1 >= lecons.length) {
      revisions.terminer();
      setState(() => _fini = true);
      Voix.jouer([Voix.bravo()]);
      return;
    }
    setState(() {
      _index++;
      _choisi = null;
      _lue = null;
    });
    _annoncer(lecons);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
        child: FutureBuilder<List<Lesson>>(
          future: _lecons,
          builder: (context, snap) {
            final lecons = snap.data;
            if (lecons == null) return const Center(child: CircularProgressIndicator());
            if (lecons.isEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) => revisions.terminer());
              return _fin(context, 'Rien à réviser pour l\'instant : continue ton chemin !');
            }
            if (_fini) {
              return _fin(
                  context,
                  _justes == lecons.length
                      ? 'Bravo, tu te souviens de tout ! Ton chemin continue.'
                      : 'Révision faite ! Les questions difficiles reviendront bientôt, pour bien les retenir.');
            }
            if (_index == 0 && _choisi == null && _lue == null) _annoncerUneFois(lecons);
            return _question(context, lecons);
          },
        ),
      ),
    );
  }

  bool _premiereLecture = false;

  void _annoncerUneFois(List<Lesson> lecons) {
    if (_premiereLecture) return;
    _premiereLecture = true;
    _annoncer(lecons);
  }

  Widget _question(BuildContext context, List<Lesson> lecons) {
    final l = lecons[_index];
    final u = universeById(l.universe);
    final choisi = _choisi;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Fermer',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close_rounded, color: AppColors.muted),
            ),
            const Spacer(),
            Text('Question ${_index + 1} sur ${lecons.length}',
                style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.muted)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.psychology_alt_rounded, color: AppColors.sunInk, size: 26),
            const SizedBox(width: 8),
            Text('Je me souviens', style: titleStyle(24, color: AppColors.sunInk)),
          ],
        ),
        const SizedBox(height: 4),
        Text('De la leçon « ${l.title} »', style: bodyStyle(14, weight: FontWeight.w700, color: u.fg)),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(l.question, style: titleStyle(21))),
            const SizedBox(width: 10),
            VoiceButton(
              label: 'Écouter la question et les réponses',
              color: u.fg,
              chemins: _lecture(l),
              quand: (k) {
                if (!mounted) return;
                final index = [
                  -1,
                  for (var i = 0; i < l.choices.length; i++)
                    if (_latin.hasMatch(l.choices[i].text)) i,
                ];
                setState(() => _lue = k >= 0 && k < index.length && index[k] >= 0 ? index[k] : null);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < l.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Choix(
              texte: l.choices[i].text,
              etat: choisi == null
                  ? (_lue == i ? _EtatChoix.lu : _EtatChoix.libre)
                  : (l.choices[i].correct
                      ? _EtatChoix.juste
                      : (choisi == i ? _EtatChoix.faux : _EtatChoix.libre)),
              onTap: () => _repondre(l, i),
            ),
          ),
        if (choisi != null) ...[
          const SizedBox(height: 4),
          Text(l.choices[choisi].feedback, style: bodyStyle(16, weight: FontWeight.w700, height: 1.4)),
          const SizedBox(height: 16),
          PillButton(
            label: _index + 1 >= lecons.length ? 'Terminer' : 'Question suivante',
            background: u.fg,
            onPressed: () => _suivant(lecons),
          ),
        ],
      ],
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

enum _EtatChoix { libre, lu, juste, faux }

class _Choix extends StatelessWidget {
  const _Choix({required this.texte, required this.etat, required this.onTap});

  final String texte;
  final _EtatChoix etat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fond, bord) = switch (etat) {
      _EtatChoix.libre => (Colors.white, AppColors.line),
      _EtatChoix.lu => (const Color(0xFFF3F7FF), const Color(0xFF4C7BD0)),
      _EtatChoix.juste => (const Color(0xFFE3F4E1), AppColors.green),
      _EtatChoix.faux => (const Color(0xFFFBE6E2), const Color(0xFFE8705F)),
    };
    final arabe = RegExp(r'[؀-ۿ]').hasMatch(texte);
    return Material(
      color: fond,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18), side: BorderSide(color: bord, width: 2)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(texte,
                    textDirection: arabe ? TextDirection.rtl : null,
                    style: bodyStyle(arabe ? 26 : 17, weight: FontWeight.w800)),
              ),
              if (etat == _EtatChoix.juste) const Icon(Icons.check_circle_rounded, color: AppColors.green),
              if (etat == _EtatChoix.faux) const Icon(Icons.cancel_rounded, color: Color(0xFFE8705F)),
            ],
          ),
        ),
      ),
    );
  }
}
