import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:shared_preferences/shared_preferences.dart';

import '../app_state.dart';
import '../models/curriculum.dart';
import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/missions.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/revision.dart';
import '../models/sauvegarde.dart';
import '../models/screen_time.dart';
import '../models/tresors.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';
import '../widgets/repere_parent.dart';

part 'parents/cartes.dart';
part 'parents/missions.dart';
part 'parents/progression.dart';
part 'parents/sauvegarde.dart';

/// Espace parents (derrière la porte parentale) : un onglet par enfant.
/// Missions à valider, feu vert des niveaux, progression, gestion du profil.
class ParentsScreen extends StatefulWidget {
  const ParentsScreen({super.key});

  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  static const _border = Color(0xFFDDE1E7);

  String? _viewedId;
  ProgressStore? _other;

  @override
  void initState() {
    super.initState();
    // Le temps passé dans l'espace parents ne compte pas pour l'enfant
    // (après l'image : on ne prévient pas les écouteurs pendant la construction).
    WidgetsBinding.instance.addPostFrameCallback((_) => screenTime.pause());
    final p = profileStore.active ?? (profileStore.profiles.isEmpty ? null : profileStore.profiles.first);
    if (p != null) _load(p.id);
  }

  @override
  void dispose() {
    _other?.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) => screenTime.resume());
    super.dispose();
  }

  /// L'enfant qui joue garde la progression partagée ; un autre enfant est chargé à part,
  /// pour que l'espace enfant ne change pas de profil.
  void _load(String id) {
    _other?.dispose();
    _other = null;
    if (id != progressStore.profileId) {
      _other = ProgressStore()..load(profileId: id);
    }
    _viewedId = id;
  }

  void _view(String id) => setState(() => _load(id));

  ProgressStore get _store => _other ?? progressStore;

  Future<void> _rename(ChildProfile p) async {
    final controller = TextEditingController(text: p.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renommer'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(labelText: 'Prénom ou surnom'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    profileStore.rename(p.id, name);
    if (p.id == progressStore.profileId) appState.childName = name.trim();
  }

  Future<void> _delete(ChildProfile p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le profil de ${p.name} ?'),
        content: const Text(
            'Sa progression, son arbre et ses missions seront effacés de cet appareil. On ne peut pas revenir en arrière.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB4232A)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final wasPlaying = p.id == progressStore.profileId;
    profileStore.remove(p.id);
    screenTime.forget(p.id);
    if (wasPlaying) await progressStore.useProfile(null);
    final next = profileStore.profiles;
    if (next.isEmpty) {
      if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
      return;
    }
    if (mounted) _view(next.first.id);
  }

  /// « n missions attendent votre validation », pour toute la famille, en haut de l'espace parents.
  Widget _bandeau(List<ChildProfile> profiles) {
    final prefs = progressStore.prefs;
    final parEnfant = {
      for (final p in profiles)
        p: p.id == _store.profileId
            ? RelanceParent.duStore(_store)
            : (p.id == progressStore.profileId
                ? RelanceParent.duStore(progressStore)
                : (prefs == null ? RelanceParent.rien : RelanceParent.duProfil(prefs, p.id))),
    };
    final attente = [for (final e in parEnfant.entries) if (e.value.enAttente > 0) e];
    return BandeauRelance(
      relance: RelanceParent.famille(parEnfant.values),
      detail: profiles.length > 1 && attente.isNotEmpty
          ? attente.map((e) => '${e.key.name} : ${e.value.enAttente}').join(' · ')
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([profileStore, _store, screenTime]),
          builder: (context, _) {
            final profiles = profileStore.profiles;
            final viewed = _viewedId == null ? null : profileStore.byId(_viewedId!);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              children: [
                Row(
                  children: [
                    const RoundBackButton(label: 'Retour à l\'espace enfant', borderColor: _border),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Espace parents', style: titleStyle(24))),
                    const Icon(Icons.lock_outline_rounded, color: AppColors.muted),
                  ],
                ),
                const SizedBox(height: 12),
                _bandeau(profiles),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in profiles)
                      ChoiceChip(
                        avatar: Avatar(id: p.avatar, size: 24),
                        label: Text('${p.name} · ${p.age.label}'),
                        selected: p.id == _viewedId,
                        onSelected: (_) => _view(p.id),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (viewed == null)
                  Text('Aucun profil pour l\'instant.', style: bodyStyle(15, color: AppColors.muted))
                else ...[
                  _MissionsCard(key: ValueKey(viewed.id), store: _store, profile: viewed),
                  const SizedBox(height: 12),
                  _FamilyCard(border: _border, name: viewed.name),
                  const SizedBox(height: 12),
                  _LevelsCard(border: _border, store: _store),
                  const SizedBox(height: 12),
                  SoftCard(
                    borderColor: _border,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Progression par univers', style: titleStyle(18)),
                        const SizedBox(height: 10),
                        _UniverseProgress(store: _store),
                        const Divider(height: 20),
                        // Son propre Material : la carte a un fond, qui cacherait l'effet du toucher.
                        Material(
                          type: MaterialType.transparency,
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Débloquer toutes les étapes', style: bodyStyle(15)),
                            subtitle: Text('Sinon, chaque étape s\'ouvre quand la précédente est terminée.',
                                style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
                            value: _store.unlockAll,
                            activeTrackColor: AppColors.green,
                            onChanged: _store.setUnlockAll,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LastStepCard(border: _border, store: _store),
                  const SizedBox(height: 12),
                  _TresorsCard(border: _border, store: _store),
                  const SizedBox(height: 12),
                  _ScreenTimeCard(profile: viewed, border: _border),
                  const SizedBox(height: 12),
                  SoftCard(
                    borderColor: _border,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profil de ${viewed.name}', style: titleStyle(18)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                              onPressed: () => _rename(viewed),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Renommer'),
                            ),
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                              onPressed: _store.reset,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: const Text('Recommencer sa progression'),
                            ),
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: const Color(0xFFB4232A)),
                              onPressed: () => _delete(viewed),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Supprimer le profil'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                // La sauvegarde concerne tout l'appareil (tous les enfants).
                const SizedBox(height: 12),
                _SauvegardeCard(border: _border),
              ],
            );
          },
        ),
      ),
    );
  }
}
