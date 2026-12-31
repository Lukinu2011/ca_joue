/// ============================================================================
/// chronometre.dart — Heures d'une partie : début, actions, interruptions.
///
/// Contenu principal :
///  - Chronometre.noter() : une action vient d'être faite ; retourne son heure.
///  - Chronometre.reprendre() : partie rechargée ; une longue absence est
///    retirée de la durée.
///  - absences / pauses : temps où la partie n'était pas ouverte.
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

  /// Absence notée quand la partie est rechargée ; plus courte, elle est
  /// ignorée.
  static const int absenceNotee = 600;

  /// Remplacée dans les tests.
  @visibleForTesting
  static DateTime Function() horloge = DateTime.now;

  static int get _maintenant => horloge().millisecondsSinceEpoch ~/ 1000;

  /// Début, en secondes depuis 1970.
  final int debut;
  int _derniere; // dernière action

  /// Absences avant un rechargement : de, à.
  final List<(int, int)> absences;

  Chronometre._(this.debut, this._derniere, this.absences);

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
    if (retour - avant > absenceNotee) absences.add((avant, retour));
  }

  /// Absences assez longues pour être retirées de la durée.
  Iterable<(int, int)> get pauses =>
      absences.where((a) => a.$2 - a.$1 > absenceMax);

  DateTime get dateDebut => DateTime.fromMillisecondsSinceEpoch(debut * 1000);
  DateTime get dateFin => dateDebut.add(Duration(seconds: _derniere));

  Duration get duree => Duration(
    seconds: pauses.fold(_derniere, (s, i) => s - (i.$2 - i.$1)),
  );

  List<int> toJson() => [
    debut,
    _derniere,
    for (final (de, a) in absences) ...[de, a],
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
