/// ============================================================================
/// partie_stat.dart — Statistique d'une partie pour un joueur.
///
/// Contenu principal :
///  - ModeJeu : modes de jeu.
///  - PartieStat.pointsDe() : points d'un type d'annonce, ou des matchs.
///  - PartieStat.toMap() / fromMap().
/// ============================================================================
library;

enum ModeJeu { jass, mise, pomme, rams }

class PartieStat {
  final int dateInt;
  final String resultat; // 'victoire', 'defaite', 'nul'
  final int pointsPlies;
  final int pointsAnnonces;
  final int pointsSpeciaux; // points ajoutés à la main (type Special)
  final int objectif;
  final String equipe; // '1' ou '2'
  final int nbTours;

  // Statistiques Pomme et Ram's
  final int pommes;

  // Ram's (pointsPlies : score final). Toujours calculés, jamais enregistrés
  final int nbPlis;
  final int passes;
  final int blinds; // blinds prises
  final int oiseaux; // tours avec tous les plis

  // Détail de toutes les annonces
  final int troisCartes;
  final int cinquante;
  final int cent;
  final int centLesAs;
  final int centLesRois;
  final int centLesDames;
  final int deuxCentsLesBuugs;
  final int centLesDix;
  final int centCinquanteLesNells;
  final int stock;
  final int match;

  /// Parmi eux, ceux comptés double (variante) : description → nombre.
  final Map<String, int> doubles;

  PartieStat({
    required this.dateInt,
    required this.resultat,
    this.pointsPlies = 0,
    this.pointsAnnonces = 0,
    this.pointsSpeciaux = 0,
    this.objectif = 0,
    this.equipe = '1',
    this.pommes = 0,
    this.nbPlis = 0,
    this.passes = 0,
    this.blinds = 0,
    this.oiseaux = 0,
    this.nbTours = 0,
    this.troisCartes = 0,
    this.cinquante = 0,
    this.cent = 0,
    this.centLesAs = 0,
    this.centLesRois = 0,
    this.centLesDames = 0,
    this.deuxCentsLesBuugs = 0,
    this.centLesDix = 0,
    this.centCinquanteLesNells = 0,
    this.stock = 0,
    this.match = 0,
    this.doubles = const {},
  });

  /// Points de [nombre] annonces (ou matchs), doublement compris.
  int pointsDe(String description, int nombre, int valeur) =>
      (nombre + (doubles[description] ?? 0)) * valeur;

  Map<String, dynamic> toMap() => {
    'dateInt': dateInt,
    'resultat': resultat,
    'pointsPlies': pointsPlies,
    'pointsAnnonces': pointsAnnonces,
    'pointsSpeciaux': pointsSpeciaux,
    'objectif': objectif,
    'equipe': equipe,
    'pommes': pommes,
    'nbTours': nbTours,
    'troisCartes': troisCartes,
    'cinquante': cinquante,
    'cent': cent,
    'centLesAs': centLesAs,
    'centLesRois': centLesRois,
    'centLesDames': centLesDames,
    'deuxCentsLesBuugs': deuxCentsLesBuugs,
    'centLesDix': centLesDix,
    'centCinquanteLesNells': centCinquanteLesNells,
    'stock': stock,
    'match': match,
    if (doubles.isNotEmpty) 'doubles': doubles,
  };

  factory PartieStat.fromMap(Map<dynamic, dynamic> map) {
    return PartieStat(
      dateInt: map['dateInt'] ?? 0,
      resultat: map['resultat'] ?? '',
      pointsPlies: map['pointsPlies'] ?? 0,
      pointsAnnonces: map['pointsAnnonces'] ?? 0,
      pointsSpeciaux: map['pointsSpeciaux'] ?? 0,
      objectif: map['objectif'] ?? 0,
      equipe: map['equipe'] ?? '1',
      pommes: map['pommes'] ?? 0,
      nbTours: map['nbTours'] ?? 0,
      troisCartes: map['troisCartes'] ?? 0,
      cinquante: map['cinquante'] ?? 0,
      cent: map['cent'] ?? 0,
      centLesAs: map['centLesAs'] ?? 0,
      centLesRois: map['centLesRois'] ?? 0,
      centLesDames: map['centLesDames'] ?? 0,
      deuxCentsLesBuugs: map['deuxCentsLesBuugs'] ?? 0,
      centLesDix: map['centLesDix'] ?? 0,
      centCinquanteLesNells: map['centCinquanteLesNells'] ?? 0,
      stock: map['stock'] ?? 0,
      match: map['match'] ?? 0,
      doubles: Map<String, int>.from(map['doubles'] ?? const {}),
    );
  }
}