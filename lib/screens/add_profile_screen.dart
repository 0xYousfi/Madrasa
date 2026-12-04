import 'package:flutter/material.dart';

import '../models/profiles.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';

/// Ajouter un enfant : prénom ou surnom, tranche d'âge, dessin. Rien d'autre.
class AddProfileScreen extends StatefulWidget {
  const AddProfileScreen({super.key});

  @override
  State<AddProfileScreen> createState() => _AddProfileScreenState();
}

class _AddProfileScreenState extends State<AddProfileScreen> {
  final _name = TextEditingController();
  AgeBand _age = AgeBand.moyens;
  String _avatar = avatarIds.first;

  @override
  void initState() {
    super.initState();
    // Un dessin pas encore pris par un frère ou une sœur, si possible.
    final taken = profileStore.profiles.map((p) => p.avatar).toSet();
    _avatar = avatarIds.firstWhere((a) => !taken.contains(a), orElse: () => avatarIds.first);
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    profileStore.add(name: name, age: _age, avatar: _avatar);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _name.text.trim().isNotEmpty;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: RoundBackButton()),
            const SizedBox(height: 14),
            Text('Ajouter un enfant', style: titleStyle(30)),
            const SizedBox(height: 18),
            Text('Prénom ou surnom', style: bodyStyle(15, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              style: bodyStyle(18, weight: FontWeight.w800),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                counterText: '',
                hintText: 'Son prénom ou son surnom',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: AppColors.line, width: 2),
                ),
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 4),
            Text('Pas besoin du nom de famille.', style: bodyStyle(13, color: AppColors.muted)),
            const SizedBox(height: 18),
            Text('Son âge', style: bodyStyle(15, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final a in AgeBand.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _Choice(
                        selected: _age == a,
                        onTap: () => setState(() => _age = a),
                        child: Text(a.label,
                            style: bodyStyle(15,
                                weight: FontWeight.w800,
                                color: _age == a ? AppColors.green : AppColors.ink)),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Son dessin', style: bodyStyle(15, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final a in avatarIds)
                  Semantics(
                    label: avatarNames[a],
                    selected: _avatar == a,
                    child: _Choice(
                      selected: _avatar == a,
                      onTap: () => setState(() => _avatar = a),
                      height: null,
                      child: Avatar(id: a, size: 72),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Tout reste sur cet appareil. Aucune photo, aucune date de naissance.',
                style: bodyStyle(13, color: AppColors.muted)),
            const SizedBox(height: 14),
            SizedBox(
              height: 60,
              child: FilledButton(
                onPressed: ready ? _save : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  textStyle: titleStyle(22, color: Colors.white),
                ),
                child: const Text('C\'est parti !'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.selected, required this.onTap, required this.child, this.height = 52});

  final bool selected;
  final double? height;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.goodBg : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: selected ? AppColors.green : AppColors.line, width: selected ? 3 : 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(height: height, child: Center(child: child)),
      ),
    );
  }
}
