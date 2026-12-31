/// ============================================================================
/// app_colors.dart — Couleurs sémantiques indépendantes du thème.
///
/// Contenu principal :
///  - AppColors : toutes les couleurs hors thème (état, actions, podium,
///    statistiques, ombres). Aucune couleur en dur dans pages/ ni widgets/.
///
/// Les couleurs qui changent avec le thème (fond, texte, cercles de score)
/// restent dans les palettes de app_theme.dart.
/// ============================================================================
library;

import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color danger = Colors.red;
  static const Color succes = Color(0xFF30B308);
  static const Color edition = Colors.blue;
  static const Color annonce = Colors.orange; // annonces, retour arrière, invités
  static const Color special = Colors.purple; // points spéciaux
  static const Color pli = Colors.blue;
  static const Color atout = Color(0xFFC2185B); // joueur qui fait atout (valeur par défaut)
  static const Color plot = Color(0xFF1565C0); // carte du plot (Ram's)
  static const Color plotSecours = Color(0xFFE65100); // atout déjà bleu
  static const Color discret = Colors.grey;
  static const Color surAccent = Colors.white; // texte sur fond coloré
  static const Color couronne = Color(0xFFFFC107);
  static const Color voile = Color(0x1E7F7F7F);
  static const Color transparent = Colors.transparent;

  // Symboles des cartes, toujours sur fond blanc
  static const Color patate = Color(0xFFC99A5B);
  static const Color patateOmbre = Color(0xFF7F5529);
  static const Color chipsSachet = Color(0xFFDB2A1C);
  static const Color chipsBord = Color(0xFFA5180F);
  static const Color chipsChamp = Color(0xFF5FA33A);
  static const Color chips = Color(0xFFF6D12F);
  static const Color tartePate = Color(0xFFD08A3E);
  static const Color tarteMoule = Color(0xFF6F8FA6);
  static const Color tarteGarniture = Color(0xFFFFD27A);

  /// Or lisible sur le fond du thème.
  static const Color _orSurClair = Color(0xFFA87400);
  static Color couleurOr(Brightness fond) =>
      fond == Brightness.dark ? couronne : _orSurClair;

  static const Color carteRouge = Color(0xFFD8393B);
  static const Color carteNoire = Color(0xFF24272E);
  static const Color carteJaune = Color(0xFFF4B830);
  static const Color carteVerte = Color(0xFF3D9A5A);

  // Équipes ou joueurs du comptage avancé (texte blanc lisible dessus)
  static const List<Color> participants = [
    Color(0xFF1976D2),
    Color(0xFFD84315),
    Color(0xFF388E3C),
    Color(0xFF7B1FA2),
    Color(0xFF00838F),
    Color(0xFFAD1457),
    Color(0xFF795548),
    Color(0xFF546E7A),
  ];

  // Pins : centre de chaque groupe
  static const Color pinGeneral = Color(0xFF2563B8);
  static const Color pinJass = Color(0xFF7A3AA0);
  static const Color pinMise = Color(0xFFC25A00);
  static const Color pinPomme = Color(0xFF2F7D32);
  static const Color pinPatate = Color(0xFF8A5A22);
  static const Color pinRams = Color(0xFF0F7C8A);
  static const Color pinSecret = Color(0xFF2B2F3A);

  // Pins : bord de chaque niveau (haut, bas, tranche), du bois au rubis
  static const List<(Color, Color, Color)> pinNiveaux = [
    (Color(0xFFB98A5A), Color(0xFF6D4727), Color(0xFF4A2C14)),
    (Color(0xFFC3CBD0), Color(0xFF87939A), Color(0xFF566068)),
    (Color(0xFFE2A06A), Color(0xFF94552A), Color(0xFF5E3214)),
    (Color(0xFFFFFFFF), Color(0xFF9AA5AC), Color(0xFF646E75)),
    (Color(0xFFFFE27A), Color(0xFFC68A12), Color(0xFF855705)),
    (Color(0xFF8FE0E8), Color(0xFF7A3FC4), Color(0xFF432076)),
    (Color(0xFFFF6B7D), Color(0xFF9C0621), Color(0xFF5C0010)),
  ];

  // Tissu des pins sans niveau, selon la rareté : commun à légendaire
  static const List<(Color, Color, Color)> pinRaretes = [
    (Color(0xFF8A9BA8), Color(0xFF5F7080), Color(0xFF3A4752)),
    (Color(0xFF3F8FE0), Color(0xFF1F5FA8), Color(0xFF0E3768)),
    (Color(0xFFA95BE0), Color(0xFF7329A8), Color(0xFF43136A)),
    (Color(0xFFFFC02E), Color(0xFFE07A00), Color(0xFF8A4300)),
  ];
  static const Color pinTrameClaire = Color(0x59FFFFFF);
  static const Color pinTrameSombre = Color(0x59000000);
  static const Color pinCouture = Color(0xFFFFF3E8);

  // Courbes du graphique, dans cet ordre : les voisines restent distinctes
  // pour les daltoniens
  static const List<Color> courbesClair = [
    Color(0xFF257DE0),
    Color(0xFFF47230),
    Color(0xFF00B894),
    Color(0xFFF2A600),
    Color(0xFFEE7FAC),
    Color(0xFF008A17),
    Color(0xFF6A4CE2),
    Color(0xFFEC4647),
  ];
  static const List<Color> courbesSombre = [
    Color(0xFF338CED),
    Color(0xFFE76624),
    Color(0xFF00A888),
    Color(0xFFD28E05),
    Color(0xFFE24D8B),
    Color(0xFF0AAC23),
    Color(0xFF9887EF),
    Color(0xFFEB6263),
  ];

  // Calendrier des parties : 1, 2, 3, puis 4 parties et plus par jour
  static const List<Color> calendrierClair = [
    Color(0xFF86B6EF),
    Color(0xFF4A90E2),
    Color(0xFF256ABF),
    Color(0xFF0D366B),
  ];
  static const List<Color> calendrierSombre = [
    Color(0xFF256ABF),
    Color(0xFF3F8BE8),
    Color(0xFF86B6EF),
    Color(0xFFCDE2FB),
  ];

  // Poissons du 1er avril
  static const Color poissonOrange = Color(0xFFFF8A3D);
  static const Color poissonBleu = Color(0xFF3FA7E0);
  static const Color poissonVert = Color(0xFF45B27A);
  static const Color poissonRose = Color(0xFFE86A9A);
  static const Color pinRubisOmbre = Color(0x55440000);

  // Diamant : contour, tranche, puis facettes de l'ombre à la lumière
  static const Color pinDiamantContour = Color(0xFF0C2F6B);
  static const Color pinDiamantTranche = Color(0xFF071D45);
  static const List<Color> pinDiamantFacettes = [
    Color(0xFF1669C9),
    Color(0xFF1F8FE6),
    Color(0xFF35B6F7),
    Color(0xFF7DDCFF),
    Color(0xFFD8F8FF),
  ];

  // Icônes du menu de partie
  static const Color menuAnnuler = Color(0xFF4CAF50);
  static const Color menuSauver = Color(0xFF26A8E3);
  static const Color menuCharger = Color(0xFFFFC107);
  static const Color menuSpecial = Color(0xFF9C27B0);
  static const Color menuTerminer = Color(0xFFE91E63);
  static const Color menuAccueil = Color(0xFF3F51B5);
  static const Color menuAffichage = Color(0xFF009688);
  static const Color menuQuitter = Color(0xFFF44336);

  // Neutres (contours, dégradés, contraste)
  static const Color noir = Colors.black;
  static const Color blanc = Colors.white;
  static const Color bordureNeutre = Color(0xFFBDBDBD);
  static const Color fondEntete = Colors.black12; // en-tête de tableau

  // Ombres, de la plus légère à la plus forte
  static const Color ombreLegere = Colors.black26;
  static const Color ombreMoyenne = Colors.black38;
  static const Color ombreTexte = Colors.black45;
  static const Color ombreForte = Colors.black54;

  // Podium d'une partie
  static const Color podiumOr = couronne;
  static const Color podiumArgent = Color(0xFFB0BEC5);
  static const Color podiumBronze = Color(0xFFCD7F32);
  static const Color podiumAutre = Colors.blueGrey;
  static const Color texteSurPodium = Colors.black87;

  // Rang dans les statistiques des joueurs
  static const Color rangOr = Colors.amber;
  static const Color rangArgent = Color(0xFFBDBDBD);
  static const Color rangBronze = Color(0xFFA1887F);
  static const Color rangAutre = Color(0xFFBBDEFB);
  static const Color rangAutreTexte = Color(0xFF0D47A1);

  // Résultats et valeurs des statistiques
  static const Color victoire = Colors.green;
  static const Color victoireVive = Color(0xFF1FE025);
  static const Color nul = Colors.orange;
  static const Color defaite = Colors.red;
  static const Color statNeutre = Color(0xFF616161);
  static const Color statParties = Color(0xFF585858);
  static const Color iconeSelectionnee = Color(0xFFBEBEBE);
  static const Color texteSecondaire = Color(0xFF7F7F7F);
  static const Color statPoints = Colors.blue;
  static const Color statPommes = Colors.red;

  /// Nombre de patates : lisible sur une carte claire ou sombre.
  static Color nombrePatates(Brightness fond) =>
      fond == Brightness.dark ? patate : pinPatate;

  static const Color statPlis = Colors.teal;
  static const Color statAnnonces = Colors.purple;
  static const Color statSpeciaux = Colors.orange;

  // Curseurs RVB du sélecteur de couleur
  static const Color canalRouge = Colors.red;
  static const Color canalVert = Colors.green;
  static const Color canalBleu = Colors.blue;
}
