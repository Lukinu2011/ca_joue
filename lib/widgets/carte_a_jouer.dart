/// ============================================================================
/// carte_a_jouer.dart — Une carte du jeu, entière, pour la décoration.
///
/// Contenu principal :
///  - CarteAJouer.build() : figure en image, ou lettre et symbole ; cartes
///    romandes ou allemandes selon le réglage.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../models/comptage_cartes.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import 'couleurs_cartes.dart';

class CarteAJouer extends StatelessWidget {
  final Carte carte;

  const CarteAJouer(this.carte, {super.key});

  /// Réduit pour tenir dans la carte.
  Widget _buildDessin(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xxs),
    child: FittedBox(
      child: Column(
        children: [
          Text(
            lettreCarte(
              carte.valeur,
              AffichageJeu.cartesAllemandes
                  ? lettresAlemaniques
                  : context.l10n.lettrescartes,
            ),
            style: AppTypography.score.copyWith(color: AppColors.carteNoire),
          ),
          SymboleCouleur(carte.couleur, taille: AppIconSize.lg),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final image = imageCarte(carte, allemandes: AffichageJeu.cartesAllemandes);
    return ExcludeSemantics(
      child: Material(
        color: AppColors.blanc,
        elevation: AppElevation.basse,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          side: const BorderSide(color: AppColors.bordureNeutre),
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox.fromSize(
          size: AppSizes.carteEntiere,
          child: image == null
              ? _buildDessin(context)
              : Image.asset(
                  image,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                ),
        ),
      ),
    );
  }
}
