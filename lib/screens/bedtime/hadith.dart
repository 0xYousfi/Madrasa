part of '../bedtime_screen.dart';

// Un hadith ou une invocation : le texte arabe, sa traduction, et deux voix séparées.

/// Le texte arabe en grand, la traduction française en dessous, et deux boutons : la voix
/// arabe (quand elle est enregistrée : assets/audio/bilan/<cle>-ar.mp3) et la traduction
/// (assets/audio/bilan/<cle>-fr.mp3). Une seule voix à la fois, comme partout.
class _Hadith extends StatelessWidget {
  const _Hadith({required this.arabe, required this.sens, required this.cle, this.source});

  final String arabe;
  final String sens;
  final String cle;
  final String? source;

  String get _ar => 'assets/audio/bilan/$cle-ar.mp3';
  String get _fr => 'assets/audio/bilan/$cle-fr.mp3';

  static Future<Set<String>> _connus() async {
    try {
      return (await Contenu.manifeste()).fichiers.keys.toSet();
    } catch (_) {
      return const {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Set<String>>(
      future: _connus(),
      builder: (context, snap) {
        final connus = snap.data ?? const <String>{};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(arabe,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: quranStyle(28, color: Colors.white)),
            const SizedBox(height: 4),
            Text('« $sens »',
                textAlign: TextAlign.center,
                style: bodyStyle(15, weight: FontWeight.w600, color: _soft, height: 1.4)),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (connus.contains(_ar))
                  _VoixBouton(label: 'En arabe', onTap: () => Voix.jouer([_ar])),
                if (connus.contains(_fr))
                  _VoixBouton(label: 'En français', onTap: () => Voix.jouer([_fr])),
              ],
            ),
            if (source != null) ...[
              const SizedBox(height: 8),
              Text('Source : $source',
                  textAlign: TextAlign.center, style: bodyStyle(12, weight: FontWeight.w600, color: _soft)),
            ],
          ],
        );
      },
    );
  }
}

class _VoixBouton extends StatelessWidget {
  const _VoixBouton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.volume_up_rounded, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: _gold,
        side: BorderSide(color: _gold.withValues(alpha: 0.7)),
        shape: const StadiumBorder(),
      ),
    );
  }
}
