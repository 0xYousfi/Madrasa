import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback, rootBundle;

import '../app_state.dart';
import '../models/bilan.dart';
import '../models/frise.dart';
import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/quran.dart';
import '../theme.dart';
import '../widgets/surah_card.dart';

/// La veillée des Explorateurs (« Histoire du soir ») : un rituel court et calme.
/// Chaque soir, une veillée différente (histoire du soir, Coran, petit bilan, invocations), à tour de rôle ;
/// chaque soir la même fin : l'invocation du coucher, puis « Bonne nuit ». Pas de question, pas de nouvelle étape.
/// Contenu : assets/veillee.json (brouillon, à valider par le comité).
class BedtimeScreen extends StatefulWidget {
  const BedtimeScreen({super.key});

  @override
  State<BedtimeScreen> createState() => _BedtimeScreenState();
}

const _night = Color(0xFF16213E);
const _card = Color(0xFF22305A);
const _soft = Color(0xFFC9D3EE);
const _gold = Color(0xFFF4E3A1);

class _Veillee {
  _Veillee(this.json);

  final Map<String, dynamic> json;

  List<Map<String, dynamic>> get veillees =>
      [for (final v in json['veillees'] as List) v as Map<String, dynamic>];
  List<Map<String, dynamic>> get invocations =>
      [for (final v in json['invocations'] as List) v as Map<String, dynamic>];
  Map<String, dynamic> get coucher => json['coucher'] as Map<String, dynamic>;
}

class _BedtimeScreenState extends State<BedtimeScreen> {
  late final Future<_Veillee> _data = _load();
  int? _picked;
  bool _goodNight = false;

  Future<_Veillee> _load() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/veillee.json')) as Map<String, dynamic>;
    return _Veillee(raw);
  }

  /// La veillée de ce soir : à tour de rôle, une par jour.
  int _tonight(int count) {
    return nightOfYear() % count;
  }

  @override
  Widget build(BuildContext context) {
    if (_goodNight) return _GoodNight(onClose: () => Navigator.of(context).maybePop());
    return Scaffold(
      backgroundColor: _night,
      body: SafeArea(
        child: FutureBuilder<_Veillee>(
          future: _data,
          builder: (context, snap) {
            final v = snap.data;
            if (v == null) return const Center(child: CircularProgressIndicator(color: _soft));
            final list = v.veillees;
            // Depuis « Ce soir, Papi raconte » sur le chemin, on arrive directement à l'histoire.
            final wanted = ModalRoute.of(context)?.settings.arguments;
            final asked = wanted is String ? list.indexWhere((x) => x['id'] == wanted) : -1;
            final index = _picked ?? (asked >= 0 ? asked : _tonight(list.length));
            final current = list[index];
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Fermer',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded, color: _soft),
                    ),
                  ],
                ),
                const SizedBox(height: 120, child: CustomPaint(painter: _NightCamp(), size: Size.infinite)),
                const SizedBox(height: 10),
                Text('La veillée des Explorateurs',
                    textAlign: TextAlign.center, style: bodyStyle(14, weight: FontWeight.w800, color: _gold)),
                const SizedBox(height: 4),
                Text(current['titre'] as String,
                    textAlign: TextAlign.center, style: titleStyle(26, color: Colors.white)),
                const SizedBox(height: 6),
                Text(current['intro'] as String,
                    textAlign: TextAlign.center,
                    style: bodyStyle(15, weight: FontWeight.w600, color: _soft, height: 1.4)),
                const SizedBox(height: 18),
                switch (current['id']) {
                  'histoire' => _Story(rounds: list.length),
                  'coran' => _Quran(rounds: list.length),
                  'bilan' => const _Bilan(),
                  _ => _Invocations(items: v.invocations),
                },
                const SizedBox(height: 18),
                _Coucher(data: v.coucher),
                const SizedBox(height: 18),
                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: () => setState(() => _goodNight = true),
                    icon: const Icon(Icons.nightlight_round),
                    label: const Text('Bonne nuit'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: _night,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      textStyle: titleStyle(20, color: _night),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text('Les autres veillées', style: bodyStyle(13, weight: FontWeight.w800, color: _soft)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < list.length; i++)
                      ChoiceChip(
                        label: Text(list[i]['titre'] as String),
                        selected: i == index,
                        onSelected: (_) => setState(() => _picked = i),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Un cadre sombre et doux pour chaque bloc de la veillée.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(22)),
      child: child,
    );
  }
}

