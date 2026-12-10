import 'dart:convert';

import '../content/contenu.dart';

/// Le contenu des ateliers d'arabe (docs/arabe/programme.md, agents/enseignant-arabe.md),
/// dans assets/arabe/ : lettres.json (les 28 lettres), mots.json (les mots voyellés),
/// questions.json (les questions écrites à la main) et ateliers.json (l'ordre du chemin).
///
/// Les sons sont dans medias/audio/arabe/ (servis par R2) : la voix française provisoire, à
/// remplacer par les enregistrements. Tant que [Arabe.voixArabe] est faux, deux lettres que la
/// voix française dit pareil (ح et ه, ق et ك…) ne sont jamais ensemble dans un exercice d'écoute.

class Lettre {
  const Lettre({
    required this.id,
    required this.lettre,
    required this.nom,
    required this.oreille,
    required this.famille,
    required this.lecon,
    required this.syllabes,
    required this.dit,
    required this.points,
    required this.ou,
    required this.forme,
    this.lie = true,
  });

  final String id;
  final String lettre;
  final String nom;
  final String oreille;
  final String famille;
  final String lecon;

  /// Voyelle (a, i, u) → la syllabe écrite (بَ) et ce qu'on entend (« ba »).
  final Map<String, String> syllabes;
  final Map<String, String> dit;

  /// Le nombre de points (0 à 3), et où ils sont (« dessus », « dessous », ou null).
  final int points;
  final String? ou;

  /// Une image pour les devinettes (« une barque »).
  final String forme;

  /// La lettre donne la main à la suivante (ب : بـ) ; ا د ذ ر ز و, jamais (champ « lie »).
  final bool lie;

  String son(String v) => 'arabe/syl-$id-$v.mp3';
  String get voixNom => 'arabe/lettre-$id.mp3';
  String get voixDevinette => 'arabe/devinette-$id.mp3';
}

class Mot {
  const Mot(this.mot, this.dit, this.sens, this.theme);

  final String mot;
  final String dit;
  final String sens;
  final String theme;

  String get cle => slug(dit);
  String get voix => 'arabe/mot-$cle.mp3';
  String get voixSens => 'arabe/sens-$cle.mp3';

  static String slug(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
}

/// Une question écrite à la main par l'Enseignant d'arabe, pour un atelier.
class QuestionEcrite {
  const QuestionEcrite(this.id, this.atelier, this.prompt, this.affiche, this.choix, this.bon, this.explication, this.lettre);

  final String id;
  final String atelier;
  final String prompt;
  final String? affiche;
  final List<String> choix;
  final int bon;
  final String explication;
  final String? lettre;

  String get voix => 'arabe/q/$id.mp3';
  String voixChoix(int i) => 'arabe/q/$id-c$i.mp3';
  String get voixBravo => 'arabe/q/$id-bon.mp3';
  String get voixRegarde => 'arabe/q/$id-faux.mp3';
}

class AtelierDef {
  const AtelierDef(this.id, this.titre, this.nouvelles, this.voyelles, this.types,
      [this.ecriture = const [], this.dire = const [], this.mots = const []]);

  final String id;
  final String titre;
  final List<String> nouvelles;
  final bool voyelles;
  final List<String> types;

  /// « J'écris » : ce qu'on écrit à la fin de l'atelier (« lettre:dessus », « mot:copie »…).
  final List<String> ecriture;

  /// « Je dis » : ce qu'on dit dans l'atelier (« lettre », « syllabe », « mot », « phrase »).
  final List<String> dire;

  /// Les thèmes de mots.json travaillés dans cet atelier (« al », « chams », « tanwin »), seuls ;
  /// vide : tous les mots déjà permis. Un thème nommé ici n'apparaît pas avant cet atelier.
  final List<String> mots;

  String get cle => 'atelier:$id';
}

class Arabe {
  Arabe(this.lettres, this.mots, this.questions, this.ateliers, this.voixArabe, this.reussi, this.exercices,
      {this.niveaux = const {}, this.sensRevises = const {}});

  final List<Lettre> lettres;
  final List<Mot> mots;
  final List<QuestionEcrite> questions;
  final List<AtelierDef> ateliers;
  final bool voixArabe;
  final int reussi;
  final int exercices;

  /// Le niveau du chemin (1, 2…) de chaque atelier, lu dans assets/path.json (la seule source).
  final Map<String, int> niveaux;

  /// Les mots dont la révision des leçons demande déjà le sens (champ « sens_revises ») :
  /// l'atelier ne les tire jamais en « sens ».
  final Set<String> sensRevises;

  static Future<Arabe>? _cache;
  static Future<Arabe> load() => _cache ??= Future.wait([
        Contenu.texte('assets/arabe/lettres.json'),
        Contenu.texte('assets/arabe/mots.json'),
        Contenu.texte('assets/arabe/questions.json'),
        Contenu.texte('assets/arabe/ateliers.json'),
        Contenu.texte('assets/path.json'),
      ]).then((t) => parse(t[0], t[1], t[2], t[3], t[4]));

