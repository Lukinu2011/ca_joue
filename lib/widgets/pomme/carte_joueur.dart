/// ============================================================================
/// carte_joueur.dart — Carte d'un joueur pendant la Pomme.
///
/// Contenu principal :
///  - CarteJoueurPomme._buildProgression() : remplissage vers l'objectif.
///  - CarteJoueurPomme._buildNom() / _buildCompteurs() / _buildTotal()
///  - CarteJoueurPomme._buildBouton() : bouton « + » (point ou pomme).
/// ============================================================================
library;

import 'package:adaptive_text/adaptive_text.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../l10n/l10n_ext.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../jeu_equipes/ordre_atout.dart';
import 'classement.dart';

class CarteJoueurPomme extends StatelessWidget {
  final String nom;
  final int points;
  final int pommes;
  final double progression; // 0 à 1
  final int? place;
  final bool bloque; // objectif atteint
  final bool blind; // peut prendre la blind
  final VoidCallback onPoint;
  final VoidCallback onPomme;

  const CarteJoueurPomme({
    super.key,
    required this.nom,
    required this.points,
    required this.pommes,
    required this.progression,
    required this.place,
    required this.bloque,
    this.blind = false,
    required this.onPoint,
    required this.onPomme,
  });

  @override
  Widget build(BuildContext context) {
    final largeur = MediaQuery.sizeOf(context).width;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Stack(
        children: [
          Positioned.fill(child: _buildProgression(context)),
          if (place != null)
            Positioned(
              top: AppSpacing.xs,
              left: AppSpacing.xs,
              child: PastillePlace(place: place!, taille: 26),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: AppSpacing.sm),
              _buildNom(context, largeur),
              _buildCompteurs(context, largeur),
              _buildTotal(context),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgression(BuildContext context) {
    final couleur = Theme.of(
      context,
    ).extension<ThemeCouleurs>()!.couleurprogressioncustom!;
    return IgnorePointer(
      child: LinearPercentIndicator(
        lineHeight: double.infinity,
        padding: EdgeInsets.zero,
        fillColor: AppColors.transparent,
        backgroundColor: AppColors.transparent,
        progressColor: couleur.withAlpha(50),
        percent: progression,
        animateFromLastPercent: true,
        animation: true,
        animationDuration: 600,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Widget _buildNom(BuildContext context, double largeur) => SizedBox(
    width: largeur * 0.23,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdaptiveText(
          nom,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.title,
          maxScaleReduction: 10,
        ),
        if (blind)
          PuceAtout(
            nom: context.l10n.blind,
            message: context.l10n.peutprendreblind(nom),
          ),
      ],
    ),
  );

  Widget _buildCompteurs(BuildContext context, double largeur) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildBouton(
        context,
        largeur,
        icone: const Icon(
          Icons.add_circle_outline,
          size: AppIconSize.md,
          color: AppColors.succes,
        ),
        libelle: context.l10n.point,
        valeur: points,
        onTap: onPoint,
      ),
      const SizedBox(height: AppSpacing.xs),
      _buildBouton(
        context,
        largeur,
        icone: const FaIcon(
          FontAwesomeIcons.appleWhole,
          size: AppIconSize.md,
          color: AppColors.danger,
        ),
        libelle: context.l10n.pomme,
        valeur: pommes,
        onTap: onPomme,
      ),
    ],
  );

  Widget _buildBouton(
    BuildContext context,
    double largeur, {
    required Widget icone,
    required String libelle,
    required int valeur,
    required VoidCallback onTap,
  }) => Row(
    children: [
      Material(
        shape: const StadiumBorder(),
        color: AppColors.voile,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: bloque ? null : onTap,
          child: SizedBox(
            width: largeur * 0.35,
            height: 36,
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.sm),
                icone,
                const SizedBox(width: AppSpacing.sm),
                Text(libelle, style: AppTypography.subtitle),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text('$valeur', style: AppTypography.body),
    ],
  );

  Widget _buildTotal(BuildContext context) => Text(
    '${points - pommes} ${context.l10n.pts}',
    style: AppTypography.headline,
  );
}
