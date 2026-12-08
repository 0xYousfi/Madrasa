part of '../parents_screen.dart';

// La sauvegarde de la progression : un code que le parent garde, et qu'il colle pour tout retrouver.

/// La carte « Sauvegarde » (models/sauvegarde.dart) : créer un code, ou restaurer depuis un code.
class _SauvegardeCard extends StatefulWidget {
  const _SauvegardeCard({required this.border});

  final Color border;

  @override
  State<_SauvegardeCard> createState() => _SauvegardeCardState();
}

class _SauvegardeCardState extends State<_SauvegardeCard> {
  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _prefs = p);
    }).catchError((_) {});
  }

  String _depuis(String? jour) {
    if (jour == null) return 'Aucune sauvegarde pour l\'instant.';
    final jours = DateTime.now().difference(DateTime.parse(jour)).inDays;
    final quand = jours <= 0 ? 'aujourd\'hui' : (jours == 1 ? 'hier' : 'il y a $jours jours');
    return 'Dernier code créé : $quand.';
  }

  Future<void> _creer() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final code = Sauvegarde.exporter(prefs);
    setState(() {});
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Votre code de sauvegarde'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Le code est copié. Collez-le dans vos notes ou envoyez-le-vous par e-mail : '
                'il contient la progression de tous les enfants de cet appareil.',
                style: bodyStyle(14, weight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFF1F3F5), borderRadius: BorderRadius.circular(10)),
                child: SelectableText(code.length > 160 ? '${code.substring(0, 160)}…' : code,
                    style: bodyStyle(12, weight: FontWeight.w500, color: AppColors.muted)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: code)),
            child: const Text('Copier à nouveau'),
          ),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('C\'est noté')),
        ],
      ),
    );
  }

  Future<void> _restaurer() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final champ = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurer une sauvegarde'),
        content: TextField(
          controller: champ,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Collez ici le code (il commence par EXPLO1:)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(context).pop(champ.text), child: const Text('Continuer')),
        ],
      ),
    );
    champ.dispose();
    if (code == null || !mounted) return;
    final lu = Sauvegarde.lire(code);
    if (lu == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ce code n\'est pas valable. Vérifiez qu\'il est copié en entier.')));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remplacer la progression ?'),
        content: Text(
          'Sauvegarde du ${lu.date}, ${lu.profils} profil${lu.profils > 1 ? 's' : ''}. '
          'Tout ce qui est enregistré sur cet appareil sera remplacé par cette sauvegarde.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Restaurer')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await Sauvegarde.restaurer(prefs, code);
    await profileStore.load();
    await progressStore.load(profileId: profileStore.active?.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sauvegarde restaurée.')));
    // On repart de « Qui joue ? », avec les profils retrouvés.
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    final derniere = prefs == null ? null : Sauvegarde.derniere(prefs);
    final ancienne = derniere == null || DateTime.now().difference(DateTime.parse(derniere)).inDays >= 30;
    return SoftCard(
      borderColor: widget.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sauvegarde', style: titleStyle(18)),
          const SizedBox(height: 4),
          Text(
            'Tout est enregistré sur cet appareil. Pour ne rien perdre (nouveau téléphone, navigateur vidé), '
            'créez un code de sauvegarde et gardez-le. Pensez à en créer un nouveau de temps en temps.',
            style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Text(_depuis(derniere),
              style: bodyStyle(13,
                  weight: FontWeight.w800, color: ancienne ? const Color(0xFFB7791F) : AppColors.green)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              FilledButton.icon(
                onPressed: prefs == null ? null : _creer,
                icon: const Icon(Icons.save_alt_rounded),
                label: const Text('Créer un code de sauvegarde'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.green),
              ),
              TextButton.icon(
                onPressed: prefs == null ? null : _restaurer,
                icon: const Icon(Icons.restore_rounded),
                label: const Text('Restaurer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
