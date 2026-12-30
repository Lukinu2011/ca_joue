/// ============================================================================
/// historique_joueurs.dart — Éléments communs aux historiques sans équipes.
///
/// Contenu principal :
///  - EnteteHistorique : titre du panneau (Pomme, Ram's).
///  - couleurGain() : points gagnés en vert, ou en or pour cinq d'un coup.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';

Color couleurGain(BuildContext context, int points) => points >= 5
    ? AppColors.couleurOr(Theme.of(context).brightness)
    : AppColors.succes;

class EnteteHistorique extends StatelessWidget {
  const EnteteHistorique({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      color: theme.primaryColor,
      child: Text(
        context.l10n.historiquedelapartie,
        style: AppTypography.title.copyWith(
          color: theme.brightness == Brightness.dark
              ? AppColors.surAccent
              : theme.colorScheme.onPrimary,
        ),
      ),
    );
  }
}
