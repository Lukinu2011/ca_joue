/// ============================================================================
/// regles_jeu.dart — Règles et variantes expliquées pour chaque jeu.
///
/// Contenu principal :
///  - ReglesJeu.pour() : textes traduits d'un mode ('jass', 'mise', 'pomme').
///
/// Pour ajouter une variante : une ligne ici et ses textes dans les .arb.
/// ============================================================================
library;

import '../l10n/l10n_ext.dart';

typedef TexteRegle = ({String titre, String texte});

class ReglesJeu {
  final String nom;
  final List<TexteRegle> regles;
  final List<TexteRegle> variantes;

  const ReglesJeu({
    required this.nom,
    required this.regles,
    required this.variantes,
  });

  factory ReglesJeu.pour(String mode, AppLocalizations l) => switch (mode) {
    'mise' => ReglesJeu._mise(l),
    'pomme' => ReglesJeu._pomme(l),
    _ => ReglesJeu._jass(l),
  };

  /// Variantes que l'app sait compter (Jass et Mise).
  static List<TexteRegle> _pointsDoubles(AppLocalizations l) => [
    (
      titre: l.variantepiquedouble,
      texte: '${l.variantepiquedoubletexte}\n${l.regleappvariantepoints}',
    ),
    (
      titre: l.variantenoirsdouble,
      texte: '${l.variantenoirsdoubletexte}\n${l.regleappvariantepoints}',
    ),
  ];

  factory ReglesJeu._jass(AppLocalizations l) => ReglesJeu(
    nom: l.jass,
    regles: [
      (titre: l.reglebut, texte: l.reglejassbut),
      (titre: l.regledistribution, texte: l.reglejassdistribution),
      (titre: l.reglederoulement, texte: l.reglejassderoulement),
      (titre: l.reglevaleurs, texte: l.reglevaleurstexte),
      (titre: l.regleannonces, texte: l.regleannoncestexte),
    ],
    variantes: [
      ..._pointsDoubles(l),
      (titre: l.varianteobenabe, texte: l.varianteobenabetexte),
      (titre: l.varianteslalom, texte: l.varianteslalomtexte),
      (titre: l.variantecoiffeur, texte: l.variantecoiffeurtexte),
      (titre: l.variantedifferentiel, texte: l.variantedifferentieltexte),
      (titre: l.variantesidi, texte: l.variantesiditexte),
      (titre: l.variantemolotow, texte: l.variantemolotowtexte),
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
    variantes: [
      (titre: l.variantemisetrois, texte: l.variantemisetroistexte),
      (titre: l.variantemisecinq, texte: l.variantemisecinqtexte),
      (titre: l.variantemisesecret, texte: l.variantemisesecrettexte),
      (titre: l.variantemiserenoncer, texte: l.variantemiserenoncertexte),
      ..._pointsDoubles(l),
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
    variantes: [
      (titre: l.variantepommedeux, texte: l.variantepommedeuxtexte),
      (titre: l.variantepommetrois, texte: l.variantepommetroistexte),
      (titre: l.variantepommequatre, texte: l.variantepommequatretexte),
      (titre: l.variantetroispommes, texte: l.variantetroispommestexte),
    ],
  );
}
