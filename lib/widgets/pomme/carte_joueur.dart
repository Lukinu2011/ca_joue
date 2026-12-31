/// ============================================================================
/// carte_joueur.dart — Carte d'un joueur pendant la Pomme.
///
/// Contenu principal :
///  - CarteJoueurPomme._buildProgression() : remplissage vers l'objectif.
///  - CarteJoueurPomme._buildPins() : pins sous le nom.
///  - CarteJoueurPomme._buildNom() / _buildCompteurs() / _buildTotal()
///  - CarteJoueurPomme._buildBouton() : bouton « + » (point ou pomme).
/// ============================================================================
library;

import 'package:adaptive_text/adaptive_text.dart';
import 'package:flutter/material.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../carte_progression.dart';
import '../icone_pomme.dart';
import '../jeu_equipes/ordre_atout.dart';
import '../pins_joueur.dart';
import '../points_en_barres.dart';
import 'classement.dart';

class CarteJoueurPomme extends StatelessWidget {
  final String? id; // pins à afficher
  final String nom;
  final int points;
  final int pommes;
  final double progression; // 0 à 1
  final Progression modeProgression;
  final bool barres; // points en barres, sans le total
  final int? place;
  final bool bloque; // objectif atteint
  final bool blind; // peut prendre la blind
  final VoidCallback onPoint;
  final VoidCallback onPomme;

  const CarteJoueurPomme({
    super.key,
    this.id,
    required this.nom,
    required this.points,
    required this.pommes,
    required this.progression,
    this.modeProgression = Progression.fond,
    this.barres = false,
    required this.place,
    required this.bloque,
    this.blind = false,
    required this.onPoint,
    required this.onPomme,
  });

  @override
  Widget build(BuildContext context) {
    return CarteProgression(
      mode: modeProgression,
      valeur: progression,
      child: barres ? _buildEnBarres(context) : _buildEnChiffres(context),
    );
  }

  Widget _buildPins() =>
      PinsJoueur(id: id, mode: 'pomme', taille: AppIconSize.md);

  Widget _buildEnBarres(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (place != null) ...[
              PastillePlace(place: place!, taille: 26),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title,
                  ),
                  _buildPins(),
                ],
              ),
            ),
            if (blind) _buildPuceBlind(context),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            _buildBoutonRond(context.l10n.point, _iconePoint, onPoint),
            const SizedBox(width: AppSpacing.sm),
            _buildBoutonRond(
              nomPomme(context.l10n),
              const IconePomme(),
              onPomme,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: PointsEnBarres(
                points: points,
                pommes: pommes,
                annules: pommes,
              )),
          ],
        ),
      ],
    ),
  );

  static Widget get _iconePoint => Icon(
    Icons.add_circle_outline,
    size: AppIconSize.md,
    color: AppColors.succes,
  );

  /// Affichage barres : seulement l'icône.
  Widget _buildBoutonRond(String nom, Widget icone, VoidCallback onTap) =>
      IconButton(
        onPressed: bloque ? null : onTap,
        tooltip: nom,
        style: IconButton.styleFrom(backgroundColor: AppColors.voile),
        icon: icone,
      );

  Widget _buildPuceBlind(BuildContext context) => PuceAtout(
    nom: context.l10n.blind,
    message: context.l10n.peutprendreblind(nom),
  );

  Widget _buildEnChiffres(BuildContext context) {
    final largeur = MediaQuery.sizeOf(context).width;
    // Toute la hauteur de la ligne, pour centrer
    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.center,
        children: [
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
        _buildPins(),
        if (blind) _buildPuceBlind(context),
      ],
    ),
  );

  Widget _buildCompteurs(BuildContext context, double largeur) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildCompteur(_buildBoutonPoint(context), largeur, points),
      const SizedBox(height: AppSpacing.xs),
      _buildCompteur(_buildBoutonPomme(context), largeur, pommes),
    ],
  );

  Widget _buildCompteur(Widget bouton, double largeur, int valeur) => Row(
    children: [
      SizedBox(width: largeur * 0.35, child: bouton),
      const SizedBox(width: AppSpacing.sm),
      Text('$valeur', style: AppTypography.body),
    ],
  );

  Widget _buildBoutonPoint(BuildContext context) => _buildBouton(
    onTap: onPoint,
    children: [
      _iconePoint,
      const SizedBox(width: AppSpacing.sm),
      Text(context.l10n.point, style: AppTypography.subtitle),
    ],
  );

  Widget _buildBoutonPomme(BuildContext context) => _buildBouton(
    onTap: onPomme,
    children: [
      const IconePomme(),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: Text(
          nomPomme(context.l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.subtitle,
        ),
      ),
    ],
  );

  Widget _buildBouton({
    required VoidCallback onTap,
    required List<Widget> children,
  }) => Material(
    shape: const StadiumBorder(),
    color: AppColors.voile,
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: bloque ? null : onTap,
      child: SizedBox(
        height: 36,
        child: Row(
          children: [const SizedBox(width: AppSpacing.sm), ...children],
        ),
      ),
    ),
  );

  Widget _buildTotal(BuildContext context) => Text(
    '${points - pommes} ${context.l10n.pts}',
    style: AppTypography.headline,
  );
}
