part of '../atelier.dart';

/// « Je dis » : l'enfant écoute le modèle, s'enregistre, puis compare sa voix au modèle
/// (lib/widgets/je_dis.dart). L'enregistrement reste sur le téléphone : rien n'est envoyé.
class DisExercice {
  const DisExercice({
    required this.texte,
    required this.dit,
    required this.voix,
    required this.cle,
    this.sens,
    this.lettre,
  });

  /// Ce qu'on dit (ب, بَ, بَاب, بِسْمِ اللَّهِ), comment ça se dit, et ce que ça veut dire.
  final String texte;
  final String dit;
  final String? sens;

  /// Le modèle à écouter, et la lettre dont la fiche avance.
  final String voix;
  final String? lettre;
  final String cle;
}

/// Ce qu'on dit, selon le niveau (champ « dire » de assets/arabe/ateliers.json) :
/// « lettre », « syllabe », « mot », « phrase » (les phrases utiles : Bismillah, choukran…).
extension DireAtelier on Exercices {
  DisExercice? dire(String quoi) {
    for (var essai = 0; essai < 10; essai++) {
      final d = switch (quoi) {
        'lettre' => _lettreADire(),
        'syllabe' => voyelles ? _syllabeADire() : _lettreADire(),
        'phrase' => _phraseADire(),
        _ => _motADire() ?? _phraseADire(),
      };
      if (d != null && (!vues.contains(d.cle) || essai >= 6)) return d;
    }
    return null;
  }

  DisExercice _lettreADire() {
    final c = _cible();
    return DisExercice(texte: c.lettre, dit: c.nom, voix: c.voixNom, lettre: c.id, cle: 'dire:${c.lettre}');
  }

  DisExercice _syllabeADire() {
    final c = _cible();
    final v = Exercices._v[r.nextInt(3)];
    return DisExercice(texte: c.syllabes[v]!, dit: c.dit[v]!, voix: c.son(v), lettre: c.id, cle: 'dire:${c.syllabes[v]}');
  }

  DisExercice? _motADire() {
    final mots = [for (final m in arabe.motsDebutConnu(connues)) if (m.theme != 'phrases') m];
    if (mots.isEmpty) return null;
    final focusLettres = {for (final f in focus) f.lettre};
    final avecFocus = [for (final m in mots) if (arabe.lettresDu(m.mot).any(focusLettres.contains)) m];
    final parmi = avecFocus.isNotEmpty && r.nextBool() ? avecFocus : mots;
    final m = parmi[r.nextInt(parmi.length)];
    return DisExercice(
      texte: m.mot,
      dit: m.dit,
      sens: m.sens,
      voix: m.voix,
      lettre: arabe.deCaractere(arabe.lettresDu(m.mot).first)?.id,
      cle: 'dire:${m.mot}',
    );
  }

  DisExercice? _phraseADire() {
    final phrases = [for (final m in arabe.mots) if (m.theme == 'phrases') m];
    if (phrases.isEmpty) return null;
    final m = phrases[r.nextInt(phrases.length)];
    return DisExercice(texte: m.mot, dit: m.dit, sens: m.sens, voix: m.voix, cle: 'dire:${m.mot}');
  }
}
