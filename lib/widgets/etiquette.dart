/// ============================================================================
/// etiquette.dart — Petit texte encadré, à côté d'un titre.
///
/// Contenu principal :
///  - Etiquette : texte sur fond du thème (« Points ×2 », variantes…).
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';

class Etiquette extends StatelessWidget {
  final String texte;

  /// true : couleur principale ; false : discret.
  final bool active;

  const Etiquette(this.texte, {super.key, this.active = true});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: active
            ? couleurs.primaryContainer
            : couleurs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        texte,
        style: AppTypography.captionStrong.copyWith(
          color: active
              ? couleurs.onPrimaryContainer
              : couleurs.onSurfaceVariant,
        ),
      ),
    );
  }
}
