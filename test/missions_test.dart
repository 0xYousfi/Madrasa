import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/missions.dart';
import 'package:explorateurs/models/profiles.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/screens/parents_screen.dart';

// Décisions du 10 décembre 2026 (recette étape 2) : le compteur de l'enfant monte avec les
// missions validées ; le parent est relancé quand les missions s'accumulent ; il peut
// valider plusieurs missions d'un coup.

/// Une progression factice : [attente] missions dites faites le [jour], [validees] validées.
({Set<String> done, Map<String, String> dates}) _progression({
  int attente = 0,
  int validees = 0,
  String jour = '2026-12-10',
}) {
  final done = <String>{};
  final dates = <String, String>{};
  for (var i = 0; i < attente; i++) {
    done.addAll(['l$i', 'mission-faite:l$i']);
    dates['mission-faite:l$i'] = jour;
  }
  for (var i = 0; i < validees; i++) {
    done.addAll(['v$i', 'mission-faite:v$i', 'mission:v$i']);
    dates['mission-faite:v$i'] = '2026-11-01';
  }
  return (done: done, dates: dates);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 10, 18);

  group('relancer le parent', () {
    test('rien en attente : pas de repère', () {
      final p = _progression(validees: 8);
      final r = RelanceParent.de(p.done, p.dates);
      expect(r.enAttente, 0, reason: 'les missions validées ne comptent pas');
      expect(r.aRelancer(now), isFalse);
    });

    test('quelques missions récentes : pas encore de repère', () {
      final p = _progression(attente: RelanceParent.seuil - 1, jour: '2026-12-08');
      expect(RelanceParent.de(p.done, p.dates).aRelancer(now), isFalse);
    });

    test('5 missions ou plus : le repère s\'allume', () {
      final p = _progression(attente: RelanceParent.seuil);
      final r = RelanceParent.de(p.done, p.dates);
      expect(r.enAttente, 5);
      expect(r.aRelancer(now), isTrue);
    });

    test('la plus ancienne attend depuis plus de 3 jours : le repère s\'allume', () {
      final trois = _progression(attente: 1, jour: '2026-12-07');
      expect(RelanceParent.de(trois.done, trois.dates).joursAttente(now), 3);
      expect(RelanceParent.de(trois.done, trois.dates).aRelancer(now), isFalse);
      final quatre = _progression(attente: 1, jour: '2026-12-06');
      expect(RelanceParent.de(quatre.done, quatre.dates).aRelancer(now), isTrue);
    });

    test('une mission sans date (ancienne version) ne compte que pour le nombre', () {
      final p = _progression(attente: 2);
      final r = RelanceParent.de(p.done, {});
      expect(r.plusAncienne, isNull);
      expect(r.aRelancer(now), isFalse);
    });

    test('toute la famille : le total et la plus ancienne', () {
      final a = _progression(attente: 3, jour: '2026-12-09');
      final b = _progression(attente: 2, jour: '2026-12-01');
      final f = RelanceParent.famille([
        RelanceParent.de(a.done, a.dates),
        RelanceParent.de(b.done, b.dates),
        RelanceParent.rien,
      ]);
      expect(f.enAttente, 5);
      expect(f.plusAncienne, DateTime.parse('2026-12-01'));
      expect(f.joursAttente(now), 9);
      expect(f.aRelancer(now), isTrue);
    });

    test('la phrase du bandeau, sans pluriel entre parenthèses', () {
      expect(const RelanceParent(enAttente: 1).phrase, '1 mission attend votre validation');
      expect(const RelanceParent(enAttente: 6).phrase, '6 missions attendent votre validation');
    });

    test('un profil se lit sans le charger (« Qui joue ? »)', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ProgressStore();
      await store.useProfile('relance-profil');
      for (var i = 0; i < 6; i++) {
        store.markDone('l$i');
        store.claimMission('l$i');
      }
      final prefs = await SharedPreferences.getInstance();
      final r = RelanceParent.duProfil(prefs, 'relance-profil');
      expect(r.enAttente, 6);
      expect(r.plusAncienne, isNotNull, reason: 'le jour où l\'enfant l\'a dite faite est enregistré');
      expect(r.aRelancer(DateTime.now()), isTrue);
      expect(RelanceParent.duProfil(prefs, 'personne').enAttente, 0);
    });
  });

  group('les bonnes actions de l\'enfant', () {
    test('le compteur monte avec les missions validées, jamais avec celles à faire', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ProgressStore();
      await store.useProfile('bonnes-actions');
      store.markDone('a');
      store.markDone('b');
      expect(bonnesActions(store), 0, reason: 'finir une leçon n\'ajoute pas de dette');
      store.claimMission('a');
      expect(bonnesActions(store), 0);
      store.validateMission('a');
      expect(bonnesActions(store), 1);
    });
  });

  group('valider plusieurs missions', () {
    test('tout valider d\'un coup, enregistré, une seule notification', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ProgressStore();
      await store.useProfile('tout-valider');
      for (final id in ['a', 'b', 'c']) {
        store.markDone(id);
        store.claimMission(id);
      }
      var notifications = 0;
      store.addListener(() => notifications++);
      store.validateMissions(store.pendingMissions);
      expect(notifications, 1);
      expect(store.pendingMissions, isEmpty);
      expect(store.validatedMissions.toSet(), {'a', 'b', 'c'});
      expect(store.last, 'c', reason: 'valider ne change pas la dernière étape');
      store.validateMissions(['a']);
      expect(notifications, 1, reason: 'déjà validée : rien ne change');

      final again = ProgressStore();
      await again.useProfile('tout-valider');
      expect(again.validatedMissions.toSet(), {'a', 'b', 'c'}, reason: 'enregistré sur l\'appareil');
    });

    testWidgets('espace parents : bandeau, sélection multiple et « Tout valider »', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await profileStore.load();
        final adam = profileStore.add(name: 'Adam', age: AgeBand.moyens, avatar: 'chouette');
        profileStore.select(adam.id);
        await progressStore.load(profileId: adam.id);
      });
      for (final id in ['a', 'b', 'c']) {
        progressStore.markDone(id);
        progressStore.claimMission(id);
      }
      await tester.pumpWidget(const MaterialApp(home: ParentsScreen()));
      await tester.pump();
      expect(find.text('3 missions attendent votre validation'), findsOneWidget);
      expect(find.text('MISSIONS À VALIDER (3)'), findsOneWidget);

      // Cocher une mission, puis valider la sélection.
      await tester.tap(find.text('Adam dit avoir fait : a'));
      await tester.pump();
      await tester.tap(find.text('Valider la sélection (1)'));
      await tester.pump();
      expect(progressStore.isValidated('a'), isTrue);
      expect(progressStore.isValidated('b'), isFalse);
      expect(find.text('2 missions attendent votre validation'), findsOneWidget);

      // Tout valider, avec une confirmation.
      await tester.tap(find.text('Tout valider (2)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Tout valider'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(progressStore.pendingMissions, isEmpty);
      expect(find.textContaining('missions attendent votre validation'), findsNothing);
      expect(find.textContaining('n\'a pas de mission en attente'), findsOneWidget);
    });
  });
}
