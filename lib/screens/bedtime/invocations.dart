part of '../bedtime_screen.dart';

// Les invocations du coucher et le verset cité (Ayat al-Kursi).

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
