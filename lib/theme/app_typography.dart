/// ============================================================================
/// app_typography.dart — Source unique de la typographie.
///
/// Contenu principal :
///  - AppTypography.police : police commune à toute l'application.
///  - `AppTypography.<role>` : styles par rôle (taille, graisse, interligne).
///  - AppTypography.textTheme : TextTheme Material construit depuis ces rôles.
///
/// Les grands textes sont resserrés, les petits un peu espacés.
///
/// Règle : aucune `fontSize` en dur ailleurs. Une couleur s'ajoute avec
/// `.copyWith(color: ...)`, sans toucher à la taille ni à la graisse.
/// ============================================================================
library;

import 'package:flutter/material.dart';

abstract final class AppTypography {
  /// Police de l'application (native Android ; repli système ailleurs tant que
  /// les fichiers ne sont pas déclarés dans pubspec.yaml).
  static const String police = 'Roboto';

  static TextStyle _style(double taille, FontWeight graisse, double hauteur) =>
      TextStyle(
        fontFamily: police,
        fontSize: taille,
        fontWeight: graisse,
        height: hauteur,
        letterSpacing: 0,
      );

  // Les constantes ci-dessous sont `const` pour rester utilisables partout.
  /// Titre de l'application (accueil).
  static const TextStyle display = TextStyle(
    fontFamily: police,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.8,
  );

  /// Gros boutons de menu.
  static const TextStyle menu = TextStyle(
    fontFamily: police,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.4,
  );

  /// Titre de barre d'application.
  static const TextStyle headline = TextStyle(
    fontFamily: police,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: -0.3,
  );

  /// Titre de section ou de dialogue.
  static const TextStyle title = TextStyle(
    fontFamily: police,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.2,
  );

  /// Titre de carte, nom d'équipe.
  static const TextStyle subtitle = TextStyle(
    fontFamily: police,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
  );

  /// Texte courant.
  static const TextStyle body = TextStyle(
    fontFamily: police,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: police,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.4,
    letterSpacing: 0,
  );

  /// Informations secondaires.
  static const TextStyle caption = TextStyle(
    fontFamily: police,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0.1,
  );
  static const TextStyle captionStrong = TextStyle(
    fontFamily: police,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.35,
    letterSpacing: 0.1,
  );

  /// Très petit libellé (sous une icône).
  static const TextStyle micro = TextStyle(
    fontFamily: police,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.2,
  );

  /// Libellé de bouton.
  static const TextStyle button = TextStyle(
    fontFamily: police,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0,
  );

  /// Boutons d'annonces.
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: police,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: 0,
  );

  /// Scores.
  static const TextStyle score = TextStyle(
    fontFamily: police,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.2,
  );

  static TextTheme get textTheme => TextTheme(
    displaySmall: display,
    headlineSmall: headline,
    titleLarge: headline,
    titleMedium: subtitle,
    titleSmall: bodyStrong,
    bodyLarge: _style(16, FontWeight.w400, 1.4),
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: button,
    labelMedium: captionStrong,
    labelSmall: micro,
  );
}
