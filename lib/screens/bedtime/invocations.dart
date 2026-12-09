part of '../bedtime_screen.dart';

// Les invocations du coucher et le verset cité (Ayat al-Kursi).

/// Les invocations du coucher, une à la fois (comme les leçons) : le geste, puis chaque sourate
/// verset par verset, puis Ayat al-Kursi ; « Suivant » passe à la suivante.
class _Invocations extends StatefulWidget {
  const _Invocations({required this.items});

  final List<Map<String, dynamic>> items;

  @override
  State<_Invocations> createState() => _InvocationsState();
}

class _InvocationsState extends State<_Invocations> {
  int _page = 0;

  /// Une page par sourate ou par verset cité : (invocation, sourate ou null, rang dans l'invocation, total).
  List<(Map<String, dynamic>, int?, int, int)> get _pages => [
        for (final it in widget.items)
          if (it['sourates'] != null)
            for (var k = 0; k < (it['sourates'] as List).length; k++)
              (it, (it['sourates'] as List).cast<int>()[k], k, (it['sourates'] as List).length)
          else
            (it, null, 0, 1),
      ];

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    final i = _page.clamp(0, pages.length - 1);
    final (it, sourate, rang, total) = pages[i];
    final dernier = i == pages.length - 1;
    void suite() => setState(() => _page = i + 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Où on en est.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var k = 0; k < pages.length; k++)
              Container(
                width: k == i ? 22 : 9,
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(color: k <= i ? _gold : _soft.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(5)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _Panel(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(it['titre'] as String, style: titleStyle(19, color: Colors.white)),
                if (rang == 0) ...[
                  const SizedBox(height: 6),
                  Text(it['geste'] as String, style: bodyStyle(15, weight: FontWeight.w600, color: _soft, height: 1.4)),
                ] else
                  Text('Sourate ${rang + 1} sur $total', style: bodyStyle(13, weight: FontWeight.w700, color: _soft)),
                const SizedBox(height: 14),
                if (sourate != null)
                  SourateVerset(
                    key: ValueKey('inv-$sourate'),
                    number: sourate,
                    color: _bleuVeillee,
                    encre: Colors.white,
                    finLabel: 'Suivant',
                    onFini: dernier ? null : suite,
                  )
                else if (it['verset'] != null)
                  _CitedVerse(reference: it['verset'] as String, onFini: dernier ? null : suite),
                const SizedBox(height: 8),
                Text('Source : ${it['source']}', style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
              ],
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
  const _CitedVerse({required this.reference, this.onFini});

  final String reference;
  final VoidCallback? onFini;

  @override
  State<_CitedVerse> createState() => _CitedVerseState();
}

class _CitedVerseState extends State<_CitedVerse> {
  late final Future<(CitedPassage?, Map<String, List<String>>)> _data = _load();

  Future<(CitedPassage?, Map<String, List<String>>)> _load() async {
    final p = (await CitedPassage.all())[widget.reference];
    var fr = <String, List<String>>{};
    try {
      final t = jsonDecode(await Contenu.texte('assets/quran/traduction_fr/passages.json'))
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
        return SourateVerset(
          key: ValueKey(widget.reference),
          number: p.surah,
          de: p.from,
          a: to,
          versets: p.verses,
          sens: data.$2['${p.surah}:${p.from}-$to'],
          nom: _name,
          nomAr: p.nameAr,
          color: _bleuVeillee,
          encre: Colors.white,
          finLabel: 'Suivant',
          onFini: widget.onFini,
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
          // L'invocation en arabe, sa traduction, et une voix pour chacune.
          _Hadith(
            arabe: data['arabe'] as String? ?? data['translitteration'] as String,
            sens: data['sens'] as String,
            cle: 'coucher',
            source: data['source'] as String,
          ),
        ],
      ),
    );
  }
}
