/// ============================================================================
/// rams.dart — Calcul des points du Ram's.
///
/// Contenu principal :
///  - TourRams : plis de chaque joueur (null : il a passé).
///  - ScoresRams.score() / place() / resultat() : utilisés pendant la partie
///    et par les statistiques.
/// ============================================================================
library;

/// Dans l'ordre des joueurs de la partie.
typedef TourRams = List<int?>;

class ScoresRams {
  static const int plisParTour = 5;
  static const int objectifInitial = 21;
  static const int penaliteInitiale = 5;

  final List<TourRams> tours;
  final int nbJoueurs;
  final int penalite; // points perdus quand on joue sans faire de pli

  const ScoresRams({
    required this.tours,
    required this.nbJoueurs,
    required this.penalite,
  });

  int plis(int joueur) => tours.fold(0, (s, t) => s + (t[joueur] ?? 0));

  /// Tours joués sans faire de pli.
  int rams(int joueur) => tours.where((t) => t[joueur] == 0).length;
  int passes(int joueur) => tours.where((t) => t[joueur] == null).length;

  int score(int joueur) => plis(joueur) - rams(joueur) * penalite;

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
    for (final t in (brut as List?) ?? const [])
      [for (final p in t as List) (p as num?)?.toInt()],
  ];
}
