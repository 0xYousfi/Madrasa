import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../content/contenu.dart';
import '../models/frise.dart';
import '../models/journey.dart';
import '../models/progress.dart';
import '../models/tresors.dart';
import '../theme.dart';
import '../widgets/ecoute.dart';

const _nuit = Color(0xFF1F2A4D);
const _soft = Color(0xFFC9D3EE);
const _gold = Color(0xFFF4E3A1);

/// Les histoires de Papi déjà débloquées : celles des épisodes de la frise dont la leçon
/// est faite, dans l'ordre du chemin. On les réécoute quand on veut.
/// Argument de route : l'id d'une histoire, pour l'ouvrir directement (depuis la frise).
class PapiScreen extends StatelessWidget {
  const PapiScreen({super.key});

  static Future<(List<Map<String, dynamic>>, List<String>)> _load() async {
    final raw = jsonDecode(await Contenu.texte('assets/histoires_soir.json')) as Map<String, dynamic>;
    final all = [for (final h in raw['histoires'] as List) h as Map<String, dynamic>];
    final frise = await Frise.load();
    final levels = await JourneyRepository.levels();
    final queue = frise.papiQueue([for (final l in levels) ...l.lessonIds], progressStore.done);
    return (all, queue);
  }

  @override
  Widget build(BuildContext context) {
    final ouvrir = ModalRoute.of(context)?.settings.arguments;
    return Scaffold(
      backgroundColor: _nuit,
      body: SafeArea(
        child: FutureBuilder<(List<Map<String, dynamic>>, List<String>)>(
          future: _load(),
          builder: (context, snap) {
            final data = snap.data;
            if (data == null) return const Center(child: CircularProgressIndicator(color: _soft));
            final (all, queue) = data;
            final byId = {for (final h in all) h['id'] as String: h};
            if (ouvrir is String && byId.containsKey(ouvrir)) return _Histoire(h: byId[ouvrir]!);
            final debloquees = [for (final id in queue) if (byId.containsKey(id)) byId[id]!];
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Retour',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: _soft),
                  ),
                ),
                Text('Les histoires de Papi', style: titleStyle(26, color: Colors.white)),
                const SizedBox(height: 6),
                Text(
                  debloquees.isEmpty
                      ? 'Fais les leçons de ton chemin : chaque grand moment de la frise débloque une histoire de Papi.'
                      : '${debloquees.length} histoire${debloquees.length > 1 ? 's' : ''} débloquée'
                          '${debloquees.length > 1 ? 's' : ''}. Chaque leçon de la frise en ouvre une nouvelle.',
                  style: bodyStyle(14, weight: FontWeight.w600, color: _soft, height: 1.4),
                ),
                const SizedBox(height: 16),
                for (final h in debloquees)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: const Color(0xFF2C3A66),
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).pushNamed('/papi', arguments: h['id']),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const Icon(Icons.auto_stories_rounded, color: _gold, size: 26),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(h['titre'] as String,
                                    style: bodyStyle(16, weight: FontWeight.w800, color: Colors.white)),
                              ),
                              const Icon(Icons.play_circle_fill_rounded, color: _gold, size: 30),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Une histoire de Papi : le titre, le bouton pour l'écouter, le texte et ses sources.
class _Histoire extends StatefulWidget {
  const _Histoire({required this.h});

  final Map<String, dynamic> h;

  @override
  State<_Histoire> createState() => _HistoireState();
}

class _HistoireState extends State<_Histoire> {
  final _player = AudioPlayer();
  bool _playing = false;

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

  Future<void> _toggle() async {
    try {
      if (_playing) {
        await _player.pause();
        setState(() => _playing = false);
      } else {
        setState(() => _playing = true);
        Ecoute.prendre(this, () {
          _player.pause();
          if (mounted) setState(() => _playing = false);
        });
        await _player.play(Contenu.audioEnLigne('soir/${widget.h['id']}.mp3'));
      }
    } catch (_) {
      if (mounted) setState(() => _playing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    final sources = [for (final s in h['sources'] as List) (s as Map<String, dynamic>)['reference'] as String];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            tooltip: 'Retour',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: _soft),
          ),
        ),
        Row(
          children: [
            const Icon(Icons.auto_stories_rounded, size: 18, color: _gold),
            const SizedBox(width: 6),
            Text('Papi raconte', style: bodyStyle(14, weight: FontWeight.w800, color: _gold)),
          ],
        ),
        const SizedBox(height: 4),
        Text(h['titre'] as String, style: titleStyle(24, color: Colors.white)),
        const SizedBox(height: 14),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: _toggle,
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
        const SizedBox(height: 16),
        for (final p in (h['paragraphes'] as List).cast<String>())
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(p, style: bodyStyle(16, weight: FontWeight.w500, color: _soft, height: 1.55)),
          ),
        const SizedBox(height: 4),
        Text('Source : ${sources.join(' ; ')}', style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
      ],
    );
  }
}
