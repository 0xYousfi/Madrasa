import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../app_state.dart';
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
  List<String> get bilan => [for (final q in json['bilan'] as List) q as String];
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
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    return day % count;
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
            final index = _picked ?? _tonight(list.length);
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
                  'histoire' => const _Story(),
                  'coran' => _Quran(rounds: list.length),
                  'bilan' => _Bilan(questions: v.bilan),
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
  const _Story();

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
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _stories,
      builder: (context, snap) {
        final all = snap.data;
        if (all == null || all.isEmpty) return const SizedBox(height: 80);
        // Une histoire par soir, à tour de rôle (le jour de l'année).
        final now = DateTime.now();
        final h = all[now.difference(DateTime(now.year)).inDays % all.length];
        final sources = [for (final s in h['sources'] as List) (s as Map<String, dynamic>)['reference'] as String];
        return _Panel(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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

  /// Nombre de veillées qui tournent : le Coran du soir revient tous les [rounds] soirs,
  /// et on passe alors au passage suivant.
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
        final now = DateTime.now();
        final day = now.difference(DateTime(now.year)).inDays;
        final s = soirs[(day ~/ max(widget.rounds, 1)) % soirs.length];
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

/// Le petit bilan : trois questions à vivre avec le parent, l'écran posé.
class _Bilan extends StatelessWidget {
  const _Bilan({required this.questions});

  final List<String> questions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < questions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Panel(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: _gold,
                      child: Text('${i + 1}', style: titleStyle(18, color: _night)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(questions[i],
                          style: bodyStyle(17, weight: FontWeight.w700, color: Colors.white, height: 1.35)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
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
              Text('Bonne nuit, ${appState.childName} !', style: titleStyle(26, color: _gold)),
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
