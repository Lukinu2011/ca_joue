/// ============================================================================
/// reglage_chute.dart — Réglages de « Ramasse 36 » : cartes et physique.
///
/// Contenu principal :
///  - ReglageChute : un réglage, avec sa valeur d'origine et ses limites.
///  - ReglageChute.valeur / facteur / definir() : lecture et écriture.
///  - ReglageChute.reinitialiser() : retour aux valeurs d'origine.
///
/// Stockés dans Hive `settings_box`, clé `chute_<nom>`.
/// ============================================================================
library;

import 'package:hive_flutter/hive_flutter.dart';

/// En pour cent, sauf [cartes]. Les noms servent de clés : ne pas les renommer.
enum ReglageChute {
  cartes(origine: 36, min: 0, max: 36, pas: 1),
  poidsBoutons(origine: 100, min: 50, max: 300, pas: 10),
  poidsCartes(origine: 100, min: 50, max: 300, pas: 10),
  gravite(origine: 100, min: 0, max: 300, pas: 10),
  rebond(origine: 35, min: 0, max: 90, pas: 5),
  secousses(origine: 100, min: 0, max: 300, pas: 10),
  impulsion(origine: 100, min: 0, max: 300, pas: 10);

  final int origine, min, max, pas;

  const ReglageChute({
    required this.origine,
    required this.min,
    required this.max,
    required this.pas,
  });

  static Box get _box => Hive.box('settings_box');
  String get _cle => 'chute_$name';

  int get valeur =>
      (_box.get(_cle, defaultValue: origine) as num).toInt().clamp(min, max);
  double get facteur => valeur / 100;

  Future<void> definir(int valeur) => _box.put(_cle, valeur);

  static Future<void> reinitialiser() =>
      _box.deleteAll([for (final r in values) r._cle]);
}
