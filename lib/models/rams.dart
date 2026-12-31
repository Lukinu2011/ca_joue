/// ============================================================================
/// rams.dart — Calcul des points du Ram's.
///
/// Contenu principal :
///  - TourRams : plis de chaque joueur (null : il a passé), et la blind.
///  - joueurSuivant() : tour de table.
///  - ScoresRams.score() / place() / resultat() : utilisés pendant la partie
///    et par les statistiques.
/// ============================================================================
library;

/// Les joueurs sont désignés par leur position dans la partie.
class TourRams {
  final List<int?> plis;
  final int? plot; // avait la carte du plot (le donneur)
  final int? premier; // peut prendre la blind en premier ; null : non suivi
  final int? blind; // celui qui l'a prise
  final int? heure; // secondes depuis le début de la partie

  const TourRams(this.plis, {this.plot, this.premier, this.blind, this.heure});

  /// Seulement les plis s'il n'y a rien d'autre (format des débuts).
  Object toJson() =>
      plot == null && premier == null && blind == null && heure == null
      ? plis
      : {
          'plis': plis,
          'plot': ?plot,
          'premier': ?premier,
          'blind': ?blind,
          'heure': ?heure,
        };

  factory TourRams.fromJson(dynamic brut) {
    final map = brut is Map ? brut : {'plis': brut};
    return TourRams(
      [for (final p in map['plis'] as List) (p as num?)?.toInt()],
      plot: (map['plot'] as num?)?.toInt(),
      premier: (map['premier'] as num?)?.toInt(),
      blind: (map['blind'] as num?)?.toInt(),
      heure: (map['heure'] as num?)?.toInt(),
    );
  }

  /// [ordre] : ancienne position de chaque joueur, dans le nouvel ordre.
  TourRams reordonner(List<int> ordre) => TourRams(
    [for (final ancien in ordre) plis[ancien]],
    plot: plot == null ? null : ordre.indexOf(plot!),
    premier: premier == null ? null : ordre.indexOf(premier!),
    blind: blind == null ? null : ordre.indexOf(blind!),
    heure: heure,
  );
}

/// Voisin de [joueur] dans le sens du jeu ; [pas] = -1 : celui d'avant.
int joueurSuivant(
  int joueur,
  int nbJoueurs, {
  required bool antiHoraire,
  int pas = 1,
}) => (joueur + (antiHoraire ? -pas : pas)) % nbJoueurs;

class ScoresRams {
  static const int plisParTour = 5;
  static const int objectifInitial = 21;
  static const int penaliteInitiale = 5;

  /// Affichage barres : pommes remplacées par une tarte.
  static const int pommesParTarte = 5;

  /// À partir de ce nombre de joueurs, il ne reste pas assez de cartes.
  static const int joueursSansBlind = 6;

  final List<TourRams> tours;
  final int nbJoueurs;
  final int penalite; // points perdus par pomme

  const ScoresRams({
    required this.tours,
    required this.nbJoueurs,
    required this.penalite,
  });

  int plis(int joueur) => tours.fold(0, (s, t) => s + (t.plis[joueur] ?? 0));

  /// Une pomme : un tour joué sans faire de pli.
  int pommes(int joueur) => tours.where((t) => t.plis[joueur] == 0).length;

  /// Un oiseau : tous les plis d'un tour.
  int oiseaux(int joueur) =>
      tours.where((t) => t.plis[joueur] == plisParTour).length;

  /// Plis faits avec la carte du plot.
  int plisPlot(int joueur) => tours
      .where((t) => t.plot == joueur)
      .fold(0, (s, t) => s + (t.plis[joueur] ?? 0));

  /// Plus longue série de tours passés.
  int passesDeSuite(int joueur) {
    var serie = 0, record = 0;
    for (final t in tours) {
      serie = t.plis[joueur] == null ? serie + 1 : 0;
      if (serie > record) record = serie;
    }
    return record;
  }

  int passes(int joueur) => tours.where((t) => t.plis[joueur] == null).length;
  int blinds(int joueur) => tours.where((t) => t.blind == joueur).length;

  /// Oiseaux faits en ayant pris la blind.
  int oiseauxAveugles(int joueur) => tours
      .where((t) => t.blind == joueur && t.plis[joueur] == plisParTour)
      .length;

  int score(int joueur) => plis(joueur) - pommes(joueur) * penalite;

  /// 1 = premier ; à points égaux, la même place.
  int place(int joueur) {
    final points = score(joueur);
    return 1 +
        [
          for (var j = 0; j < nbJoueurs; j++)
            if (score(j) > points) j,
        ].length;
  }

  List<int> get premiers => [
    for (var j = 0; j < nbJoueurs; j++)
      if (place(j) == 1) j,
  ];

  /// Joueurs, du premier au dernier.
  List<int> get classement =>
      [for (var j = 0; j < nbJoueurs; j++) j]..sort((a, b) {
        final parPlace = place(a).compareTo(place(b));
        return parPlace != 0 ? parPlace : a.compareTo(b);
      });

  bool atteint(int objectif) =>
      [for (var j = 0; j < nbJoueurs; j++) score(j)].any((s) => s >= objectif);

  /// 'victoire', 'nul' (premiers à égalité) ou 'defaite'.
  String resultat(int joueur) => place(joueur) > 1
      ? 'defaite'
      : (premiers.length > 1 ? 'nul' : 'victoire');

  static List<TourRams> lireTours(dynamic brut) => [
    for (final t in (brut as List?) ?? const []) TourRams.fromJson(t),
  ];
}
