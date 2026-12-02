import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/curriculum.dart';
import 'package:explorateurs/models/journey.dart';
import 'package:explorateurs/models/profiles.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/models/tree_stats.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Profils', () {
    test('la progression d\'avant les profils devient le premier profil', () async {
      SharedPreferences.setMockInitialValues({
        'progress.done': ['lecon-a', 'lecon-b'],
        'progress.last': 'lecon-b',
      });
      final profiles = ProfileStore();
      await profiles.load();
      expect(profiles.profiles, hasLength(1));
      final p = profiles.profiles.single;
      expect(p.name, ProfileStore.legacyName);
      expect(profiles.active?.id, p.id);

      final progress = ProgressStore();
      await progress.load(profileId: p.id);
      expect(progress.done, {'lecon-a', 'lecon-b'});
      expect(progress.last, 'lecon-b');

      final prefs = await SharedPreferences.getInstance();
      expect(ProgressStore.hasLegacy(prefs), isFalse, reason: 'les anciennes clés sont rangées');
    });

    test('chaque enfant a sa propre progression', () async {
      SharedPreferences.setMockInitialValues({});
      final profiles = ProfileStore();
      await profiles.load();
      expect(profiles.profiles, isEmpty);
      final adam = profiles.add(name: ' Adam ', age: AgeBand.moyens, avatar: 'chouette');
      final nour = profiles.add(name: 'Nour', age: AgeBand.petits, avatar: 'abeille');
      expect(adam.name, 'Adam');
      expect(adam.id, isNot(nour.id));

      final progress = ProgressStore();
      await progress.useProfile(adam.id);
      progress.markDone('lecon-a');
      await progress.useProfile(nour.id);
      expect(progress.done, isEmpty);
      progress.markDone('lecon-b');
      await progress.useProfile(adam.id);
      expect(progress.done, {'lecon-a'});

      final prefs = await SharedPreferences.getInstance();
      expect(ProgressStore.doneOf(prefs, nour.id), {'lecon-b'});
    });

    test('les profils restent après avoir fermé l\'appli', () async {
      SharedPreferences.setMockInitialValues({});
      final first = ProfileStore();
      await first.load();
      final sami = first.add(name: 'Sami', age: AgeBand.grands, avatar: 'chameau');
      first.select(sami.id);
      first.setParentCode('2468');

      final again = ProfileStore();
      await again.load();
      expect(again.profiles.single.name, 'Sami');
      expect(again.profiles.single.age, AgeBand.grands);
      expect(again.active?.id, sami.id);
      expect(again.checkCode('2468'), isTrue);
      expect(again.checkCode('0000'), isFalse);
    });

    test('supprimer un profil efface aussi sa progression', () async {
      SharedPreferences.setMockInitialValues({});
      final profiles = ProfileStore();
      await profiles.load();
      final p = profiles.add(name: 'Adam', age: AgeBand.moyens, avatar: 'chouette');
      final progress = ProgressStore();
      await progress.useProfile(p.id);
      progress.markDone('lecon-a');
      profiles.remove(p.id);
      final prefs = await SharedPreferences.getInstance();
      expect(profiles.profiles, isEmpty);
      expect(ProgressStore.doneOf(prefs, p.id), isEmpty);
    });

    test('missions : l\'enfant dit, le parent valide, une fleur éclot', () async {
      SharedPreferences.setMockInitialValues({});
      final progress = ProgressStore();
      await progress.useProfile('p1');
      progress.markDone('a');
      expect(progress.isClaimed('a'), isFalse);
      progress.claimMission('a');
      expect(progress.isClaimed('a'), isTrue);
      expect(progress.pendingMissions, ['a']);
      progress.validateMission('a');
      expect(progress.isValidated('a'), isTrue);
      expect(progress.pendingMissions, isEmpty);
      expect(progress.validatedMissions, ['a']);
      expect(progress.last, 'a', reason: 'une mission ne change pas la dernière étape');

      final again = ProgressStore();
      await again.useProfile('p1');
      expect(again.isValidated('a'), isTrue, reason: 'enregistré sur l\'appareil');
      expect(again.doneSince(DateTime.now().subtract(const Duration(days: 6))), contains('a'));
      expect(again.doneSince(DateTime.now().add(const Duration(days: 2))), isEmpty);
    });

    test('renommer un profil', () async {
      SharedPreferences.setMockInitialValues({});
      final profiles = ProfileStore();
      await profiles.load();
      final p = profiles.add(name: 'Explorateur', age: AgeBand.moyens, avatar: 'chouette');
      profiles.rename(p.id, '  Adam ');
      expect(profiles.byId(p.id)?.name, 'Adam');
      profiles.rename(p.id, '   ');
      expect(profiles.byId(p.id)?.name, 'Adam', reason: 'un nom vide est refusé');
    });
  });

  group('L\'arbre', () {
    final levels = [
      Level(id: 'graine', title: 'La graine', subtitle: '', steps: const [
        PathStep(title: 'A', universe: 'sira', lessonId: 'a'),
        PathStep(title: 'B', universe: 'sira', lessonId: 'b'),
        PathStep(title: 'C', universe: 'coran', lessonId: 'c'),
        PathStep(title: 'Défi', challengeLevel: 'graine'),
      ]),
    ];

    test('une feuille par leçon, sur la branche de son univers', () {
      final s = TreeStats.of(levels, {'a', 'c', 'defi:graine'});
      expect(s.leaves, 2);
      expect(s.byUniverse['sira'], 1);
      expect(s.byUniverse['coran'], 1);
      expect(s.fruits, 1, reason: 'toutes les leçons du Coran sont finies');
    });

    test('une fleur par mission validée, et l\'arbre ne fait que grandir', () {
      final a = TreeStats.of(levels, {'a'});
      final b = TreeStats.of(levels, {'a', 'b', 'mission:a'});
      expect(b.flowers, 1);
      expect(b.leaves, greaterThan(a.leaves));
      expect(b.stage, greaterThanOrEqualTo(a.stage));
      expect(TreeStats.of(levels, {}).stage, 0);
    });
  });
}
