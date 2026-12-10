part of '../parents_screen.dart';

// Les missions que l'enfant dit avoir faites : le parent les valide (une fleur sur l'arbre).
// Une par une, en cochant plusieurs missions (« Valider la sélection »), ou toutes d'un coup
// (« Tout valider »). Décision du 10 décembre 2026 (recette étape 2, constat F2).
// La règle des 75 % pour ouvrir un niveau ne change pas (models/journey.dart).

class _MissionsCard extends StatefulWidget {
  const _MissionsCard({super.key, required this.store, required this.profile});

  final ProgressStore store;
  final ChildProfile profile;

  @override
  State<_MissionsCard> createState() => _MissionsCardState();
}

class _MissionsCardState extends State<_MissionsCard> {
  final Set<String> _choix = {};

  ProgressStore get _store => widget.store;

  void _valider(Iterable<String> ids) {
    final liste = ids.toList();
    _store.validateMissions(liste);
    setState(() => _choix.removeAll(liste));
  }

  Future<void> _toutValider(List<String> pending) async {
    final n = pending.length;
    var ok = n == 1;
    if (!ok) {
      ok = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Valider les $n missions de ${widget.profile.name} ?'),
              content: const Text('Chaque mission validée fait éclore une fleur sur son arbre.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.green),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Tout valider'),
                ),
              ],
            ),
          ) ??
          false;
    }
    if (ok && mounted) _valider(pending);
  }

  @override
  Widget build(BuildContext context) {
    final pending = _store.pendingMissions;
    final validated = _store.validatedMissions.length;
    // Une mission validée ailleurs (ou un autre enfant) ne reste pas cochée.
    _choix.retainAll(pending);
    final name = widget.profile.name;
    return SoftCard(
      color: AppColors.sunBg,
      borderColor: AppColors.sunLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(pending.isEmpty ? 'MISSIONS À VALIDER' : 'MISSIONS À VALIDER (${pending.length})',
              style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.sunInk)),
          const SizedBox(height: 8),
          if (pending.isEmpty)
            Text(
              '$name n\'a pas de mission en attente. $validated mission${validated > 1 ? 's' : ''} validée${validated > 1 ? 's' : ''} : autant de fleurs sur son arbre.',
              style: bodyStyle(15, weight: FontWeight.w700, height: 1.35),
            )
          else ...[
            Text('Cochez les missions que $name a bien faites, ou validez-les toutes.',
                style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: _style(AppColors.green),
                  onPressed: () => _toutValider(pending),
                  icon: const Icon(Icons.done_all_rounded),
                  label: Text(pending.length == 1 ? 'Valider' : 'Tout valider (${pending.length})'),
                ),
                if (_choix.isNotEmpty)
                  FilledButton.icon(
                    style: _style(AppColors.teal),
                    onPressed: () => _valider(_choix),
                    icon: const Icon(Icons.check_rounded),
                    label: Text('Valider la sélection (${_choix.length})'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<Lesson>>(
              future: LessonRepository.all(),
              builder: (context, snap) {
                final lessons = {for (final l in snap.data ?? const <Lesson>[]) l.id: l};
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final id in pending) _ligne(id, lessons[id], name)],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  static ButtonStyle _style(Color fond) => FilledButton.styleFrom(
        backgroundColor: fond,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        minimumSize: const Size(0, 48),
      );

  Widget _ligne(String id, Lesson? lesson, String name) {
    final coche = _choix.contains(id);
    void basculer() => setState(() {
          if (!_choix.remove(id)) _choix.add(id);
        });
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: coche ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: basculer,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Checkbox(
                  value: coche,
                  activeColor: AppColors.teal,
                  onChanged: (_) => basculer(),
                ),
                Expanded(
                  child: Text(
                    '$name dit avoir fait : ${lesson?.mission ?? id}',
                    style: bodyStyle(15, weight: FontWeight.w800, height: 1.3),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: AppColors.green, minimumSize: const Size(0, 44)),
                  onPressed: () => _valider([id]),
                  child: const Text('Valider'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
