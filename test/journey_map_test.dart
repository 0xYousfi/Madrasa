import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/models/curriculum.dart';
import 'package:explorateurs/widgets/avatar.dart';
import 'package:explorateurs/widgets/journey_map.dart';

/// La carte animée : l'avatar marche après une leçon, les feuilles tombent
/// quand un univers est fini, et le décor s'arrête quand l'enfant ne touche plus.
void main() {
  const steps = [
    PathStep(title: 'Un', universe: 'sira', lessonId: 'a'),
    PathStep(title: 'Deux', universe: 'sira', lessonId: 'b'),
    PathStep(title: 'Trois', universe: 'coran', lessonId: 'c'),
  ];

  Widget map(List<StopState> states, {bool reduced = false}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(390, 800), disableAnimations: reduced),
          child: Scaffold(
            body: JourneyMap(
              walkedColor: Colors.green,
              avatarId: 'chouette',
              sections: [
                MapSection(stops: [
                  for (var i = 0; i < steps.length; i++)
                    MapStop(step: steps[i], state: states[i], color: Colors.teal, onTap: () {}),
                ]),
              ],
            ),
          ),
        ),
      );

  testWidgets('après une leçon, l\'avatar marche puis les feuilles tombent', (tester) async {
    await tester.pumpWidget(map([StopState.done, StopState.current, StopState.locked]));
    expect(find.byType(Avatar), findsOneWidget);
    final before = tester.getCenter(find.byType(Avatar));

    // La leçon « Deux » est finie : l'univers Sira est terminé.
    await tester.pumpWidget(map([StopState.done, StopState.done, StopState.current]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // attente avant la marche
    await tester.pump(const Duration(milliseconds: 800)); // en chemin
    final during = tester.getCenter(find.byType(Avatar));
    expect(during.dy, lessThan(before.dy));
    await tester.pump(const Duration(milliseconds: 1500)); // marche finie, la fête commence
    expect(find.textContaining('Bravo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3)); // fête finie
    await tester.pump();
    expect(find.textContaining('Bravo'), findsNothing);
    expect(tester.takeException(), isNull);

    // Sans toucher l'écran, le décor finit par s'arrêter.
    await tester.pump(const Duration(seconds: 45));
    await tester.pumpAndSettle();
  });

  testWidgets('« réduire les animations » : rien ne bouge', (tester) async {
    await tester.pumpWidget(map([StopState.done, StopState.current, StopState.locked], reduced: true));
    await tester.pumpWidget(map([StopState.done, StopState.done, StopState.current], reduced: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bravo'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('après une étape, retour à « Mon chemin » en refermant les écrans', (tester) async {
    await tester.pumpWidget(MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (_) => const Text('Qui joue'),
        '/carte': (_) => const Text('Mon chemin'),
        '/univers': (_) => const Text('Univers'),
        '/lecon': (context) => TextButton(onPressed: () => backToPath(context), child: const Text('Fini')),
      },
    ));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/carte');
    nav.pushNamed('/univers');
    nav.pushNamed('/lecon');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fini'));
    await tester.pumpAndSettle();
    expect(find.text('Mon chemin'), findsOneWidget);
    expect(find.text('Univers'), findsNothing);
    expect(nav.canPop(), isTrue); // « Qui joue ? » reste dessous

    // Sans « Mon chemin » dans la pile, on l'ouvre.
    nav.popUntil((r) => r.isFirst);
    nav.pushNamed('/lecon');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fini'));
    await tester.pumpAndSettle();
    expect(find.text('Mon chemin'), findsOneWidget);
  });
}
