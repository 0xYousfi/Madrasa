part of '../bedtime_screen.dart';

// L'histoire du soir : Papi raconte les épisodes vécus, sinon une histoire bonus.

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
    final raw = jsonDecode(await Contenu.texte('assets/histoires_soir.json')) as Map<String, dynamic>;
    return [for (final h in raw['histoires'] as List) h as Map<String, dynamic>];
  }

  late final Future<(Frise, List<String>)> _frise = Future.wait([Frise.load(), JourneyRepository.levels()])
      .then((r) => (r[0] as Frise, [for (final l in r[1] as List<Level>) ...l.lessonIds]));
  late final Future<List<Object>> _all = Future.wait<Object>([_stories, _frise]);

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      // Une histoire de Papi écoutée jusqu'au bout (trésor « L'oreille attentive »).
      tresors.noter('papi-fin');
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  void dispose() {
    Ecoute.lacher(this);
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle(String id) async {
    if (_playing) {
      await _player.pause();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      Ecoute.prendre(this, () {
        _player.pause();
        if (mounted) setState(() => _playing = false);
      });
      await _player.play(Contenu.audioEnLigne('soir/$id.mp3'));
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
