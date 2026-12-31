/// ============================================================================
/// points_en_barres.dart — Points d'un joueur sans chiffres (Pomme, Ram's).
///
/// Contenu principal :
///  - PointsEnBarres : une barre par point à gauche, une icône par pomme à
///    droite (une tarte, ou un paquet de chips, pour dix ;
///    cinq au Ram's) ; le total n'est pas montré. Les points annulés par les
///    pommes peuvent être en rouge (réglage).
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../theme/app_dimensions.dart';
import 'icone_pomme.dart';
import 'jeu_equipes/score.dart';

class PointsEnBarres extends StatelessWidget {
  final int points; // gagnés, sans enlever les pommes
  final int pommes;
  final int annules; // points perdus à cause des pommes
  final int pommesParLot; // remplacées par une tarte ou un paquet de chips

  const PointsEnBarres({
    super.key,
    required this.points,
    required this.pommes,
    required this.annules,
    this.pommesParLot = 10,
  });

  int get _lots => AffichageJeu.tartesEtChips ? pommes ~/ pommesParLot : 0;

  static double get _hauteur => AppIconSize.lg;

  /// Un groupe par cinq points, pour passer à la ligne s'il y en a beaucoup.
  Widget _buildPoints(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      // Les derniers points sont les premiers annulés
      for (var reste = points; reste > 0; reste -= 5)
        CustomPaint(
          size: Size(_hauteur, _hauteur),
          painter: PeintreBarres(
            reste < 5 ? reste : 5,
            _hauteur,
            Theme.of(context).colorScheme.onSurface,
            annules: AffichageJeu.barresAnnulees
                ? max(0, annules - max(0, reste - 5))
                : 0,
            couleurAnnules: couleurPommes(context),
          ),
        ),
    ],
  );

  Widget _buildPommes() => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (var i = 0; i < _lots; i++)
        IconeLot(taille: _hauteur),
      for (var i = 0; i < pommes - _lots * pommesParLot; i++) const IconePomme(),
    ],
  );

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '$points ${context.l10n.points}, $pommes ${nomPomme(context.l10n)}',
    excludeSemantics: true,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: _hauteur),
      child: Row(
        children: [
          Expanded(flex: 3, child: _buildPoints(context)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: _buildPommes()),
        ],
      ),
    ),
  );
}
