/// ============================================================================
/// periode.dart — Jour, semaine, mois ou année à afficher (statistiques).
///
/// Contenu principal :
///  - Periode.contenant() : la période d'un type qui contient une date.
///  - contient() : une partie est dans la période.
///  - decalee() : période suivante ou précédente.
///  - titre() : « décembre 2026 », traduit.
/// ============================================================================
library;

import 'package:flutter/material.dart';

enum TypePeriode { tout, jour, semaine, mois, annee }

class Periode {
  final TypePeriode type;

  /// Fin non comprise. Sans effet pour [TypePeriode.tout].
  final DateTime debut, fin;

  const Periode._(this.type, this.debut, this.fin);

  static final Periode tout = Periode._(
    TypePeriode.tout,
    DateTime(0),
    DateTime(0),
  );

  /// Les semaines commencent le lundi.
  factory Periode.contenant(TypePeriode type, DateTime date) {
    final DateTime(year: a, month: m, day: j, weekday: s) = date;
    // Par les champs de la date : un changement d'heure ne décale rien
    return switch (type) {
      TypePeriode.tout => tout,
      TypePeriode.jour => Periode._(
        type,
        DateTime(a, m, j),
        DateTime(a, m, j + 1),
      ),
      TypePeriode.semaine => Periode._(
        type,
        DateTime(a, m, j - s + 1),
        DateTime(a, m, j - s + 8),
      ),
      TypePeriode.mois => Periode._(type, DateTime(a, m), DateTime(a, m + 1)),
      TypePeriode.annee => Periode._(type, DateTime(a), DateTime(a + 1)),
    };
  }

  bool get estTout => type == TypePeriode.tout;

  bool contient(int dateInt) =>
      estTout ||
      (dateInt >= debut.millisecondsSinceEpoch &&
          dateInt < fin.millisecondsSinceEpoch);

  /// [sens] : 1 pour la suivante, -1 pour la précédente.
  Periode decalee(int sens) => estTout
      ? this
      : Periode.contenant(
          type,
          sens > 0 ? fin : DateTime(debut.year, debut.month, debut.day - 1),
        );

  String titre(MaterialLocalizations l) {
    final dernier = DateTime(fin.year, fin.month, fin.day - 1);
    return switch (type) {
      TypePeriode.tout => '',
      TypePeriode.jour => l.formatFullDate(debut),
      TypePeriode.semaine =>
        '${l.formatShortMonthDay(debut)} – '
            '${l.formatShortMonthDay(dernier)} ${dernier.year}',
      TypePeriode.mois => l.formatMonthYear(debut),
      TypePeriode.annee => '${debut.year}',
    };
  }
}
