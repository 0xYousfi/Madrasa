part of '../atelier.dart';

/// « J'écris » : une lettre, une syllabe ou un mot à écrire au doigt (lib/widgets/tracage.dart).
class TraceExercice {
  const TraceExercice({
    required this.texte,
    required this.mode,
    required this.consigne,
    required this.voixConsigne,
    required this.cle,
    this.voix,
    this.lettre,
  });

  /// Ce qu'on écrit (ب, بَ, بَاب), et comment : « dessus », « copie » ou « dictee ».
  final String texte;
  final String mode;
  final String consigne;
  final String voixConsigne;
  final String cle;

  /// Le son de ce qu'on écrit, et la lettre dont la fiche avance (ou recule).
  final String? voix;
  final String? lettre;
}

/// Ce qu'on écrit, selon le niveau (champ « ecriture » de assets/arabe/ateliers.json) :
/// « lettre:dessus », « syllabe:dessus », « mot:dessus », « syllabe:copie », « mot:copie », « mot:dictee ».
extension EcritureAtelier on Exercices {
  /// Les lettres que la voix française provisoire ne fait pas entendre (ح ع ه dites « a »,
  /// خ ق « ka », ص « sa », ط ث « ta », ض ذ ظ « da » ; mesuré à la recette du 10 décembre 2026) :
  /// tant que voix_arabe est false, jamais de dictée d'un mot qui en contient une.
  static const malEntendues = {'ح', 'خ', 'ع', 'ه', 'ق', 'ص', 'ط', 'ض', 'ث', 'ذ', 'ظ'};

  /// Un mot qu'on peut écrire sous la dictée : on l'entend, et chacune de ses lettres aussi.
  bool _dictable(Mot m) =>
      arabe.audible(m) && (arabe.voixArabe || !arabe.lettresDu(m.mot).any(malEntendues.contains));

  TraceExercice? ecrire(String spec) {
    final [quoi, mode] = spec.split(':');
    for (var essai = 0; essai < 12; essai++) {
      final t = switch (quoi) {
        'lettre' => _lettreAEcrire(mode),
        'syllabe' => voyelles ? _syllabeAEcrire(mode) : _lettreAEcrire(mode),
        _ => _motAEcrire(mode) ?? (voyelles ? _syllabeAEcrire(mode) : _lettreAEcrire(mode)),
      };
      if (!vues.contains(t.cle) || essai >= 8) return t;
    }
    return null;
  }

  TraceExercice _lettreAEcrire(String mode) {
    final c = _cible();
    return TraceExercice(
      texte: c.lettre,
      mode: mode,
      consigne: mode == 'dessus'
          ? 'Écris la lettre « ${c.nom} » avec ton doigt. Commence à droite !'
          : 'Recopie la lettre « ${c.nom} » dans le cadre.',
      voixConsigne: mode == 'dessus' ? 'questions/atelier-trace.mp3' : 'questions/atelier-copie-lettre.mp3',
      voix: c.voixNom,
      lettre: c.id,
      cle: 'ecrire:${c.lettre}',
    );
  }

  TraceExercice _syllabeAEcrire(String mode) {
    final c = _cible();
    final v = Exercices._v[r.nextInt(3)];
    return TraceExercice(
      texte: c.syllabes[v]!,
      mode: mode,
      consigne: mode == 'dessus'
          ? 'Écris la syllabe « ${c.dit[v]} », avec son petit signe.'
          : 'Recopie la syllabe « ${c.dit[v]} » dans le cadre, avec son petit signe.',
      voixConsigne: mode == 'dessus' ? 'questions/atelier-trace-syllabe.mp3' : 'questions/atelier-copie-syllabe.mp3',
      voix: c.son(v),
      lettre: c.id,
      cle: 'ecrire:${c.syllabes[v]}',
    );
  }

  TraceExercice? _motAEcrire(String mode) {
    final max = mode == 'dessus' ? 4 : 5;
    final lisibles = [
      for (final m in arabe.motsLisibles(connues))
        if (arabe.lettresDu(m.mot).length <= max && (mode != 'dictee' || _dictable(m))) m,
    ];
    if (lisibles.isEmpty) return null;
    final focusLettres = {for (final f in focus) f.lettre};
    final avecFocus = [for (final m in lisibles) if (arabe.lettresDu(m.mot).any(focusLettres.contains)) m];
    final parmi = avecFocus.isNotEmpty && r.nextInt(3) > 0 ? avecFocus : lisibles;
    final m = parmi[r.nextInt(parmi.length)];
    final premiere = arabe.deCaractere(arabe.lettresDu(m.mot).first);
    return TraceExercice(
      texte: m.mot,
      mode: mode,
      consigne: switch (mode) {
        'dessus' => 'Écris le mot « ${m.dit} », ${m.sens}. Commence à droite !',
        'dictee' => 'Écoute bien, puis écris le mot dans le cadre.',
        _ => 'Recopie le mot « ${m.dit} », ${m.sens}, dans le cadre.',
      },
      voixConsigne: switch (mode) {
        'dessus' => 'questions/atelier-trace-mot.mp3',
        'dictee' => 'questions/atelier-dictee.mp3',
        _ => 'questions/atelier-copie.mp3',
      },
      voix: m.voix,
      lettre: premiere?.id,
      cle: 'ecrire:${m.mot}',
    );
  }
}
