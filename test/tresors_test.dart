import 'dart:convert';
import 'dart:io';

import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/models/tresors.dart';
import 'package:explorateurs/widgets/tresors_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Les trésors : le catalogue (assets/tresors.json), les règles et ce qui est gardé (models/tresors.dart).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  final json = jsonDecode(File('assets/tresors.json').readAsStringSync()) as Map<String, dynamic>;
  final tous = [for (final t in json['tresors'] as List) Tresor.fromJson(t as Map<String, dynamic>)];

  test('le catalogue est complet et cohérent', () {
    final familles = {for (final f in json['familles'] as List) (f as Map)['id']};
    final ids = {for (final t in tous) t.id};
    expect(ids.length, tous.length, reason: 'identifiants uniques');
    final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
    final niveaux = {for (final l in path['levels'] as List) (l as Map)['id']};
    final frise = jsonDecode(File('assets/frise.json').readAsStringSync()) as Map<String, dynamic>;
    final recits = {for (final r in frise['recits'] as List) (r as Map)['id']};
    final main = File('lib/main.dart').readAsStringSync();
    const types = {
      'lecons', 'missions', 'chapitre', 'toutes', 'sourates', 'recit', 'ancrees', 'jours', 'revisions',
      'pauses', 'pauses-chapitre', 'niveau-jeu', 'evenement',
    };
    for (final t in tous) {
      expect(familles, contains(t.famille), reason: t.id);
      expect(iconesTresors.keys, contains(t.icone), reason: t.id);
      expect(types, contains(t.regle['type']), reason: t.id);
      expect(RegExp(r'[؀-ۿ]').hasMatch(t.ar), isTrue, reason: '${t.id} : nom arabe');
      expect(t.comment.split(RegExp(r'\s+')).length, lessThanOrEqualTo(15), reason: '${t.id} : phrase courte');
      if (t.lien != null) expect(main, contains("'${t.lien}'"), reason: '${t.id} : écran ${t.lien}');
      switch (t.regle['type']) {
        case 'chapitre':
          expect(niveaux, contains(t.regle['niveau']), reason: t.id);
        case 'recit':
          expect(recits, contains(t.regle['recit']), reason: t.id);
        case 'toutes':
          for (final l in t.regle['lecons'] as List) {
            expect(File('assets/lessons/$l.json').existsSync(), isTrue, reason: '${t.id} : $l');
          }
      }
    }
  });

  test('chaque trésor a sa voix : l\'annonce et comment le trouver', () {
    for (final t in tous) {
      expect(File('medias/audio/${t.voixAnnonce}').existsSync(), isTrue, reason: t.voixAnnonce);
      expect(File('medias/audio/${t.voixComment}').existsSync(), isTrue, reason: t.voixComment);
    }
  });

  EtatEnfant etat({
    Set<String> done = const {},
    Map<String, int> evenements = const {},
    int jours = 0,
    int revisions = 0,
    Map<String, (int, int)> recits = const {},
  }) =>
      EtatEnfant(
        done: done,
        evenements: evenements,
        jours: jours,
        revisions: revisions,
        ancrees: 0,
        sourates: 0,
        niveauJeu: 0,
        universLecon: const {'l1': 'bon-caractere', 'l2': 'pratique', 'l3': 'bon-caractere'},
        recits: recits,
        pausesParChapitre: const {'graine': ['g1', 'g2']},
      );

  test('les règles : rien ne se perd, tout se compte au total', () {
    expect(regleOk({'type': 'lecons', 'min': 1}, etat(done: {'pause:g1'})), isFalse);
    expect(regleOk({'type': 'lecons', 'min': 1}, etat(done: {'l1'})), isTrue);
    expect(regleOk({'type': 'missions', 'min': 2, 'univers': 'bon-caractere'},
        etat(done: {'mission:l1', 'mission:l2'})), isFalse);
    expect(regleOk({'type': 'missions', 'min': 2, 'univers': 'bon-caractere'},
        etat(done: {'mission:l1', 'mission:l3'})), isTrue);
    expect(regleOk({'type': 'chapitre', 'niveau': 'graine'}, etat(done: {'defi:graine'})), isTrue);
    expect(regleOk({'type': 'jours', 'min': 3}, etat(jours: 3)), isTrue);
    expect(regleOk({'type': 'evenement', 'nom': 'frise', 'min': 1}, etat()), isFalse);
    expect(regleOk({'type': 'evenement', 'nom': 'frise', 'min': 1}, etat(evenements: {'frise': 1})), isTrue);
    expect(regleOk({'type': 'recit', 'recit': 'sira'}, etat(recits: {'sira': (14, 15)})), isFalse);
    expect(regleOk({'type': 'recit', 'recit': 'sira'}, etat(recits: {'sira': (15, 15)})), isTrue);
    expect(regleOk({'type': 'pauses-chapitre'}, etat(done: {'pause-ok:g1'})), isFalse);
    expect(regleOk({'type': 'pauses-chapitre'}, etat(done: {'pause-ok:g1', 'pause-ok:g2'})), isTrue);
  });

  test('une veillée compte une fois par jour ; les jours venus se comptent sans série', () async {
    await progressStore.load(profileId: 'tr1');
    final lundi = DateTime(2026, 12, 7, 19);
    await tresors.noter('veillee', parJour: true, now: lundi);
    await tresors.noter('veillee', parJour: true, now: lundi);
    expect(tresors.evenement('veillee'), 1);
    await tresors.noter('veillee', parJour: true, now: lundi.add(const Duration(days: 3)));
    expect(tresors.evenement('veillee'), 2);
    await tresors.noter('frise');
    await tresors.noter('frise');
    expect(tresors.evenement('frise'), 2);

    final avant = tresors.joursVenus;
    tresors.jourVenu(lundi);
    tresors.jourVenu(lundi);
    tresors.jourVenu(lundi.add(const Duration(days: 9)));
    expect(tresors.joursVenus, avant + 2);
  });

  test('le préféré se garde par profil', () async {
    await progressStore.load(profileId: 'tr2');
    tresors.choisirPrefere('premier-pas');
    expect(tresors.prefere, 'premier-pas');
    await progressStore.load(profileId: 'tr3');
    expect(tresors.prefere, isNull);
    await progressStore.load(profileId: 'tr2');
    expect(tresors.prefere, 'premier-pas');
  });
}
