/// ============================================================================
/// annonces.dart — Annonces du Jass et de la Mise.
///
/// Contenu principal :
///  - Annonces.valeurs : points de chaque annonce (hors Stöck).
///  - libelleAnnonce() : texte traduit d'une clé enregistrée.
///  - estMatchARebours() : match contre l'équipe qui a fait atout.
///
/// ⚠️ Les clés (en français) sont ENREGISTRÉES dans les sauvegardes et servent
/// aux statistiques : ne jamais les traduire ni les renommer.
/// ============================================================================
library;

import '../l10n/l10n_ext.dart';

abstract final class Annonces {
  static const String troisCartes = 'Trois cartes';
  static const String cinquante = 'Cinquante';
  static const String cent = 'Cent';
  static const String centAs = 'Cent les AS';
  static const String centRois = 'Cent les Rois';
  static const String centDames = 'Cent les Dames';
  static const String deuxCentsBuurs = 'Deux cents les Buurs';
  static const String centDix = 'Cent les dix';
  static const String centCinquanteNells = 'Cent cinquante les Nells';
  static const String stock = 'Stöck';
  static const String match = 'Match';
  static const String special = 'Special';

  /// Points ajoutés quand la couleur d'atout compte double (variante).
  static const String atoutDouble = 'Atout double';

  static const double pointsStock = 20;

  static const List<String> suites = [troisCartes, cinquante, cent];
  static const List<String> carres = [
    centAs,
    centRois,
    centDames,
    deuxCentsBuurs,
    centDix,
    centCinquanteNells,
  ];

  static const Map<String, double> valeurs = {
    troisCartes: 20,
    cinquante: 50,
    cent: 100,
    centAs: 100,
    centRois: 100,
    centDames: 100,
    deuxCentsBuurs: 200,
    centDix: 100,
    centCinquanteNells: 150,
  };
}

/// Match réussi par l'équipe qui n'a pas fait atout. Déduit à la lecture :
/// c'est toujours [Annonces.match] qui est enregistré.
bool estMatchARebours({
  required String? description,
  required int? atoutEquipe,
  required double ptsEquipe1,
  required double ptsEquipe2,
}) =>
    description == Annonces.match &&
    atoutEquipe != null &&
    atoutEquipe != (ptsEquipe1 > ptsEquipe2 ? 1 : 2);

String libelleAnnonce(AppLocalizations l, String cle) => switch (cle) {
  Annonces.troisCartes => l.annoncetroiscartes,
  Annonces.cinquante => l.annoncecinquante,
  Annonces.cent => l.annoncecent,
  Annonces.centAs => l.annoncecentas,
  Annonces.centRois => l.annoncecentrois,
  Annonces.centDames => l.annoncecentdames,
  Annonces.deuxCentsBuurs => l.annoncedeuxcentsbuurs,
  Annonces.centDix => l.annoncecentdix,
  Annonces.centCinquanteNells => l.annoncecentcinquantenells,
  Annonces.stock => l.annoncestock,
  Annonces.match => l.annoncematch,
  Annonces.special => l.pointsspecial,
  Annonces.atoutDouble => l.bonusatoutdouble,
  _ => cle,
};
