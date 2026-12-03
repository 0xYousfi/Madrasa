import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/models/curriculum.dart';
import 'package:explorateurs/models/tree_stats.dart';
import 'package:explorateurs/widgets/celebrations.dart';
import 'package:explorateurs/widgets/growing_tree.dart';
import 'package:explorateurs/widgets/journey_map.dart';
import 'package:explorateurs/widgets/sky.dart';

/// Les animations dessinées : le ciel à toute heure, l'arbre, la leçon.
void main() {
  tearDown(() => debugSkyHour = null);

  test('le ciel suit l\'heure', () {
    debugSkyHour = 6;
    expect(skyPhase(), SkyPhase.aube);
    debugSkyHour = 12;
    expect(skyPhase(), SkyPhase.jour);
    debugSkyHour = 19;
    expect(skyPhase(), SkyPhase.soir);
    debugSkyHour = 23;
    expect(skyPhase(), SkyPhase.nuit);
    debugSkyHour = 3;
    expect(skyPhase(), SkyPhase.nuit);
  });

  const steps = [
    PathStep(title: 'Un', universe: 'sira', lessonId: 'a'),
    PathStep(title: 'Deux', universe: 'sira', lessonId: 'b'),
    PathStep(title: 'Trois', universe: 'coran', lessonId: 'c'),
  ];
  Widget map(List<StopState> states) => MaterialApp(
        home: Scaffold(
          body: JourneyMap(
            walkedColor: Colors.green,
            avatarId: 'abeille',
            sections: [
              MapSection(stops: [
                for (var i = 0; i < steps.length; i++)
                  MapStop(step: steps[i], state: states[i], color: Colors.teal, onTap: () {}),
              ]),
            ],
          ),
        ),
      );

  for (final hour in [3.0, 6.0, 12.0, 19.0]) {
    testWidgets('la carte se dessine à ${hour.toInt()} h, avec la récompense', (tester) async {
      debugSkyHour = hour;
      await tester.pumpWidget(map([StopState.done, StopState.current, StopState.locked]));
      await tester.pump(const Duration(seconds: 9)); // oiseaux, graines, étoile filante
      await tester.pumpWidget(map([StopState.done, StopState.done, StopState.current]));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 2)); // arc-en-ciel ou étoile filante
      await tester.pump(const Duration(seconds: 8));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 45));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('les nouvelles feuilles poussent, puis l\'arbre se repose', (tester) async {
    const stats = TreeStats(leaves: 4, flowers: 1, fruits: 0, byUniverse: {'sira': 3, 'coran': 1});
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: GrowingTree(stats: stats, animated: true, seenLeaves: 2)),
    ));
    await tester.pump(const Duration(milliseconds: 1200));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 35));
    await tester.pumpAndSettle();
  });

  testWidgets('bonne réponse : étoiles ; à revoir : balancement ; fin : la feuille', (tester) async {
    Widget choice(bool right, bool wrong) => MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(children: [
                Wiggle(active: wrong, child: StarBurst(active: right, child: const Text('Choix'))),
                TextButton(
                  onPressed: () => showLessonDone(context, color: Colors.teal, newLeaf: true),
                  child: const Text('Fin'),
                ),
              ]),
            ),
          ),
        );
    await tester.pumpWidget(choice(false, false));
    await tester.pumpWidget(choice(true, false));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpWidget(choice(false, true));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fin'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Une feuille pousse'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('Une feuille pousse'), findsNothing);
    expect(find.text('Fin'), findsOneWidget);
  });
}
