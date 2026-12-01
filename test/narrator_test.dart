import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/widgets/narrator.dart';

void main() {
  test('Le texte lu à voix haute retire le gras et les mots arabes', () {
    expect(
      speakableText('On la trouve dans **بَاب** (bab), la porte.'),
      'On la trouve dans (bab), la porte.',
    );
    expect(
      speakableText('Le Prophète ﷺ est né à La Mecque.'),
      'Le Prophète, paix et bénédiction sur lui, est né à La Mecque.',
    );
    expect(
      speakableText('Le nom **Allah** (الله).'),
      'Le nom Allah.',
    );
  });
}
