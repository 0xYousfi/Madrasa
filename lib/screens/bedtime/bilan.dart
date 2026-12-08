part of '../bedtime_screen.dart';

// Le petit bilan du soir : ma journée, mon cœur, mon intention pour demain.

/// Le petit bilan, avec Papa ou Maman : ma journée (la leçon et sa mission), mon cœur ce soir,
/// une question pour parler (une différente chaque soir), et une bonne intention pour demain,
/// qui attendra l'enfant sur son chemin. Chaque texte se fait entendre : le petit ne lit pas encore.
class _Bilan extends StatefulWidget {
  const _Bilan();

  @override
  State<_Bilan> createState() => _BilanState();
}

class _BilanState extends State<_Bilan> {
  late final Future<(BilanContent, Lesson?)> _data = _load();
  final _player = AudioPlayer();
  String? _feeling;
  bool _later = false;

  static Future<(BilanContent, Lesson?)> _load() async {
    final content = await BilanContent.load();
    Lesson? lesson;
    try {
      final lessons = {for (final l in await LessonRepository.all()) l.id: l};
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      // La leçon du jour, sinon une leçon des trois derniers jours dont la mission attend encore.
      for (final since in [today, today.subtract(const Duration(days: 3))]) {
        final ids = progressStore.doneSince(since).where(lessons.containsKey).toList();
        final waiting = ids.where((id) => !progressStore.isClaimed(id)).toList();
        final pick = waiting.isNotEmpty ? waiting.last : (since == today && ids.isNotEmpty ? ids.last : null);
        if (pick != null) {
          lesson = lessons[pick];
          break;
        }
      }
    } catch (_) {}
    return (content, lesson);
  }

  @override
  void dispose() {
    Ecoute.lacher(this);
    _player.dispose();
    super.dispose();
  }

  Future<void> _say(String key) async {
    Ecoute.prendre(this, () => _player.stop());
    try {
      await _player.stop();
      await _player.play(Contenu.audio('assets/${BilanContent.audio(key)}'));
    } catch (_) {}
  }

