import 'package:explorateurs/models/sauvegarde.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La sauvegarde par code (models/sauvegarde.dart) : tout revient à l'identique.
void main() {
  test('un code restaure tout sur un appareil vide, et remplace ce qui y était', () async {
    SharedPreferences.setMockInitialValues({
      'profils.liste': '[{"id":"a1","name":"Amine","age":"moyens","avatar":"poisson"}]',
      'profils.actif': 'a1',
      'parent.code': '1234',
      'p.a1.progress.done': <String>['croire-allah-createur', 'pause:graine-1'],
      'p.a1.progress.unlockAll': false,
      'p.a1.ecran.limite': 30,
    });
    final prefs = await SharedPreferences.getInstance();
    final code = Sauvegarde.exporter(prefs, now: DateTime(2026, 12, 8));
    expect(code, startsWith(Sauvegarde.prefixe));
    final lu = Sauvegarde.lire('  ${code.substring(0, 20)}\n${code.substring(20)}  ');
    expect(lu, isNotNull);
    expect(lu!.date, '2026-12-08');
    expect(lu.profils, 1);

    // Un autre appareil, avec autre chose dedans.
    SharedPreferences.setMockInitialValues({'p.zz.progress.done': <String>['x']});
    final autre = await SharedPreferences.getInstance();
    expect(await Sauvegarde.restaurer(autre, code), isTrue);
    expect(autre.getString('profils.actif'), 'a1');
    expect(autre.getString('parent.code'), '1234');
    expect(autre.getStringList('p.a1.progress.done'), ['croire-allah-createur', 'pause:graine-1']);
    expect(autre.getBool('p.a1.progress.unlockAll'), isFalse);
    expect(autre.getInt('p.a1.ecran.limite'), 30);
    expect(autre.containsKey('p.zz.progress.done'), isFalse);
    expect(Sauvegarde.derniere(autre), '2026-12-08');
  });

  test('un code abîmé est refusé et ne change rien', () async {
    SharedPreferences.setMockInitialValues({'profils.actif': 'b2'});
    final prefs = await SharedPreferences.getInstance();
    expect(Sauvegarde.lire('bonjour'), isNull);
    expect(Sauvegarde.lire('${Sauvegarde.prefixe}pas-du-base64!'), isNull);
    expect(await Sauvegarde.restaurer(prefs, 'EXPLO1:abc'), isFalse);
    expect(prefs.getString('profils.actif'), 'b2');
  });
}
