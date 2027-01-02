/// ============================================================================
/// messages.dart — Messages temporaires (SnackBar).
///
/// Contenu principal :
///  - afficherSucces() : confirmation sur fond vert.
///  - afficherErreur() : erreur sur fond rouge, avec un son.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';

void afficherSucces(BuildContext context, String texte) =>
    _afficher(context, texte, AppColors.succes);

void afficherErreur(BuildContext context, String texte) {
  Sons.jouer(Son.erreur);
  _afficher(context, texte, AppColors.danger);
}

void _afficher(BuildContext context, String texte, Color fond) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        texte,
        style: AppTypography.bodyStrong.copyWith(color: AppColors.surAccent),
      ),
      backgroundColor: fond,
      duration: const Duration(seconds: 2),
    ),
  );
}