/// L'histoire du soir : une histoire écrite pour la nuit (pas une leçon), lue par la voix du narrateur.
/// Une différente chaque soir où revient cette veillée. Contenu : assets/histoires_soir.json.
class _Story extends StatefulWidget {
  const _Story({required this.rounds});

  /// Nombre de veillées qui tournent.
  final int rounds;

  @override
  State<_Story> createState() => _StoryState();
}

class _StoryState extends State<_Story> {
  late final Future<List<Map<String, dynamic>>> _stories = _load();
  final _player = AudioPlayer();
  bool _playing = false;

  static Future<List<Map<String, dynamic>>> _load() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/histoires_soir.json')) as Map<String, dynamic>;
    return [for (final h in raw['histoires'] as List) h as Map<String, dynamic>];
  }

  late final Future<(Frise, List<String>)> _frise = Future.wait([Frise.load(), JourneyRepository.levels()])
      .then((r) => (r[0] as Frise, [for (final l in r[1] as List<Level>) ...l.lessonIds]));
  late final Future<List<Object>> _all = Future.wait<Object>([_stories, _frise]);

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle(String id) async {
    if (_playing) {
      await _player.pause();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      await _player.play(AssetSource('audio/soir/$id.mp3'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Object>>(
      future: _all,
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) return const SizedBox(height: 80);
        final all = data[0] as List<Map<String, dynamic>>;
        final (frise, pathLessons) = data[1] as (Frise, List<String>);
        if (all.isEmpty) return const SizedBox(height: 80);
        // Papi raconte d'abord les épisodes de la frise que l'enfant a vécus sur son chemin,
        // dans l'ordre, un par soir (docs/histoire/famille.md).
        final byId = {for (final h in all) h['id'] as String: h};
        final papiId = progressStore.papiStory(
            [for (final id in frise.papiQueue(pathLessons, progressStore.done)) if (byId.containsKey(id)) id]);
        // Sinon, une histoire « bonus », une nouvelle à chaque soir où l'enfant ouvre cette veillée.
        final bonus = [for (final h in all) if (!frise.storyIds.contains(h['id'])) h];
        final pool = bonus.isEmpty ? all : bonus;
        final h = papiId != null ? byId[papiId]! : pool[progressStore.nightlyItem('histoire') % pool.length];
        final sources = [for (final s in h['sources'] as List) (s as Map<String, dynamic>)['reference'] as String];
        return _Panel(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (papiId != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.auto_stories_rounded, size: 18, color: _gold),
                      const SizedBox(width: 6),
                      Text('Ce soir, Papi raconte', style: bodyStyle(14, weight: FontWeight.w800, color: _gold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                Text(h['titre'] as String, style: titleStyle(21, color: Colors.white)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => _toggle(h['id'] as String),
                    icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    label: Text(_playing ? 'Pause' : 'Écouter l\'histoire'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3A4C7E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                      textStyle: bodyStyle(16, weight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (final p in (h['paragraphes'] as List).cast<String>())
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(p, style: bodyStyle(16, weight: FontWeight.w500, color: _soft, height: 1.55)),
                  ),
                const SizedBox(height: 4),
                Text('Source : ${sources.join(' ; ')}',
                    style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Le Coran du soir : à tour de rôle, une petite sourate ou quelques versets d'une grande
/// sourate, avec leur message pour l'enfant (assets/coran_du_soir.json). Jamais les sourates
/// et le verset déjà récités dans les invocations du coucher.
class _Quran extends StatefulWidget {
  const _Quran({required this.rounds});

  /// Nombre de veillées qui tournent. Le passage, lui, avance d'un cran à chaque nouveau soir
  /// où l'enfant ouvre le Coran du soir : petite sourate, puis versets, puis petite sourate…
  final int rounds;

  @override
  State<_Quran> createState() => _QuranState();
}

class _QuranState extends State<_Quran> {
  late final Future<(List<Map<String, dynamic>>, Map<String, List<String>>)> _data = _load();

  static Future<(List<Map<String, dynamic>>, Map<String, List<String>>)> _load() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/coran_du_soir.json')) as Map<String, dynamic>;
    final soirs = [for (final s in raw['soirs'] as List) s as Map<String, dynamic>];
    var fr = <String, List<String>>{};
    try {
      final t = jsonDecode(await rootBundle.loadString('assets/quran/traduction_fr/passages.json'))
          as Map<String, dynamic>;
      fr = {
        for (final e in (t['passages'] as Map<String, dynamic>).entries) e.key: (e.value as List).cast<String>(),
      };
    } catch (_) {
      // La traduction des passages arrive avec GitHub Actions (tools/sources_coran.py).
    }
    return (soirs, fr);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _data,
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) return const SizedBox(height: 80);
        final (soirs, fr) = data;
        final s = soirs[progressStore.nightlyItem('coran') % soirs.length];
        final n = s['sourate'] as int;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s['type'] == 'sourate')
              SurahCard(key: ValueKey(n), number: n, color: _night, bg: const Color(0xFFE9EEFB))
            else
              _Passage(key: ValueKey('$n:${s['de']}'), data: s, translation: fr['$n:${s['de']}-${s['a']}']),
            const SizedBox(height: 12),
            _Panel(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Le message', style: titleStyle(19, color: _gold)),
                    const SizedBox(height: 8),
                    Text(s['message'] as String,
                        style: bodyStyle(16, weight: FontWeight.w600, color: Colors.white, height: 1.5)),
                    const SizedBox(height: 8),
                    Text(s['source'] as String, style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Quelques versets d'une grande sourate : le texte, la traduction officielle quand elle est
/// là, et la récitation verset après verset.
class _Passage extends StatefulWidget {
  const _Passage({super.key, required this.data, this.translation});

  final Map<String, dynamic> data;
  final List<String>? translation;

  @override
  State<_Passage> createState() => _PassageState();
}

class _PassageState extends State<_Passage> {
  final _player = AudioPlayer();
  int? _playing;
  bool _hasAudio = false;

  int get _n => widget.data['sourate'] as int;
  int get _from => widget.data['de'] as int;
  int get _to => widget.data['a'] as int;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) => _next());
    _checkAudio();
  }

  /// La récitation des passages arrive avec GitHub Actions : on ne montre le bouton que si elle est là.
  Future<void> _checkAudio() async {
    try {
      await rootBundle.load('assets/${QuranAudio.asset(_n, _from)}');
      if (mounted) setState(() => _hasAudio = true);
    } catch (_) {}
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(int v) async {
    setState(() => _playing = v);
    await _player.play(AssetSource(QuranAudio.asset(_n, v)));
  }

  void _next() {
    if (!mounted) return;
    final p = _playing;
    if (p != null && p < _to) {
      _play(p + 1);
    } else {
      setState(() => _playing = null);
    }
  }

  Future<void> _toggle() async {
    if (_playing != null) {
      await _player.stop();
      setState(() => _playing = null);
    } else {
      await _play(_from);
    }
  }

  static String _arabicNumber(int n) =>
      n.toString().split('').map((d) => String.fromCharCode(0x0660 + int.parse(d))).join();

  @override
  Widget build(BuildContext context) {
    final verses = (widget.data['versets'] as List).cast<String>();
    final fr = widget.translation;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFE9EEFB), borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${widget.data['nom']} ($_n), ${_from == _to ? 'verset $_from' : 'versets $_from à $_to'}',
              style: titleStyle(18, color: _night)),
          Text(widget.data['nom_ar'] as String,
              textDirection: TextDirection.rtl, style: quranStyle(22, color: _night)),
          const SizedBox(height: 8),
          for (var i = 0; i < verses.length; i++) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: _playing == _from + i ? const Color(0xFFF5E7B8) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('${verses[i]} ﴿${_arabicNumber(_from + i)}﴾',
                  textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: quranStyle(26, color: _night)),
            ),
            if (fr != null && i < fr.length)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(withoutNoteMarks(fr[i]),
                    textAlign: TextAlign.center,
                    style: bodyStyle(14, weight: FontWeight.w600, color: const Color(0xFF3A4C7E), height: 1.4)),
              ),
          ],
          const SizedBox(height: 6),
          if (_hasAudio)
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _toggle,
                icon: Icon(_playing != null ? Icons.stop_rounded : Icons.play_arrow_rounded),
                label: Text(_playing != null ? 'Arrêter' : 'Écouter (${QuranAudio.reciter})'),
                style: FilledButton.styleFrom(
                  backgroundColor: _night,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  textStyle: bodyStyle(15, weight: FontWeight.w800, color: Colors.white),
                ),
              ),
            )
          else
            Text('La récitation de ces versets arrive bientôt.',
                textAlign: TextAlign.center, style: bodyStyle(13, weight: FontWeight.w600, color: _night)),
          if (fr == null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('La traduction officielle arrive bientôt.',
                  textAlign: TextAlign.center, style: bodyStyle(13, weight: FontWeight.w600, color: _night)),
            ),
        ],
      ),
    );
  }
}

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
    _player.dispose();
    super.dispose();
  }

  Future<void> _say(String key) async {
    try {
      await _player.stop();
      await _player.play(AssetSource(BilanContent.audio(key)));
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
                },
                icon: const Icon(Icons.check_rounded),
                label: Text(j['oui'] as String),
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _night),
              ),
              OutlinedButton(
                onPressed: () {
                  setState(() => _later = true);
                  progressStore.bilanStep('journee');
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
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Text('Source : ${s['sources']}', style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
      ),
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

/// Les invocations du coucher : les gestes, avec la récitation quand elle est dans l'appli.
class _Invocations extends StatelessWidget {
  const _Invocations({required this.items});

  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final it in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _Panel(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(it['titre'] as String, style: titleStyle(19, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text(it['geste'] as String,
                        style: bodyStyle(15, weight: FontWeight.w600, color: _soft, height: 1.4)),
                    if (it['sourates'] != null)
                      for (final n in (it['sourates'] as List).cast<int>())
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: SurahCard(number: n, color: _night, bg: const Color(0xFFE9EEFB)),
                        ),
                    if (it['verset'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _CitedVerse(reference: it['verset'] as String),
                      ),
                    const SizedBox(height: 8),
                    Text('Source : ${it['source']}', style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Un verset cité dans les invocations (Ayat al-Kursi) : le texte, la traduction officielle
/// et la récitation, pour l'enfant qui ne sait pas encore lire.
class _CitedVerse extends StatefulWidget {
  const _CitedVerse({required this.reference});

  final String reference;

  @override
  State<_CitedVerse> createState() => _CitedVerseState();
}

class _CitedVerseState extends State<_CitedVerse> {
  late final Future<(CitedPassage?, Map<String, List<String>>)> _data = _load();

  Future<(CitedPassage?, Map<String, List<String>>)> _load() async {
    final p = (await CitedPassage.all())[widget.reference];
    var fr = <String, List<String>>{};
    try {
      final t = jsonDecode(await rootBundle.loadString('assets/quran/traduction_fr/passages.json'))
          as Map<String, dynamic>;
      fr = {
        for (final e in (t['passages'] as Map<String, dynamic>).entries) e.key: (e.value as List).cast<String>(),
      };
    } catch (_) {
      // La traduction arrive avec GitHub Actions (tools/sources_coran.py).
    }
    return (p, fr);
  }

  /// « Sourate al-Baqara (2), verset 255 » → « Al-Baqara ».
  String get _name {
    final m = RegExp(r'^Sourate (.+?) \(').firstMatch(widget.reference);
    final n = m?.group(1) ?? '';
    return n.isEmpty ? 'Sourate' : n[0].toUpperCase() + n.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _data,
      builder: (context, snap) {
        final data = snap.data;
        final p = data?.$1;
        if (data == null || p == null) return const SizedBox.shrink();
        final to = p.from + p.verses.length - 1;
        return _Passage(
          key: ValueKey(widget.reference),
          data: {'sourate': p.surah, 'de': p.from, 'a': to, 'nom': _name, 'nom_ar': p.nameAr, 'versets': p.verses},
          translation: data.$2['${p.surah}:${p.from}-$to'],
        );
      },
    );
  }
}

/// La même fin chaque soir : l'invocation du coucher.
class _Coucher extends StatelessWidget {
  const _Coucher({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _gold.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        children: [
          Text(data['titre'] as String, style: bodyStyle(13, weight: FontWeight.w800, color: _gold)),
          const SizedBox(height: 8),
          Text(data['translitteration'] as String,
              textAlign: TextAlign.center, style: titleStyle(22, color: Colors.white)),
          const SizedBox(height: 6),
          Text('« ${data['sens']} »',
              textAlign: TextAlign.center, style: bodyStyle(15, weight: FontWeight.w600, color: _soft)),
          const SizedBox(height: 6),
          Text('Source : ${data['source']}', style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
        ],
      ),
    );
  }
}

/// « Bonne nuit » : un écran presque noir, puis retour à l'appli.
class _GoodNight extends StatefulWidget {
  const _GoodNight({required this.onClose});

  final VoidCallback onClose;

  @override
  State<_GoodNight> createState() => _GoodNightState();
}

class _GoodNightState extends State<_GoodNight> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 12), () {
      if (mounted) widget.onClose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onClose,
      child: Scaffold(
        backgroundColor: const Color(0xFF05070F),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.nightlight_round, color: _gold, size: 64),
              const SizedBox(height: 16),
              Text(appState.childName.isEmpty ? 'Bonne nuit !' : 'Bonne nuit, ${appState.childName} !', style: titleStyle(26, color: _gold)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le décor de la veillée : un ciel étoilé, une lune, une tente et sa lanterne.
class _NightCamp extends CustomPainter {
  const _NightCamp();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rnd = Random(3);
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.7), rnd.nextDouble() * 1.6 + 0.6,
          Paint()..color = Colors.white.withValues(alpha: 0.5 + rnd.nextDouble() * 0.5));
    }
    // La lune.
    canvas.drawCircle(Offset(w * 0.82, h * 0.25), 18, Paint()..color = _gold);
    canvas.drawCircle(Offset(w * 0.82 + 8, h * 0.25 - 4), 16, Paint()..color = _night);
    // Le sol et la tente.
    canvas.drawRect(Rect.fromLTWH(0, h * 0.86, w, h * 0.14), Paint()..color = const Color(0xFF1C2A4D));
    final cx = w * 0.42, base = h * 0.88;
    canvas.drawPath(
        Path()
          ..moveTo(cx - 70, base)
          ..lineTo(cx, base - 70)
          ..lineTo(cx + 70, base)
          ..close(),
        Paint()..color = const Color(0xFF3A4C7E));
    canvas.drawPath(
        Path()
          ..moveTo(cx - 14, base)
          ..lineTo(cx, base - 30)
          ..lineTo(cx + 14, base)
          ..close(),
        Paint()..color = const Color(0xFF0F1730));
    // La lanterne et sa lumière.
    final lx = cx + 100, ly = base - 22;
    canvas.drawCircle(
        Offset(lx, ly),
        40,
        Paint()
          ..shader = RadialGradient(colors: [_gold.withValues(alpha: 0.45), _gold.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: Offset(lx, ly), radius: 40)));
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(lx, ly), width: 16, height: 22), const Radius.circular(4)),
        Paint()..color = _gold);
    canvas.drawLine(Offset(lx, ly - 11), Offset(lx, base - 50),
        Paint()
          ..color = const Color(0xFF8B6B47)
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
