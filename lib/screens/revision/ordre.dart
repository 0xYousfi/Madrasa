part of '../revision_screen.dart';

// « Remets dans l'ordre » : des moments de la frise, à toucher du premier au dernier.

class _Ordre extends StatefulWidget {
  const _Ordre({super.key, required this.o, required this.onFini});

  final OrdreRevision o;
  final void Function(bool juste) onFini;

  @override
  State<_Ordre> createState() => _OrdreState();
}

class _OrdreState extends State<_Ordre> {
  /// Les moments mélangés (index dans le bon ordre).
  late final List<int> _melange = List.generate(widget.o.moments.length, (i) => i)..shuffle();

  /// Combien de moments sont déjà bien placés (les premiers du bon ordre).
  int _places = 0;
  int _erreurs = 0;
  int? _faux;

  bool get _fini => _places >= widget.o.moments.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _lire();
    });
  }

  void _lire() => Voix.jouer([
        widget.o.voixConsigne,
        for (final i in _melange) widget.o.moments[i].$2,
      ]);

  void _toucher(int i) {
    if (_fini || i < _places) return;
    if (i == _places) {
      HapticFeedback.selectionClick();
      setState(() {
        _places++;
        _faux = null;
      });
      Voix.jouer([
        widget.o.moments[i].$2,
        if (_fini && widget.o.voixRetour != null) widget.o.voixRetour!,
        if (_fini) Voix.bravo(),
      ]);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _erreurs++;
        _faux = i;
      });
      Voix.jouer([OrdreRevision.voixPasEncore]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.o;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(o.titre ?? 'Remets dans l\'ordre · ${o.recit}', style: bodyStyle(14, weight: FontWeight.w700, color: _bleu)),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(o.consigne, style: titleStyle(20))),
            const SizedBox(width: 10),
            VoiceButton(
              label: 'Écouter la consigne et les moments',
              color: _bleu,
              chemins: [o.voixConsigne, for (final i in _melange) o.moments[i].$2],
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final i in _melange)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: i < _places ? const Color(0xFFE3F4E1) : (_faux == i ? const Color(0xFFFBE6E2) : Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                    color: i < _places ? AppColors.green : (_faux == i ? const Color(0xFFE8705F) : AppColors.line),
                    width: 2),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _toucher(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _places ? AppColors.green : const Color(0xFFEDEFF2),
                        ),
                        child: Text(i < _places ? '${i + 1}' : '?',
                            style: bodyStyle(16, weight: FontWeight.w800, color: i < _places ? Colors.white : AppColors.muted)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(o.moments[i].$1, style: bodyStyle(17, weight: FontWeight.w800))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_fini) ...[
          const SizedBox(height: 4),
          Text(_erreurs == 0 ? 'Parfait, tout est dans l\'ordre !' : 'Bravo, c\'est le bon ordre maintenant !',
              style: bodyStyle(16, weight: FontWeight.w700)),
          if (o.retour != null && o.retour!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(o.retour!, style: bodyStyle(16)),
          ],
          const SizedBox(height: 16),
          PillButton(label: 'Terminer', background: _bleu, onPressed: () => widget.onFini(_erreurs <= 1)),
        ],
      ],
    );
  }
}
