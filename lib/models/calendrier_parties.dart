/// ============================================================================
/// calendrier_parties.dart — Nombre de parties jouées chaque jour.
///
/// Contenu principal :
///  - CalendrierParties() : compte les parties par jour, une seule fois chacune.
///  - CalendrierParties.charger() : parties enregistrées et anciennes
///    statistiques des comptes.
///  - annees, duJour(), duMois(), deLAnnee().
/// ============================================================================
library;

import '../gestionnaire_comptes.dart';
import '../partie_stat.dart';

/// Une partie : son jeu et sa date.
typedef PartieDatee = ({ModeJeu mode, int dateInt});

class CalendrierParties {
  final Map<DateTime, int> _parJour = {};
  final Map<DateTime, int> _parMois = {};
  final Map<int, int> _parAnnee = {};

  CalendrierParties(Iterable<PartieDatee> parties) {
    // Les anciennes statistiques répètent la partie pour chaque joueur
    for (final p in parties.toSet()) {
      if (p.dateInt <= 0) continue; // date inconnue
      final d = DateTime.fromMillisecondsSinceEpoch(p.dateInt);
      void compter<K>(Map<K, int> total, K cle) =>
          total[cle] = (total[cle] ?? 0) + 1;
      compter(_parJour, DateTime(d.year, d.month, d.day));
      compter(_parMois, DateTime(d.year, d.month));
      compter(_parAnnee, d.year);
    }
  }

  /// [mode] null : tous les jeux.
  factory CalendrierParties.charger(ModeJeu? mode) => CalendrierParties(
    [
      for (final p in GestionComptes.recupererToutesLesParties())
        (
          mode: ModeJeu.values.asNameMap()[p.mode] ?? ModeJeu.jass,
          dateInt: p.dateInt,
        ),
      for (final c in GestionComptes.recupererTousLesComptes())
        for (final (m, stats) in [
          (ModeJeu.jass, c.partiesJass),
          (ModeJeu.mise, c.partiesMise),
          (ModeJeu.pomme, c.partiesPomme),
        ])
          for (final s in stats) (mode: m, dateInt: s.dateInt),
    ].where((p) => mode == null || p.mode == mode),
  );

  /// Années avec au moins une partie, la plus récente d'abord.
  List<int> get annees => _parAnnee.keys.toList()..sort((a, b) => b - a);

  int duJour(DateTime jour) =>
      _parJour[DateTime(jour.year, jour.month, jour.day)] ?? 0;
  int duMois(int annee, int mois) => _parMois[DateTime(annee, mois)] ?? 0;
  int deLAnnee(int annee) => _parAnnee[annee] ?? 0;
}
