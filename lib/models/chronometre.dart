/// ============================================================================
/// chronometre.dart — Heures d'une partie : début, actions, interruptions.
///
/// Contenu principal :
///  - Chronometre.noter() : une action vient d'être faite ; retourne son heure.
///  - Chronometre.reprendre() : partie rechargée ; une longue absence est
///    retirée de la durée.
///  - Chronometre.duree : temps de jeu, sans les interruptions.
///  - toJson() / fromJson() : une courte liste de nombres.
///
/// Les heures sont en secondes depuis le début de la partie.
/// ============================================================================
library;

import 'package:flutter/foundation.dart';

class Chronometre {
  /// Absence retirée de la durée quand la partie est rechargée après.
  static const int absenceMax = 3600;

  /// Remplacée dans les tests.
  @visibleForTesting
  static DateTime Function() horloge = DateTime.now;

  static int get _maintenant => horloge().millisecondsSinceEpoch ~/ 1000;

  /// Début, en secondes depuis 1970.
  final int debut;
  int _derniere; // dernière action
  final List<(int, int)> _interruptions; // de, à

  Chronometre._(this.debut, this._derniere, this._interruptions);

  factory Chronometre.demarrer() => Chronometre._(_maintenant, 0, []);

  /// Jamais en arrière, même si l'heure du téléphone change.
  int _ecoulees() {
    final s = _maintenant - debut;
    return s < _derniere ? _derniere : s;
  }

  int noter() => _derniere = _ecoulees();

  void reprendre() {
    final avant = _derniere;
    final retour = noter();
    if (retour - avant > absenceMax) _interruptions.add((avant, retour));
  }

  Duration get duree => Duration(
    seconds: _interruptions.fold(_derniere, (s, i) => s - (i.$2 - i.$1)),
  );

  List<int> toJson() => [
    debut,
    _derniere,
    for (final (de, a) in _interruptions) ...[de, a],
  ];

  /// null : partie d'avant l'enregistrement des heures.
  static Chronometre? fromJson(dynamic json) {
    if (json is! List || json.length < 2 || json.length.isOdd) return null;
    final n = [for (final v in json) (v as num).toInt()];
    return Chronometre._(n[0], n[1], [
      for (var i = 2; i < n.length; i += 2) (n[i], n[i + 1]),
    ]);
  }
}
