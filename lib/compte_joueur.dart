/// ============================================================================
/// compte_joueur.dart — Compte d'un joueur et statistiques cumulées.
///
/// Contenu principal :
///  - CompteJoueur.nbParties* / nbVictoires* / nbDefaites* / nbNuls* : compteurs par mode.
///  - CompteJoueur.total* / ratio* / moyenne* : totaux et pourcentages.
///  - CompteJoueur.pinsChoisis : pins affichés en premier.
///  - toMap() / fromMap() : enregistrement Hive.
/// ============================================================================
library;

import 'partie_stat.dart';

class CompteJoueur {
  String id;
  String nom;
  String prenom;
  final bool estInvite; // joueur sans compte (vu seulement dans les statistiques)

  // Listes complètes des parties par mode de jeu
  List<PartieStat> partiesJass;
  List<PartieStat> partiesMise;
  List<PartieStat> partiesPomme;

  /// Ids des pins à montrer en premier à côté du nom (models/pins.dart).
  List<String> pinsChoisis;

  /// Toujours calculées à la lecture : absentes de toMap().
  final List<PartieStat> partiesRams = [];

  CompteJoueur({
    required this.id,
    required this.prenom,
    required this.nom,
    this.estInvite = false,
    List<PartieStat>? partiesJass,
    List<PartieStat>? partiesMise,
    List<PartieStat>? partiesPomme,
    List<String>? pinsChoisis,
  }) : partiesJass = partiesJass ?? [],
       partiesMise = partiesMise ?? [],
       partiesPomme = partiesPomme ?? [],
       pinsChoisis = pinsChoisis ?? [];

  // ================= JASS =================
  int get nbPartiesJass => partiesJass.length;
  int get nbVictoiresJass =>
      partiesJass.where((p) => p.resultat == 'victoire').length;
  int get nbDefaitesJass =>
      partiesJass.where((p) => p.resultat == 'defaite').length;
  int get nbNulsJass => partiesJass.where((p) => p.resultat == 'nul').length;
  int get totalPointplieJass =>
      partiesJass.fold(0, (sum, p) => sum + p.pointsPlies);
  int get totalPointAnnonceJass =>
      partiesJass.fold(0, (sum, p) => sum + p.pointsAnnonces);
  int get totalPointsJass => totalPointplieJass + totalPointAnnonceJass;

  double get ratioVictoiresJass =>
      nbPartiesJass > 0 ? (nbVictoiresJass / nbPartiesJass) * 100 : 0.0;
  double get ratioplieJass =>
      totalPointsJass > 0 ? (totalPointplieJass / totalPointsJass) * 100 : 0.0;
  double get ratioAnnonceJass => totalPointsJass > 0
      ? (totalPointAnnonceJass / totalPointsJass) * 100
      : 0.0;

  // ================= MISE =================
  int get nbPartiesMise => partiesMise.length;
  int get nbVictoiresMise =>
      partiesMise.where((p) => p.resultat == 'victoire').length;
  int get nbDefaitesMise =>
      partiesMise.where((p) => p.resultat == 'defaite').length;
  int get nbNulsMise => partiesMise.where((p) => p.resultat == 'nul').length;
  int get totalPointplieMise =>
      partiesMise.fold(0, (sum, p) => sum + p.pointsPlies);
  int get totalPointAnnonceMise =>
      partiesMise.fold(0, (sum, p) => sum + p.pointsAnnonces);
  int get totalPointsMise => totalPointplieMise + totalPointAnnonceMise;
  double get ratioVictoiresMise =>
      nbPartiesMise > 0 ? (nbVictoiresMise / nbPartiesMise) * 100 : 0.0;
  double get ratioplieMise =>
      totalPointsMise > 0 ? (totalPointplieMise / totalPointsMise) * 100 : 0.0;
  double get ratioAnnonceMise => totalPointsMise > 0
      ? (totalPointAnnonceMise / totalPointsMise) * 100
      : 0.0;

  // ================= POMME =================
  int get nbPartiesPomme => partiesPomme.length;
  int get nbVictoiresPomme =>
      partiesPomme.where((p) => p.resultat == 'victoire').length;
  int get nbDefaitesPomme =>
      partiesPomme.where((p) => p.resultat == 'defaite').length;
  int get totalPointsPomme =>
      partiesPomme.fold(0, (sum, p) => sum + p.pointsPlies);
  int get totalPommesPomme => partiesPomme.fold(0, (sum, p) => sum + p.pommes);
  int get totalPointnetPomme => totalPointsPomme - totalPommesPomme;

  double get ratioVictoiresPomme =>
      nbPartiesPomme > 0 ? (nbVictoiresPomme / nbPartiesPomme) * 100 : 0.0;
  double get ratioPommesPomme =>
      totalPointsPomme > 0 ? (totalPommesPomme / totalPointsPomme) * 100 : 0.0;

  // ================= RAM'S =================
  int get nbPartiesRams => partiesRams.length;
  int _resultatsRams(String r) =>
      partiesRams.where((p) => p.resultat == r).length;
  int get nbVictoiresRams => _resultatsRams('victoire');
  int get nbDefaitesRams => _resultatsRams('defaite');
  int get nbNulsRams => _resultatsRams('nul');
  int get totalPointsRams => partiesRams.fold(0, (s, p) => s + p.pointsPlies);
  int get totalPommesRams => partiesRams.fold(0, (s, p) => s + p.pommes);
  double get ratioVictoiresRams =>
      nbPartiesRams > 0 ? (nbVictoiresRams / nbPartiesRams) * 100 : 0.0;

  // ================= MAPPAGE =================
  Map<String, dynamic> toMap() => {
    'id': id,
    'prenom': prenom,
    'nom': nom,
    'partiesJass': partiesJass.map((p) => p.toMap()).toList(),
    'partiesMise': partiesMise.map((p) => p.toMap()).toList(),
    'partiesPomme': partiesPomme.map((p) => p.toMap()).toList(),
    if (pinsChoisis.isNotEmpty) 'pinsChoisis': pinsChoisis,
  };

  factory CompteJoueur.fromMap(Map<dynamic, dynamic> map) {
    return CompteJoueur(
      id: map['id'] ?? '',
      prenom: map['prenom'] ?? '',
      nom: map['nom'] ?? '',
      pinsChoisis: List<String>.from(map['pinsChoisis'] ?? const []),
      partiesJass:
          (map['partiesJass'] as List?)
              ?.map((e) => PartieStat.fromMap(Map<dynamic, dynamic>.from(e)))
              .toList() ??
          [],
      partiesMise:
          (map['partiesMise'] as List?)
              ?.map((e) => PartieStat.fromMap(Map<dynamic, dynamic>.from(e)))
              .toList() ??
          [],
      partiesPomme:
          (map['partiesPomme'] as List?)
              ?.map((e) => PartieStat.fromMap(Map<dynamic, dynamic>.from(e)))
              .toList() ??
          [],
    );
  }
}