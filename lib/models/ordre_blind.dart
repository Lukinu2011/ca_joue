/// ============================================================================
/// ordre_blind.dart — Qui peut prendre la blind (Pomme).
///
/// Contenu principal :
///  - typeTourPomme : ligne d'historique qui termine un tour.
///  - joueurEnJeu() : prochain joueur qui n'a pas fini.
/// ============================================================================
library;

/// Valeur enregistrée dans l'historique d'une partie : ne pas renommer.
/// La ligne contient aussi `avant`, la clé du joueur désigné pendant ce tour.
const String typeTourPomme = 'tour';

/// Joueur encore en jeu le plus proche de [depart] dans le sens du jeu, ou
/// null. [cles] : joueurs dans l'ordre de la table ; [finis] : ceux qui ont
/// atteint l'objectif ; [inclus] : [depart] peut être retourné.
String? joueurEnJeu(
  List<String> cles,
  Iterable<String> finis,
  String? depart, {
  required bool antiHoraire,
  required bool inclus,
}) {
  final n = cles.length;
  final position = cles.indexWhere((c) => c == depart);
  if (position == -1) return null;
  for (var pas = inclus ? 0 : 1; pas <= n; pas++) {
    final cle = cles[(position + (antiHoraire ? -pas : pas)) % n];
    if (!finis.contains(cle)) return cle;
  }
  return null;
}
