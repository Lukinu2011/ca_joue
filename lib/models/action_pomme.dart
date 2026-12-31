/// ============================================================================
/// action_pomme.dart — Déroulement d'une partie de Pomme terminée.
///
/// Contenu principal :
///  - ActionPomme : un point, une pomme ou une fin de tour.
///  - ActionPomme.depuisHistorique() : à partir de la partie en cours.
///  - toMap() / fromMap() : enregistrement, sans les valeurs habituelles.
///
/// Les joueurs sont désignés par leur position dans `joueursPomme`.
/// ============================================================================
library;

import 'couleur_carte.dart';
import 'ordre_blind.dart';

enum TypeActionPomme { point, pomme, tour }

class ActionPomme {
  final TypeActionPomme type;
  final int? joueur; // point ou pomme
  final int valeur;
  final int? heure; // secondes depuis le début de la partie

  // Fin de tour
  final int? designe; // pouvait prendre la blind
  final List<int>? blinds; // ceux qui l'ont prise ; null : pas indiqué
  final CouleurCarte? couleur;
  final Map<int, int> cartes; // comptage avancé : joueur -> points

  const ActionPomme({
    required this.type,
    this.joueur,
    this.valeur = 1,
    this.heure,
    this.designe,
    this.blinds,
    this.couleur,
    this.cartes = const {},
  });

  /// [position] : place d'un joueur d'après sa clé ou son nom ; null : absent
  /// de la partie enregistrée.
  static List<ActionPomme> depuisHistorique(
    List<Map<String, dynamic>> historique, {
    required int? Function(String? cle) parCle,
    required int? Function(String? nom) parNom,
  }) => [
    for (final e in historique)
      if (e['type'] == typeTourPomme)
        ActionPomme(
          type: TypeActionPomme.tour,
          heure: (e['heure'] as num?)?.toInt(),
          designe: parCle(e['avant']?.toString()),
          blinds: e['blinds'] is List
              ? [for (final c in e['blinds'] as List) ?parCle('$c')]
              : null,
          couleur: CouleurCarte.depuis(e['couleurAtout']),
          cartes: {
            for (final MapEntry(:key, :value)
                in ((e['cartes'] as Map?) ?? const {}).entries)
              ?parCle('$key'): (value as num).toInt(),
          },
        )
      else if (parNom(e['joueur']?.toString()) case final joueur?)
        ActionPomme(
          type: e['type'] == 'pomme'
              ? TypeActionPomme.pomme
              : TypeActionPomme.point,
          joueur: joueur,
          valeur: (e['valeur'] as num?)?.toInt() ?? 1,
          heure: (e['heure'] as num?)?.toInt(),
        ),
  ];

  /// Clés courtes : une partie contient beaucoup d'actions.
  Map<String, dynamic> toMap() => {
    if (type != TypeActionPomme.point) 'type': type.name,
    'j': ?joueur,
    if (valeur != 1) 'v': valeur,
    'h': ?heure,
    'designe': ?designe,
    'blinds': ?blinds,
    'couleur': ?couleur?.name,
    if (cartes.isNotEmpty) 'cartes': cartes,
  };

  factory ActionPomme.fromMap(Map<dynamic, dynamic> map) => ActionPomme(
    type: TypeActionPomme.values.firstWhere(
      (t) => t.name == map['type'],
      orElse: () => TypeActionPomme.point,
    ),
    joueur: (map['j'] as num?)?.toInt(),
    valeur: (map['v'] as num?)?.toInt() ?? 1,
    heure: (map['h'] as num?)?.toInt(),
    designe: (map['designe'] as num?)?.toInt(),
    blinds: (map['blinds'] as List?)?.map((b) => (b as num).toInt()).toList(),
    couleur: CouleurCarte.depuis(map['couleur']),
    cartes: {
      for (final MapEntry(:key, :value)
          in ((map['cartes'] as Map?) ?? const {}).entries)
        (key as num).toInt(): (value as num).toInt(),
    },
  );
}
