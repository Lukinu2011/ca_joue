/// ============================================================================
/// carte_a_jouer.dart — Dessin d'une carte du jeu.
///
/// Contenu principal :
///  - FaceCarte : ce qui est dessiné sur une carte, sans fond ; s'adapte à la
///    place donnée. Lettre dans le coin (selon la langue) et figure, ou grand
///    symbole au milieu.
///  - CarteAJouer : petite carte entière, pour la décoration.
///
/// Images des figures : assets/cartes, dessinées par outils/dessin_cartes.py.
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../models/comptage_cartes.dart';
import '../models/couleur_carte.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import 'couleurs_cartes.dart';

class FaceCarte extends StatelessWidget {
  final Carte carte;

  const FaceCarte(this.carte, {super.key});

  /// Lettre ou chiffre, dans la langue de l'application.
  static String lettre(BuildContext context, Carte carte) => lettreCarte(
    carte.valeur,
    AffichageJeu.cartesAllemandes
        ? lettresAlemaniques
        : context.l10n.lettrescartes,
  );

  /// Seuls le cœur et le carreau romands sont écrits en rouge.
  Color get _couleurLettre =>
      !AffichageJeu.cartesAllemandes &&
          (carte.couleur == CouleurCarte.coeur ||
              carte.couleur == CouleurCarte.carreau)
      ? AppColors.carteRouge
      : AppColors.carteNoire;

  Widget _buildLettre(BuildContext context, double largeur) => Positioned(
    left: largeur * 0.06,
    top: largeur * 0.03,
    height: largeur * 0.36,
    child: FittedBox(
      child: Text(
        lettre(context, carte),
        textScaler: TextScaler.noScaling,
        style: AppTypography.score.copyWith(color: _couleurLettre),
      ),
    ),
  );

  /// Au milieu de la carte ; descend juste assez pour ne pas toucher la lettre
  /// quand la place est basse.
  Widget _buildSymbole(BoxConstraints place) {
    final finLettre = place.maxWidth * 0.36;
    final taille = min(place.maxWidth * 0.55, place.maxHeight - finLettre);
    return Positioned(
      left: (place.maxWidth - taille) / 2,
      top: max((place.maxHeight - taille) / 2, finLettre),
      child: SymboleCouleur(carte.couleur, taille: taille),
    );
  }

  Widget _buildFigure(String image, BoxConstraints place) {
    final haute =
        place.maxHeight / place.maxWidth >=
        AppSizes.carteEntiere.height / AppSizes.carteEntiere.width;
    return Positioned.fill(
      child: Image.asset(
        image,
        fit: BoxFit.fitWidth,
        // Posée en bas ; si la place manque, c'est le haut qui reste visible
        alignment: haute ? Alignment.bottomCenter : Alignment.topCenter,
        filterQuality: FilterQuality.medium,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = imageCarte(carte, allemandes: AffichageJeu.cartesAllemandes);
    return LayoutBuilder(
      builder: (context, place) => Stack(
        fit: StackFit.expand,
        children: [
          image == null ? _buildSymbole(place) : _buildFigure(image, place),
          _buildLettre(context, place.maxWidth),
        ],
      ),
    );
  }
}

class CarteAJouer extends StatelessWidget {
  final Carte carte;

  const CarteAJouer(this.carte, {super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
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
        child: FaceCarte(carte),
      ),
    ),
  );
}
