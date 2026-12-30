/// ============================================================================
/// carte_joueur_rams.dart — Un joueur de Ram's et ses plis du tour.
///
/// Contenu principal :
///  - CarteJoueurRams : place, nom, score, progression, saisie.
///  - ChoixPlis : « Passe », ou de 0 à 5 plis.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/rams.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../pomme/classement.dart';

class CarteJoueurRams extends StatelessWidget {
  final String nom;
  final int score;
  final int rams;
  final double progression; // 0 à 1
  final int? place; // null : pas encore de tour
  final Widget saisie;

  const CarteJoueurRams({
    super.key,
    required this.nom,
    required this.score,
    required this.rams,
    required this.progression,
    required this.place,
    required this.saisie,
  });

  Widget _buildEntete(BuildContext context) => Row(
    children: [
      if (place != null) ...[
        PastillePlace(place: place!, taille: 26),
        const SizedBox(width: AppSpacing.sm),
      ],
      Expanded(
        child: Text(
          nom,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.title,
        ),
      ),
      if (rams > 0) ...[
        Text(context.l10n.nombrerams(rams), style: AppTypography.caption),
        const SizedBox(width: AppSpacing.md),
      ],
      Text('$score ${context.l10n.pts}', style: AppTypography.headline),
    ],
  );

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              _buildEntete(context),
              const SizedBox(height: AppSpacing.sm),
              saisie,
            ],
          ),
        ),
        LinearProgressIndicator(
          value: progression,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ],
    ),
  );
}

class ChoixPlis extends StatelessWidget {
  final bool choisi; // false : rien d'indiqué pour ce tour
  final int? plis; // null : passe
  final int maximum; // plis encore libres, les siens compris
  final ValueChanged<int?> onChoix;

  const ChoixPlis({
    super.key,
    required this.choisi,
    required this.plis,
    required this.maximum,
    required this.onChoix,
  });

  Widget _buildCase(BuildContext context, int? valeur) {
    final couleurs = Theme.of(context).colorScheme;
    final actif = choisi && plis == valeur;
    final possible = valeur == null || valeur <= maximum;
    final fond = actif ? couleurs.primary : couleurs.surfaceContainerHighest;
    final texte = actif ? couleurs.onPrimary : couleurs.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: actif,
      enabled: possible,
      child: Material(
        color: possible ? fond : fond.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: possible ? () => onChoix(valeur) : null,
          child: SizedBox(
            height: AppSizes.boutonCouleur,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  valeur == null ? context.l10n.passe : '$valeur',
                  style: AppTypography.subtitle.copyWith(
                    color: possible ? texte : texte.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 2, child: _buildCase(context, null)),
      for (var n = 0; n <= ScoresRams.plisParTour; n++) ...[
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: _buildCase(context, n)),
      ],
    ],
  );
}
