import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../theme.dart';
import '../widgets/lesson_video.dart';
import '../widgets/narrator.dart';

/// L'histoire du soir : on revoit une histoire déjà apprise, au calme.
/// Pas de question, pas de nouvelle étape, un écran sombre, puis « Bonne nuit ».
class BedtimeScreen extends StatefulWidget {
  const BedtimeScreen({super.key});

  @override
  State<BedtimeScreen> createState() => _BedtimeScreenState();
}

class _BedtimeScreenState extends State<BedtimeScreen> {
  static const _night = Color(0xFF16213E);
  static const _card = Color(0xFF22305A);
  static const _soft = Color(0xFFC9D3EE);

  String? _picked;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _night,
      body: SafeArea(
        child: FutureBuilder<List<Lesson>>(
          future: LessonRepository.all(),
          builder: (context, snap) {
            final all = snap.data;
            if (all == null) {
              return const Center(child: CircularProgressIndicator(color: _soft));
            }
            final done = [for (final l in all) if (progressStore.done.contains(l.id)) l];
            final last = progressStore.last;
            final wanted = _picked ?? last;
            Lesson? current = done.isEmpty ? null : done.last;
            for (final l in done) {
              if (l.id == wanted) current = l;
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Fermer',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded, color: _soft),
                    ),
                    const Spacer(),
                    const Icon(Icons.nightlight_round, color: Color(0xFFF4E3A1), size: 30),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Histoire du soir', style: titleStyle(28, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Une histoire que tu connais déjà, pour finir la journée au calme.',
                    style: bodyStyle(15, weight: FontWeight.w600, color: _soft)),
                const SizedBox(height: 18),
                if (current == null)
                  Text('Termine ta première leçon : son histoire t\'attendra ici ce soir.',
                      style: bodyStyle(16, color: _soft))
                else ...[
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(22)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (current.video != null) LessonVideo(key: ValueKey(current.id), id: current.video!),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(current.title, style: titleStyle(20, color: Colors.white)),
                              const SizedBox(height: 8),
                              Text(current.story.replaceAll('**', ''),
                                  style: bodyStyle(15, weight: FontWeight.w500, color: _soft, height: 1.5)),
                              const SizedBox(height: 12),
                              ListenButton(key: ValueKey('ecouter-${current.id}'), text: current.story),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (done.length > 1) ...[
                    const SizedBox(height: 18),
                    Text('Une autre histoire ?', style: bodyStyle(15, weight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final l in done.reversed)
                          ChoiceChip(
                            label: Text(l.title),
                            selected: l.id == current.id,
                            onSelected: (_) => setState(() => _picked = l.id),
                          ),
                      ],
                    ),
                  ],
                ],
                const SizedBox(height: 28),
                Center(
                  child: Text('Bonne nuit, ${appState.childName} !',
                      style: titleStyle(22, color: const Color(0xFFF4E3A1))),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