  Widget _title(String text, String? audioKey, {bool done = false}) => Row(
        children: [
          if (done) const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Icon(Icons.check_circle_rounded, color: _gold, size: 22),
          ),
          Expanded(child: Text(text, style: titleStyle(19, color: _gold))),
          if (audioKey != null)
            IconButton(
              tooltip: 'Écouter',
              onPressed: () => _say(audioKey),
              icon: const Icon(Icons.volume_up_rounded, color: _gold),
            ),
        ],
      );

  Widget _block(List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _Panel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      );

  Widget _text(String t, {double size = 16, Color color = Colors.white}) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Text(t, style: bodyStyle(size, weight: FontWeight.w700, color: color, height: 1.4)),
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _data,
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) return const SizedBox(height: 80);
        final (b, lesson) = data;
        return ListenableBuilder(
          listenable: progressStore,
          builder: (context, _) {
            // Le bilan n'avance que quand il a été terminé : sinon, le même revient demain.
            final n = progressStore.nightlyItem('bilan');
            final done = progressStore.bilanDone();
            final q = b.questionIndex(n);
            return Column(
              children: [
                _progress(done),
                _journey(b, lesson),
                _heart(b, done.contains('coeur')),
                _block([
                  _title(b.section('parler')['titre'] as String, 'question-$q', done: done.contains('parler')),
                  _text(b.questions[q], size: 18),
                  const SizedBox(height: 10),
                  if (done.contains('parler'))
                    _text('On en a parlé. Merci !', size: 15, color: _gold)
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          progressStore.bilanStep('parler');
                        },
                        icon: const Icon(Icons.forum_rounded),
                        label: const Text('On en a parlé'),
                        style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _night),
                      ),
                    ),
                ]),
                _intention(b, n),
              ],
            );
          },
        );
      },
    );
  }

  /// Trois étapes à faire : quand elles sont faites, le bilan est terminé et demain il change.
  Widget _progress(Set<String> done) {
    final finished = ProgressStore.bilanSteps.every(done.contains);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final step in ProgressStore.bilanSteps)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: done.contains(step) ? 34 : 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: done.contains(step) ? _gold : _card,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            finished
                ? 'Bilan terminé, bravo ! Demain soir, une nouvelle question t\'attend.'
                : 'Mon cœur, on en parle, mon intention : termine les trois, et demain le bilan changera.',
            textAlign: TextAlign.center,
            style: bodyStyle(13, weight: FontWeight.w700, color: finished ? _gold : _soft),
          ),
        ],
      ),
    );
  }

  Widget _journey(BilanContent b, Lesson? lesson) {
    final j = b.section('journee');
    if (lesson == null) {
      return _block([_title(j['titre'] as String, 'journee-aucune'), _text(j['aucune'] as String)]);
    }
    final claimed = progressStore.isClaimed(lesson.id);
    return _block([
      _title(j['titre'] as String, 'journee'),
      _text(lesson.title, size: 18, color: _gold),
      const SizedBox(height: 4),
      _text(j['question'] as String),
      const SizedBox(height: 8),
      Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF2E3D6B), borderRadius: BorderRadius.circular(14)),
        child: Text('Ma mission : ${lesson.mission}',
            style: bodyStyle(15, weight: FontWeight.w600, color: _soft, height: 1.4)),
      ),
      const SizedBox(height: 10),
      if (claimed)
        _text(j['bravo'] as String, size: 15, color: _gold)
      else if (_later)
        _text(j['plus_tard'] as String, size: 15, color: _soft)
      else
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  progressStore.claimMission(lesson.id);
                  progressStore.bilanStep('journee');
                  _say('journee-bravo');
                },
                icon: const Icon(Icons.check_rounded),
                label: Text(j['oui'] as String),
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _night),
              ),
              OutlinedButton(
                onPressed: () {
                  setState(() => _later = true);
                  progressStore.bilanStep('journee');
                  _say('journee-plus-tard');
                },
                style: OutlinedButton.styleFrom(foregroundColor: _soft, side: const BorderSide(color: _soft)),
                child: Text(j['demain'] as String),
              ),
            ],
          ),
        ),
    ]);
  }

  Widget _heart(BilanContent b, bool stepDone) {
    final c = b.section('coeur');
    Map<String, dynamic>? picked;
    for (final f in b.feelings) {
      if (f['id'] == _feeling) picked = f;
    }
    return _block([
      _title(c['titre'] as String, 'coeur', done: stepDone),
      _text(c['question'] as String),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          children: [
            for (final f in b.feelings)
              Expanded(
                child: _FeelingButton(
                  label: f['nom'] as String,
                  icon: BilanContent.icon(f['icone'] as String?),
                  color: BilanContent.color(f['couleur'] as String?),
                  selected: f['id'] == _feeling,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _feeling = f['id'] as String);
                    progressStore.bilanStep('coeur');
                    _say('coeur-${f['id']}');
                  },
                ),
              ),
          ],
        ),
      ),
      if (picked != null) ...[
        const SizedBox(height: 10),
        _text(picked['phrase'] as String, size: 16, color: _soft),
      ],
    ]);
  }

  Widget _intention(BilanContent b, int n) {
    final s = b.section('intention');
    final chosen = progressStore.intentionChosenOn(DateTime.now());
    return _block([
      _title(s['titre'] as String, chosen == null ? 'intention' : 'intention-merci', done: chosen != null),
      _text(chosen == null ? s['question'] as String : s['merci'] as String,
          color: chosen == null ? Colors.white : _gold),
      const SizedBox(height: 10),
      for (final i in b.intentionsFor(n))
        Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 8),
          child: _IntentionChoice(
            text: i['texte'] as String,
            icon: BilanContent.icon(i['icone'] as String?),
            selected: chosen == i['id'],
            onTap: () {
              HapticFeedback.mediumImpact();
              progressStore.chooseIntention(i['id'] as String);
              progressStore.bilanStep('intention');
              _say('intention-merci');
            },
            onListen: () => _say('intention-${i['id']}'),
          ),
        ),
      const SizedBox(height: 4),
      if (s['hadith'] case final Map<String, dynamic> h)
        _Hadith(arabe: h['arabe'] as String, sens: h['sens'] as String, cle: 'intention-hadith', source: h['source'] as String),
    ]);
  }
}

/// Un visage à toucher : « Mon cœur ce soir ».
class _FeelingButton extends StatelessWidget {
  const _FeelingButton(
      {required this.label, required this.icon, required this.color, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.3) : const Color(0xFF2E3D6B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? color : Colors.transparent, width: 2),
          ),
          child: Column(
            children: [
              AnimatedScale(
                scale: selected ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(icon, color: color, size: 40),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: bodyStyle(13, weight: FontWeight.w800, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une bonne intention à choisir pour demain.
class _IntentionChoice extends StatelessWidget {
  const _IntentionChoice(
      {required this.text, required this.icon, required this.selected, required this.onTap, required this.onListen});

  final String text;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _gold : const Color(0xFF2E3D6B),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
          child: Row(
            children: [
              Icon(selected ? Icons.check_circle_rounded : icon, color: selected ? _night : _gold, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    style: bodyStyle(16, weight: FontWeight.w800, color: selected ? _night : Colors.white)),
              ),
              IconButton(
                tooltip: 'Écouter',
                onPressed: onListen,
                icon: Icon(Icons.volume_up_rounded, color: selected ? _night : _soft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
