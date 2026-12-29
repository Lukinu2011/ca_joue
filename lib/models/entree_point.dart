/// ============================================================================
/// entree_point.dart — Modèles d'une partie en cours (Jass / Mise).
///
/// Contenu principal :
///  - EntreePoint.toJson() / fromJson() : sauvegarde d'un gain de points.
///  - Tour.depuis() : regroupe l'historique en tours.
///  - Tour.totalPtsEq1 / totalPtsEq2 : totaux d'un tour.
/// ============================================================================
library;

import 'couleur_carte.dart';

enum TypeGain { plie, annonce, special }

class EntreePoint {
  final double ptsEquipe1;
  final double ptsEquipe2;
  final TypeGain type;
  final String? description;
  final String? atoutPar; // pli : id du joueur qui a fait atout
  final int? atoutEquipe; // son équipe à ce moment (1 ou 2)
  final CouleurCarte? couleurAtout; // pli : couleur choisie

  EntreePoint({
    required this.ptsEquipe1,
    required this.ptsEquipe2,
    required this.type,
    this.description,
    this.atoutPar,
    this.atoutEquipe,
    this.couleurAtout,
  });

  Map<String, dynamic> toJson() => {
    'ptsEquipe1': ptsEquipe1,
    'ptsEquipe2': ptsEquipe2,
    'type': type.name,
    'description': description,
    if (atoutPar != null) 'atoutPar': atoutPar,
    if (atoutEquipe != null) 'atoutEquipe': atoutEquipe,
    if (couleurAtout != null) 'couleurAtout': couleurAtout!.name,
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
      couleurAtout: CouleurCarte.depuis(json['couleurAtout']),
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

  double get totalPtsEq1 => actions.fold(0.0, (s, a) => s + a.ptsEquipe1);
  double get totalPtsEq2 => actions.fold(0.0, (s, a) => s + a.ptsEquipe2);
}
