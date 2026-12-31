/// ============================================================================
/// app_dimensions.dart — Espacements, arrondis, élévations, icônes.
///
/// Contenu principal :
///  - AppSpacing : marges et espaces (grille de 4).
///  - AppRadius : arrondis.
///  - AppElevation : ombres.
///  - AppIconSize / AppSizes : tailles des icônes et éléments fixes.
/// ============================================================================
library;

import 'dart:ui';

abstract final class AppSpacing {
  static const double xxs = 2, xs = 4, sm = 8, md = 12, lg = 16, xl = 24;
}

abstract final class AppRadius {
  static const double sm = 6, md = 8, lg = 12, carte = 16, xl = 20, xxl = 30;
}

abstract final class AppElevation {
  static const double basse = 2, moyenne = 3, carte = 6, haute = 10;
}

abstract final class AppIconSize {
  /// Taille choisie dans les paramètres ; 1 : moyenne.
  static double facteur = 1;

  static double get sm => 16 * facteur;
  static double get md => 20 * facteur;
  static double get lg => 24 * facteur;
  static double get xl => 30 * facteur;

  /// Pins : à côté d'un nom, dans l'annonce, dans leur page.
  static const double pin = 22, pinMoyen = 56, pinGrand = 72, pinFenetre = 112;
}

abstract final class AppSizes {
  /// Écran pour lequel l'interface est réglée ; les autres sont mis à l'échelle
  /// (widgets/mise_a_echelle.dart).
  static const Size ecranReference = Size(360, 760);

  /// Réduction maximale de l'interface.
  static const double echelleMin = 0.7;

  /// Hauteur de toutes les barres d'application.
  static const double appBar = 44;

  /// Largeur réservée à l'icône d'un champ (préparation).
  static const double iconeChamp = 36;

  /// Boutons des quatre couleurs de cartes, en partie.
  static const double boutonCouleur = 40;

  /// Bouton « Chibrer », à côté des couleurs.
  static const double boutonChibre = 50;

  /// Bouton « + » de la page des joueurs.
  static const double boutonAjout = 60;

  /// Icône d'un bouton de l'accueil.
  static const double pastilleMenu = 40;

  /// Barre d'avancée d'un pin.
  static const double barrePin = 6;

  /// Ligne d'un menu déroulant des statistiques.
  static const double ligneMenu = 44;

  /// Graphique d'un seul joueur, dans une carte dépliée.
  static const double graphiqueCarte = 170;

  /// Un mois du calendrier des parties.
  static const double ligneCalendrier = 15;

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
