/// ============================================================================
/// regles_jeu.dart — Règles expliquées pour chaque jeu.
///
/// Contenu principal :
///  - ReglesJeu.pour() : textes traduits d'un mode ('jass', 'mise', 'pomme', 'rams').
///
/// Variantes : models/variante.dart.
/// ============================================================================
library;

import '../l10n/l10n_ext.dart';

typedef TexteRegle = ({String titre, String texte});

class ReglesJeu {
  final String nom;
  final List<TexteRegle> regles;

  const ReglesJeu({required this.nom, required this.regles});

  factory ReglesJeu.pour(String mode, AppLocalizations l) => switch (mode) {
    'mise' => ReglesJeu._mise(l),
    'pomme' => ReglesJeu._pomme(l),
    'rams' => ReglesJeu._rams(l),
    _ => ReglesJeu._jass(l),
  };

  factory ReglesJeu._jass(AppLocalizations l) => ReglesJeu(
    nom: l.jass,
    regles: [
      (titre: l.reglebut, texte: l.reglejassbut),
      (titre: l.regledistribution, texte: l.reglejassdistribution),
      (titre: l.reglederoulement, texte: l.reglejassderoulement),
      (titre: l.reglevaleurs, texte: l.reglevaleurstexte),
      (titre: l.regleannonces, texte: l.regleannoncestexte),
    ],
  );

  factory ReglesJeu._mise(AppLocalizations l) => ReglesJeu(
    nom: l.mise,
    regles: [
      (titre: l.reglebut, texte: l.reglemisebut),
      (titre: l.regledistribution, texte: l.reglemisedistribution),
      (titre: l.regleencheres, texte: l.reglemiseencheres),
      (titre: l.reglederoulement, texte: l.reglemisederoulement),
      (titre: l.reglevaleurs, texte: l.reglevaleurstexte),
      (titre: l.regleannonces, texte: l.regleannoncestexte),
    ],
  );

  factory ReglesJeu._pomme(AppLocalizations l) => ReglesJeu(
    nom: l.pomme,
    regles: [
      (titre: l.reglebut, texte: l.reglepommebut),
      (titre: l.regledistribution, texte: l.reglepommedistribution),
      (titre: l.regleblind, texte: l.reglepommeblind),
      (titre: l.points, texte: l.reglepommepoints),
      (titre: l.reglevaleurs, texte: l.reglevaleurstexte),
    ],
  );

  factory ReglesJeu._rams(AppLocalizations l) => ReglesJeu(
    nom: l.rams,
    regles: [
      (titre: l.reglebut, texte: l.regleramsbut),
      (titre: l.regledistribution, texte: l.regleramsdistribution),
      (titre: l.regleramsblinder, texte: l.regleramsblindertexte),
      (titre: l.reglederoulement, texte: l.regleramsderoulement),
      (titre: l.reglescartesordre, texte: l.regleramsordre),
      (titre: l.points, texte: l.regleramspoints),
    ],
  );
}
