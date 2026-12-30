/// ============================================================================
/// carte_progression.dart — Carte d'un joueur et son avancée (Pomme, Ram's).
///
/// Contenu principal :
///  - CarteProgression : avancée en barre fine, en fond de carte, ou cachée.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../models/affichage_jeu.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';

class CarteProgression extends StatelessWidget {
  final Progression mode;
  final double valeur; // 0 à 1
  final Widget child;

  const CarteProgression({
    super.key,
    required this.mode,
    required this.valeur,
    required this.child,
  });

  static const Duration _duree = Duration(milliseconds: 600);

  Widget _buildFond(BuildContext context) {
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
        percent: valeur,
        animateFromLastPercent: true,
        animation: true,
        animationDuration: _duree.inMilliseconds,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  /// Glisse de l'ancienne avancée à la nouvelle.
  Widget _buildBarre(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: valeur),
    duration: _duree,
    curve: Curves.easeOutCubic,
    builder: (context, avancee, _) => LinearProgressIndicator(
      value: avancee,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
  );

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Stack(
      children: [
        if (mode == Progression.fond)
          Positioned.fill(child: _buildFond(context)),
        child,
        if (mode == Progression.barre)
          Positioned(left: 0, right: 0, bottom: 0, child: _buildBarre(context)),
      ],
    ),
  );
}
