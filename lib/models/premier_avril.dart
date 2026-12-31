/// ============================================================================
/// premier_avril.dart — Surprise du 1er avril.
///
/// Contenu principal :
///  - PremierAvril.actif : vrai ce jour-là ; les pommes deviennent des
///    poissons (icone_pomme.dart) et d'autres nagent sur l'accueil.
///
/// Seulement de l'affichage : aucune donnée enregistrée ne change.
/// ============================================================================
library;

import 'package:flutter/foundation.dart';

abstract final class PremierAvril {
  /// Remplacée dans les tests.
  @visibleForTesting
  static DateTime Function() horloge = DateTime.now;

  static bool get actif {
    final d = horloge();
    return d.month == DateTime.april && d.day == 1;
  }
}
