/// ============================================================================
/// app_dimensions.dart — Espacements, arrondis, élévations, icônes.
///
/// Contenu principal :
///  - AppSpacing : marges et espaces (grille de 4).
///  - AppRadius : arrondis (+ formes asymétriques des cartes d'équipe).
///  - AppElevation : ombres.
///  - AppIconSize / AppSizes : tailles des icônes et éléments fixes.
/// ============================================================================
library;

import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xxs = 2, xs = 4, sm = 8, md = 12, lg = 16, xl = 24;
}

abstract final class AppRadius {
  static const double sm = 6, md = 8, lg = 12, xl = 20, xxl = 30;

  static const RoundedRectangleBorder carteEquipe1 = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topRight: Radius.circular(xl),
      bottomLeft: Radius.circular(xxl),
      bottomRight: Radius.circular(xl),
    ),
  );
  static const RoundedRectangleBorder carteEquipe2 = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(xl),
      bottomLeft: Radius.circular(xl),
      bottomRight: Radius.circular(xxl),
    ),
  );
}

abstract final class AppElevation {
  static const double basse = 2, moyenne = 3, carte = 6, haute = 10;
}

abstract final class AppIconSize {
  static const double sm = 16, md = 20, lg = 24, xl = 30;

  /// Pins : à côté d'un nom, dans l'annonce, dans leur page.
  static const double pin = 22, pinMoyen = 56, pinGrand = 72;
}

abstract final class AppSizes {
  /// Écran pour lequel l'interface est réglée ; les autres sont mis à l'échelle
  /// (widgets/mise_a_echelle.dart).
  static const Size ecranReference = Size(360, 760);

  /// Réduction maximale de l'interface.
  static const double echelleMin = 0.7;

  /// Hauteur de toutes les barres d'application.
  static const double appBar = 40;

  /// Largeur réservée à l'icône d'un champ (préparation).
  static const double iconeChamp = 36;

  /// Boutons des quatre couleurs de cartes, en partie.
  static const double boutonCouleur = 40;

  /// Bouton « Chibrer », à côté des couleurs.
  static const double boutonChibre = 50;

  /// Ligne d'un menu déroulant des statistiques.
  static const double ligneMenu = 44;

  /// Repère d'un lieu sur la carte.
  static const double repereCarte = 44;

  /// Bord libre en haut et en bas, même quand les barres du téléphone sont
  /// cachées.
  static const double bordSecurite = 8;

  /// Hauteur d'une carte du comptage avancé, selon la taille choisie. À la
  /// taille de l'écran, la moyenne est la hauteur minimale.
  static const double carteComptagePetite = 48;
  static const double carteComptageMoyenne = 64;
  static const double carteComptageGrande = 120;

  /// Petite carte entière, aux proportions des images (200 x 297).
  static const Size carteEntiere = Size(28, 41.5);

  /// Une ligne de la liste des joueurs (préparation).
  static const double ligneJoueur = 30;

  /// Place réservée au nom du joueur qui fait atout.
  static const double puceAtout = 22;
}
