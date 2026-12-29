/// ============================================================================
/// choix_variante.dart — Variante d'un jeu : choix et rappel.
///
/// Contenu principal :
///  - ChoixVariante : sélecteur et explication (pages de préparation).
///  - RappelVariante : nom de la variante, pendant la partie.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/variante.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';

class ChoixVariante extends StatelessWidget {
  final String mode; // 'jass' | 'mise' | 'pomme'
  final Variante valeur;
  final ValueChanged<Variante> onChoix;

  const ChoixVariante({
    super.key,
    required this.mode,
    required this.valeur,
    required this.onChoix,
  });

  Widget _buildListe(BuildContext context) => DropdownButton<Variante>(
    value: valeur,
    isExpanded: true,
    items: [
      for (final v in Variante.pour(mode))
        DropdownMenuItem(
          value: v,
          child: Text(
            v.titre(context.l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onChanged: (v) {
      if (v != null) onChoix(v);
    },
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.variante,
          textAlign: TextAlign.center,
          style: AppTypography.body,
        ),
        _buildListe(context),
        const SizedBox(height: AppSpacing.xs),
        Text(valeur.texte(l), style: AppTypography.caption),
        if (valeur != Variante.classique) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            valeur.comptee ? l.variantecomptee : l.variantenoncomptee,
            style: AppTypography.captionStrong,
          ),
        ],
      ],
    );
  }
}

/// Rien à l'écran pour la version classique.
class RappelVariante extends StatelessWidget {
  final Variante variante;

  const RappelVariante(this.variante, {super.key});

  @override
  Widget build(BuildContext context) => variante == Variante.classique
      ? const SizedBox.shrink()
      : Text(
          variante.titre(context.l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption,
        );
}
