/// ============================================================================
/// comptage_cartes.dart — Points des 36 cartes, répartis entre participants.
///
/// Contenu principal :
///  - ValeurCarte.points() : valeur d'une carte, atout ou non.
///  - imageCarte() / lettreCarte() : ce qui est dessiné sur une carte.
///  - Comptage.basculer() / donnerReste() : distribue les cartes.
///  - Comptage.points() : total d'un participant (dernier pli, match).
///  - Comptage.complet : tout est distribué ; validable : assez pour valider.
///  - Comptage.plisEntiers() : cartes d'un participant = plis complets.
///  - Comptage.resteA() / pointsEquipe() : cartes non distribuées.
///  - Comptage.meilleurs() / aPomme() : résultat d'un tour de Pomme.
/// ============================================================================
library;

import 'couleur_carte.dart';

enum ValeurCarte {
  six,
  sept,
  huit,
  neuf,
  dix,
  valet,
  dame,
  roi,
  as_;

  /// Atout : le valet (buur) vaut 20 et le neuf (nell) 14.
  int points({required bool atout}) => switch (this) {
    six || sept || huit => 0,
    neuf => atout ? 14 : 0,
    dix => 10,
    valet => atout ? 20 : 2,
    dame => 3,
    roi => 4,
    as_ => 11,
  };
}

typedef Carte = ({CouleurCarte couleur, ValeurCarte valeur});

/// Image d'une figure (et de la bannière alémanique, qui vaut dix) ; null pour
/// les autres cartes.
String? imageCarte(Carte carte, {required bool allemandes}) {
  final avecImage = switch (carte.valeur) {
    ValeurCarte.valet || ValeurCarte.dame || ValeurCarte.roi => true,
    ValeurCarte.dix => allemandes,
    _ => false,
  };
  if (!avecImage) return null;
  final dossier = allemandes ? 'alemaniques' : 'romandes';
  return 'assets/cartes/$dossier/${carte.couleur.name}_${carte.valeur.name}.webp';
}

/// Lettres des cartes alémaniques : Under, Ober, König, Ass.
const String lettresAlemaniques = 'UOKA';

/// [lettres] : valet, dame, roi, as.
String lettreCarte(ValeurCarte valeur, String lettres) =>
    valeur.index <= ValeurCarte.dix.index
    ? '${valeur.index + 6}'
    : lettres[valeur.index - ValeurCarte.valet.index];

/// Équipe ou joueur qui reçoit des cartes. [cle] : identifiant unique.
typedef Participant = ({String cle, String nom});

/// Répartition d'une donne. Gardée par la page de jeu : fermer puis rouvrir
/// le comptage ne perd rien.
class Comptage {
  static const int pointsDernierPli = 5;
  static const int pointsMatch = 257;
  static const int pointsTour = 157; // avec le dernier pli

  /// Pomme : en dessous, le joueur reçoit une pomme.
  static const int seuilPomme = 21;

  static final List<Carte> jeu = [
    for (final c in CouleurCarte.values)
      for (final v in ValeurCarte.values) (couleur: c, valeur: v),
  ];

  final Map<Carte, String> _cartes = {}; // carte -> clé du participant
  String? _dernierPli;

  String? proprietaire(Carte carte) => _cartes[carte];
  int nombre(String cle) => _cartes.values.where((c) => c == cle).length;
  int get restantes => jeu.length - _cartes.length;

  bool aMatch(String cle) => nombre(cle) == jeu.length;

  /// Qui a fait le dernier pli ; sans doute possible en cas de match.
  String? get dernierPli => restantes == 0 && _cartes.values.toSet().length == 1
      ? _cartes.values.first
      : _dernierPli;

  bool complet(CouleurCarte? atout) =>
      atout != null && restantes == 0 && dernierPli != null;

  /// Il n'est pas nécessaire de distribuer toutes les cartes.
  bool validable(CouleurCarte? atout) => atout != null && _cartes.isNotEmpty;

  /// Un pli compte une carte par joueur : le nombre de cartes de [cle] doit
  /// être un multiple de [nbJoueurs]. Toujours vrai si le nombre de joueurs
  /// est inconnu (null) ou ne divise pas le jeu (5 ou 7 joueurs).
  bool plisEntiers(String cle, int? nbJoueurs) =>
      nbJoueurs == null ||
      nbJoueurs <= 0 ||
      jeu.length % nbJoueurs != 0 ||
      nombre(cle) % nbJoueurs == 0;

  /// Deux équipes : une seule a des cartes, l'autre ([cle]) reçoit donc tout
  /// ce qui n'est pas distribué.
  bool resteA(String cle, String autre) =>
      restantes > 0 && nombre(cle) == 0 && nombre(autre) > 0;

  /// Points d'une équipe, reste compris.
  int pointsEquipe(String cle, String autre, CouleurCarte? atout) =>
      resteA(cle, autre)
      ? pointsTour - points(autre, atout)
      : points(cle, atout);

  /// Donne la carte à [cle], ou la reprend si elle est déjà à lui.
  void basculer(Carte carte, String cle) =>
      _cartes[carte] == cle ? _cartes.remove(carte) : _cartes[carte] = cle;

  /// Donne à [cle] toutes les cartes qui ne sont à personne.
  void donnerReste(String cle) {
    for (final carte in jeu) {
      _cartes.putIfAbsent(carte, () => cle);
    }
  }

  void basculerDernierPli(String cle) =>
      _dernierPli = _dernierPli == cle ? null : cle;

  void effacer() {
    _cartes.clear();
    _dernierPli = null;
  }

  /// Pomme : joueurs qui ont le plus de points (plusieurs si égalité). Le
  /// meilleur gagne un point.
  List<String> meilleurs(Iterable<String> cles, CouleurCarte? atout) {
    final totaux = {for (final c in cles) c: points(c, atout)};
    final maximum = totaux.values.fold(0, (m, p) => p > m ? p : m);
    return [
      for (final MapEntry(:key, :value) in totaux.entries)
        if (value == maximum) key,
    ];
  }

  bool aPomme(String cle, CouleurCarte? atout) =>
      points(cle, atout) < seuilPomme;

  int points(String cle, CouleurCarte? atout) {
    if (aMatch(cle)) return pointsMatch;
    var total = dernierPli == cle ? pointsDernierPli : 0;
    for (final MapEntry(key: carte, value: proprietaire) in _cartes.entries) {
      if (proprietaire != cle) continue;
      total += carte.valeur.points(atout: carte.couleur == atout);
    }
    return total;
  }
}