  static Arabe parse(String lettresJson, String motsJson, String questionsJson, String ateliersJson,
      [String? pathJson]) {
    final l = jsonDecode(lettresJson) as Map<String, dynamic>;
    final a = jsonDecode(ateliersJson) as Map<String, dynamic>;
    Map<String, String> m(Object? x) => {for (final e in (x as Map).entries) e.key as String: e.value as String};
    List<String> liste(Object? x) => [for (final e in x as List) e as String];
    return Arabe(
      [
        for (final x in l['lettres'] as List)
          Lettre(
            id: x['id'],
            lettre: x['lettre'],
            nom: x['nom'],
            oreille: x['oreille'],
            famille: x['famille'],
            lecon: x['lecon'],
            syllabes: m(x['syllabes']),
            dit: m(x['dit']),
            points: x['points'] as int,
            ou: x['ou'] as String?,
            forme: x['forme'],
            lie: x['lie'] as bool? ?? true,
          ),
      ],
      [
        for (final x in (jsonDecode(motsJson) as Map)['mots'] as List)
          Mot(x['mot'], x['dit'], x['sens'], x['theme'] as String? ?? ''),
      ],
      [
        for (final x in (jsonDecode(questionsJson) as Map)['questions'] as List)
          QuestionEcrite(x['id'], x['atelier'], x['prompt'], x['affiche'] as String?, liste(x['choix']), x['bon'] as int,
              x['explication'], x['lettre'] as String?),
      ],
      [
        for (final x in a['ateliers'] as List)
          AtelierDef(x['id'], x['titre'], liste(x['nouvelles']), x['voyelles'] as bool, liste(x['types']),
              liste(x['ecriture'] ?? const []), liste(x['dire'] ?? const []), liste(x['mots'] ?? const [])),
      ],
      l['voix_arabe'] as bool? ?? false,
      a['reussi'] as int,
      a['exercices'] as int,
      niveaux: pathJson == null ? const {} : niveauxDuChemin(pathJson),
      sensRevises: {...liste(a['sens_revises'] ?? const [])},
    );
  }

  /// Le niveau (1, 2…) de chaque atelier du chemin (assets/path.json).
  static Map<String, int> niveauxDuChemin(String pathJson) {
    final levels = (jsonDecode(pathJson) as Map<String, dynamic>)['levels'] as List;
    return {
      for (final (i, l) in levels.indexed)
        for (final s in (l as Map)['steps'] as List)
          if ((s as Map)['atelier'] is String) s['atelier'] as String: i + 1,
    };
  }

  Lettre? lettre(String id) => lettres.where((x) => x.id == id).firstOrNull;
  Lettre? deCaractere(String c) => lettres.where((x) => x.lettre == c).firstOrNull;
  AtelierDef? atelier(String id) => ateliers.where((x) => x.id == id).firstOrNull;

  /// Les ateliers jusqu'à celui-ci (compris), dans l'ordre du chemin.
  List<AtelierDef> jusqua(AtelierDef def) => ateliers.sublist(0, ateliers.indexOf(def) + 1);

  /// Les lettres connues à cet atelier : les siennes et celles des ateliers d'avant.
  List<Lettre> connuesA(AtelierDef def) {
    final ids = {for (final a in jusqua(def)) ...a.nouvelles};
    return [for (final x in lettres) if (ids.contains(x.id)) x];
  }

  /// Les lettres dont la leçon est faite (pour « Je me souviens »).
  List<Lettre> connuesDe(Set<String> done) => [for (final x in lettres) if (done.contains(x.lecon)) x];

  static final _signes = RegExp('[ً-ْٰ]');

  /// Les lettres d'un mot, sans les voyelles ni les signes (أ إ آ comptent comme ا).
  List<String> lettresDu(String mot) => mot.replaceAll(_signes, '').replaceAll(RegExp('[أإآ]'), 'ا').split('');

  /// Les mots que l'enfant peut lire : toutes leurs lettres sont connues.
  List<Mot> motsLisibles(List<Lettre> connues) {
    final ok = {for (final x in connues) x.lettre};
    return [for (final m in mots) if (lettresDu(m.mot).every(ok.contains)) m];
  }

  /// Les mots qui commencent par une lettre connue (pour écouter, pas encore pour lire).
  List<Mot> motsDebutConnu(List<Lettre> connues) {
    final ok = {for (final x in connues) x.lettre};
    return [for (final m in mots) if (ok.contains(lettresDu(m.mot).first) && audible(m)) m];
  }

  /// Les thèmes que la voix française provisoire ne sait pas dire (ال solaire : « ach-chams » ;
  /// le tanwin) : ni écoute, ni dictée, ni « Je dis » avec eux tant que [voixArabe] est faux.
  static const themesVoixArabe = {'chams', 'tanwin'};

  /// Un mot qu'on peut faire entendre (écouter, écrire sous la dictée, répéter).
  bool audible(Mot m) => voixArabe || !themesVoixArabe.contains(m.theme);

  /// Les mots d'un atelier (ou de « Je me souviens », sans atelier). Un thème de mots arrive
  /// avec le premier atelier qui le nomme (champ « mots » : « al » avec a16-qamar, « chams » avec
  /// a17-chams, « tanwin » avec a18-tanwin) : avant lui, ses mots ne sont jamais montrés ; dans
  /// un atelier qui nomme des thèmes, on ne travaille qu'eux ; ensuite, ils rejoignent les autres.
  Arabe motsPour(AtelierDef? def) {
    final arrive = <String, int>{};
    for (var i = 0; i < ateliers.length; i++) {
      for (final t in ateliers[i].mots) {
        arrive.putIfAbsent(t, () => i);
      }
    }
    final ici = def == null ? -1 : ateliers.indexWhere((a) => a.id == def.id);
    final seuls = ici < 0 ? const <String>[] : ateliers[ici].mots;
    final garde = seuls.isNotEmpty
        ? [for (final m in mots) if (seuls.contains(m.theme)) m]
        : [for (final m in mots) if ((arrive[m.theme] ?? -1) <= ici) m];
    if (garde.length == mots.length) return this;
    return Arabe(lettres, garde, questions, ateliers, voixArabe, reussi, exercices,
        niveaux: niveaux, sensRevises: sensRevises);
  }

  /// Deux lettres qu'on peut mettre ensemble dans un exercice d'écoute.
  bool distinctesAlOreille(Lettre a, Lettre b) => voixArabe ? a.id != b.id : a.oreille != b.oreille;
}
