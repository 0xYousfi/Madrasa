import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../app_state.dart';
import '../models/bilan.dart';
import '../models/frise.dart';
import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/quran.dart';
import '../models/tresors.dart';
import '../theme.dart';
import '../widgets/ecoute.dart';
import '../widgets/sourate_verset.dart';
import '../widgets/surah_card.dart';
import '../widgets/voix.dart';
import '../content/contenu.dart';

part 'bedtime/histoire.dart';
part 'bedtime/coran.dart';
part 'bedtime/bilan.dart';
part 'bedtime/invocations.dart';
part 'bedtime/bonne_nuit.dart';
part 'bedtime/hadith.dart';

/// La veillée des Explorateurs (« Histoire du soir ») : un rituel court et calme.
/// Chaque soir, une veillée différente (histoire du soir, Coran, petit bilan, invocations), à tour de rôle ;
/// chaque soir la même fin : l'invocation du coucher, puis « Bonne nuit ». Pas de question, pas de nouvelle étape.
/// Contenu : assets/veillee.json (brouillon, à valider par le comité).
class BedtimeScreen extends StatefulWidget {
  const BedtimeScreen({super.key});

  @override
  State<BedtimeScreen> createState() => _BedtimeScreenState();
}

const _night = Color(0xFF16213E);
const _card = Color(0xFF22305A);
const _soft = Color(0xFFC9D3EE);
const _gold = Color(0xFFF4E3A1);

/// Le bleu des versets de la veillée (assez clair sur le ciel de nuit).
const _bleuVeillee = Color(0xFF4C6BC0);

class _Veillee {
  _Veillee(this.json);

  final Map<String, dynamic> json;

  List<Map<String, dynamic>> get veillees =>
      [for (final v in json['veillees'] as List) v as Map<String, dynamic>];
  List<Map<String, dynamic>> get invocations =>
      [for (final v in json['invocations'] as List) v as Map<String, dynamic>];
  Map<String, dynamic> get coucher => json['coucher'] as Map<String, dynamic>;
}

class _BedtimeScreenState extends State<BedtimeScreen> {
  late final Future<_Veillee> _data = _load();
  int? _picked;
  bool _goodNight = false;

  /// La veillée déjà annoncée à voix haute (l'enfant sait ce qu'il fait ici).
  String? _annoncee;

  void _annoncer(String id) {
    if (_annoncee == id) return;
    _annoncee = id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Voix.jouer(['assets/audio/bilan/veillee-$id.mp3']);
    });
  }

  @override
  void dispose() {
    // En quittant la veillée, plus aucune voix.
    Ecoute.toutArreter();
    super.dispose();
  }

  Future<_Veillee> _load() async {
    final raw = jsonDecode(await Contenu.texte('assets/veillee.json')) as Map<String, dynamic>;
    return _Veillee(raw);
  }

  /// La veillée de ce soir : à tour de rôle, une par jour.
  int _tonight(int count) {
    return nightOfYear() % count;
  }

  @override
  Widget build(BuildContext context) {
    if (_goodNight) return _GoodNight(onClose: () => Navigator.of(context).maybePop());
    return Scaffold(
      backgroundColor: _night,
      body: SafeArea(
        child: FutureBuilder<_Veillee>(
          future: _data,
          builder: (context, snap) {
            final v = snap.data;
            if (v == null) return const Center(child: CircularProgressIndicator(color: _soft));
            final list = v.veillees;
            // Depuis « Ce soir, Papi raconte » sur le chemin, on arrive directement à l'histoire.
            final wanted = ModalRoute.of(context)?.settings.arguments;
            final asked = wanted is String ? list.indexWhere((x) => x['id'] == wanted) : -1;
            final index = _picked ?? (asked >= 0 ? asked : _tonight(list.length));
            final current = list[index];
            _annoncer(current['id'] as String);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Fermer',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded, color: _soft),
                    ),
                  ],
                ),
                const SizedBox(height: 120, child: CustomPaint(painter: _NightCamp(), size: Size.infinite)),
                const SizedBox(height: 10),
                Text('La veillée des Explorateurs',
                    textAlign: TextAlign.center, style: bodyStyle(14, weight: FontWeight.w800, color: _gold)),
                const SizedBox(height: 4),
                Text(current['titre'] as String,
                    textAlign: TextAlign.center, style: titleStyle(26, color: Colors.white)),
                const SizedBox(height: 6),
                Text(current['intro'] as String,
                    textAlign: TextAlign.center,
                    style: bodyStyle(15, weight: FontWeight.w600, color: _soft, height: 1.4)),
                const SizedBox(height: 6),
                Center(
                  child: VoiceButton(
                      label: 'Écouter', color: _gold, chemins: ['assets/audio/bilan/veillee-${current['id']}.mp3']),
                ),
                const SizedBox(height: 18),
                switch (current['id']) {
                  'histoire' => _Story(rounds: list.length),
                  'coran' => _Quran(rounds: list.length),
                  'bilan' => const _Bilan(),
                  _ => _Invocations(items: v.invocations),
                },
                const SizedBox(height: 18),
                _Coucher(data: v.coucher),
                const SizedBox(height: 18),
                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: () => setState(() => _goodNight = true),
                    icon: const Icon(Icons.nightlight_round),
                    label: const Text('Bonne nuit'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: _night,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      textStyle: titleStyle(20, color: _night),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text('Les autres veillées', style: bodyStyle(13, weight: FontWeight.w800, color: _soft)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < list.length; i++)
                      ChoiceChip(
                        label: Text(list[i]['titre'] as String),
                        selected: i == index,
                        onSelected: (_) => setState(() => _picked = i),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Un cadre sombre et doux pour chaque bloc de la veillée.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(22)),
      child: child,
    );
  }
}
