/// ============================================================================
/// entree_point.dart — Modèles d'une partie en cours (Jass / Mise).
///
/// Contenu principal :
///  - EntreePoint.toJson() / fromJson() : sauvegarde d'un gain de points.
///  - EntreePoint.brut() / avecDouble() : points notés, puis doublés ou non.
///  - Tour.depuis() : regroupe l'historique en tours.
///  - Tour.totalPtsEq1 / totalPtsEq2 : totaux d'un tour.
/// ============================================================================
library;

import 'couleur_carte.dart';

enum TypeGain { plie, annonce, special }

class EntreePoint {
  /// Points comptés dans le score : déjà doublés si [compteDouble].
  final double ptsEquipe1;
  final double ptsEquipe2;
  final TypeGain type;
  final String? description;
  final String? atoutPar; // pli : id du joueur qui a fait atout
  final int? atoutEquipe; // son équipe à ce moment (1 ou 2)
  final List<String> chibres; // pli : ids de ceux qui ont passé l'atout
  final String? annoncePar; // annonce : id du joueur, null : pas indiqué
  final int? dernierPli; // pli : équipe qui fait le dernier (1 ou 2)
  final int? heure; // secondes depuis le début de la partie
  final CouleurCarte? couleurAtout; // pli : couleur choisie
  final bool compteDouble; // variante : points notés × 2

  /// Atouts remplacés pendant le tour, après cette entrée (pour annuler).
  final List<CouleurCarte?> atoutsRemplaces;

  EntreePoint({
    required this.ptsEquipe1,
    required this.ptsEquipe2,
    required this.type,
    this.description,
    this.atoutPar,
    this.atoutEquipe,
    this.chibres = const [],
    this.annoncePar,
    this.dernierPli,
    this.heure,
    this.couleurAtout,
    this.compteDouble = false,
    List<CouleurCarte?>? atoutsRemplaces,
  }) : atoutsRemplaces = atoutsRemplaces ?? [];

  /// Points notés par les joueurs, avant doublement.
  double brut(int equipe) =>
      (equipe == 1 ? ptsEquipe1 : ptsEquipe2) / (compteDouble ? 2 : 1);

  /// La même entrée, doublée ou non. Les points spéciaux ne doublent jamais.
  EntreePoint avecDouble(bool doubler) {
    final actif = doubler && type != TypeGain.special;
    if (actif == compteDouble) return this;
    final facteur = actif ? 2 : 1;
    return EntreePoint(
      ptsEquipe1: brut(1) * facteur,
      ptsEquipe2: brut(2) * facteur,
      type: type,
      description: description,
      atoutPar: atoutPar,
      atoutEquipe: atoutEquipe,
      chibres: chibres,
      annoncePar: annoncePar,
      dernierPli: dernierPli,
      heure: heure,
      couleurAtout: couleurAtout,
      compteDouble: actif,
      atoutsRemplaces: atoutsRemplaces,
    );
  }

  Map<String, dynamic> toJson() => {
    'ptsEquipe1': ptsEquipe1,
    'ptsEquipe2': ptsEquipe2,
    'type': type.name,
    'description': description,
    if (atoutPar != null) 'atoutPar': atoutPar,
    if (atoutEquipe != null) 'atoutEquipe': atoutEquipe,
    if (chibres.isNotEmpty) 'chibres': chibres,
    'annoncePar': ?annoncePar,
    'dernierPli': ?dernierPli,
    'heure': ?heure,
    if (couleurAtout != null) 'couleurAtout': couleurAtout!.name,
    if (compteDouble) 'compteDouble': true,
    if (atoutsRemplaces.isNotEmpty)
      'atoutsRemplaces': [for (final c in atoutsRemplaces) c?.name],
  };

  factory EntreePoint.fromJson(Map<String, dynamic> json) {
    return EntreePoint(
      ptsEquipe1: (json['ptsEquipe1'] as num).toDouble(),
      ptsEquipe2: (json['ptsEquipe2'] as num).toDouble(),
      type: TypeGain.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => TypeGain.plie,
      ),
      description: json['description'] as String?,
      atoutPar: json['atoutPar'] as String?,
      atoutEquipe: (json['atoutEquipe'] as num?)?.toInt(),
      chibres: List<String>.from(json['chibres'] ?? const []),
      annoncePar: json['annoncePar'] as String?,
      // Un texte (id d'un joueur) dans une version de quelques heures
      dernierPli: json['dernierPli'] is int ? json['dernierPli'] as int : null,
      heure: (json['heure'] as num?)?.toInt(),
      couleurAtout: CouleurCarte.depuis(json['couleurAtout']),
      compteDouble: json['compteDouble'] == true,
      atoutsRemplaces: [
        for (final c in (json['atoutsRemplaces'] as List?) ?? const [])
          CouleurCarte.depuis(c),
      ],
    );
  }
}

class Tour {
  final int numero;
  final List<EntreePoint> actions;

  Tour({required this.numero, required this.actions});

  /// Un pli termine un tour ; des annonces sans pli forment le tour en cours.
  static List<Tour> depuis(List<EntreePoint> historique) {
    final tours = <Tour>[];
    var actions = <EntreePoint>[];
    for (final e in historique) {
      actions.add(e);
      if (e.type == TypeGain.plie) {
        tours.add(Tour(numero: tours.length + 1, actions: actions));
        actions = [];
      }
    }
    if (actions.isNotEmpty) {
      tours.add(Tour(numero: tours.length + 1, actions: actions));
    }
    return tours;
  }

  bool get compteDouble => actions.any((a) => a.compteDouble);

  double get totalPtsEq1 => actions.fold(0.0, (s, a) => s + a.ptsEquipe1);
  double get totalPtsEq2 => actions.fold(0.0, (s, a) => s + a.ptsEquipe2);
}
