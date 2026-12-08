part of '../bedtime_screen.dart';

// Le Coran du soir : un verset ou une petite sourate, récitation et traduction.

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
    final raw = jsonDecode(await Contenu.texte('assets/coran_du_soir.json')) as Map<String, dynamic>;
    final soirs = [for (final s in raw['soirs'] as List) s as Map<String, dynamic>];
    var fr = <String, List<String>>{};
    try {
      final t = jsonDecode(await Contenu.texte('assets/quran/traduction_fr/passages.json'))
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
      await Contenu.octets('assets/${QuranAudio.asset(_n, _from)}');
      if (mounted) setState(() => _hasAudio = true);
    } catch (_) {}
  }

  @override
  void dispose() {
    Ecoute.lacher(this);
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(int v) async {
    setState(() => _playing = v);
    Ecoute.prendre(this, () {
      _player.stop();
      if (mounted) setState(() => _playing = null);
    });
    await _player.play(Contenu.audio('assets/${QuranAudio.asset(_n, v)}'));
  }

  void _next() {
    if (!mounted) return;
    final p = _playing;
    if (p != null && p < _to) {
      _play(p + 1);
    } else {
      setState(() => _playing = null);
      if (p == _to) tresors.noter('sourate');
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
    final verses = [for (final v in (widget.data['versets'] as List).cast<String>()) uthmani(v)];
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
