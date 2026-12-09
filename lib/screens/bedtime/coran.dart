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
            // Un verset à la fois, comme dans les leçons : « Verset suivant ».
            if (s['type'] == 'sourate')
              SourateVerset(key: ValueKey(n), number: n, color: _bleuVeillee, encre: Colors.white)
            else
              SourateVerset(
                key: ValueKey('$n:${s['de']}'),
                number: n,
                de: s['de'] as int,
                a: s['a'] as int,
                versets: (s['versets'] as List).cast<String>(),
                sens: fr['$n:${s['de']}-${s['a']}'],
                nom: s['nom'] as String,
                nomAr: s['nom_ar'] as String,
                color: _bleuVeillee,
                encre: Colors.white,
              ),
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
