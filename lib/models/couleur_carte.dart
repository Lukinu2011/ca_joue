/// ============================================================================
/// couleur_carte.dart — Les quatre couleurs des cartes.
///
/// Contenu principal :
///  - CouleurCarte : couleur d'atout, commune aux deux jeux de cartes.
///  - CouleurCarte.depuis() : lecture d'une valeur enregistrée.
///
/// Le jeu affiché (romand ou allemand) est un simple réglage : la même couleur
/// est enregistrée. Correspondance : cœur = roses, carreau = grelots,
/// pique = écussons, trèfle = glands.
/// ============================================================================
library;

/// Les noms sont enregistrés dans les parties : ne pas les renommer.
enum CouleurCarte {
  pique,
  coeur,
  trefle,
  carreau;

  static CouleurCarte? depuis(dynamic nom) =>
      values.where((c) => c.name == nom).firstOrNull;
}
