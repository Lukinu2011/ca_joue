/// ============================================================================
/// choix_variante.dart — Variante d'un jeu : choix et rappel.
///
/// Contenu principal :
///  - ChoixVariante : sélecteur et bouton des règles (pages de préparation).
///  - EtiquetteVariante : calculée ou suivie par l'app, ou à appliquer soi-même.
///  - dialogueVariante() : règle d'une variante.
///  - RappelVariante : nom et bouton des règles (partie, chargement,
///    statistiques).
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/variante.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import 'etiquette.dart';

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
    itemHeight: null, // selon le contenu : nom et étiquette
    items: [
      for (final v in Variante.pour(mode))
        DropdownMenuItem(
          value: v,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.titre(context.l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                EtiquetteVariante(v),
              ],
            ),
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
        Row(
          children: [
            Expanded(child: _buildListe(context)),
            IconButton(
              onPressed: () => dialogueVariante(context, valeur),
              tooltip: l.regledelavariante,
              icon: const Icon(Icons.info_outline, size: AppIconSize.lg),
            ),
          ],
        ),
      ],
    );
  }
}

/// Dit si l'app s'occupe de la variante. Rien pour la version classique.
class EtiquetteVariante extends StatelessWidget {
  final Variante variante;

  const EtiquetteVariante(this.variante, {super.key});

  @override
  Widget build(BuildContext context) {
    if (variante == Variante.classique) return const SizedBox.shrink();
    final l = context.l10n;
    return Etiquette(
      variante.comptee
          ? l.variantecomptee
          : variante.suitBlind
          ? l.variantesuivie
          : l.variantenoncomptee,
      active: variante.comptee || variante.suitBlind,
    );
  }
}

Future<void> dialogueVariante(BuildContext context, Variante variante) =>
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(variante.titre(ctx.l10n)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EtiquetteVariante(variante),
              const SizedBox(height: AppSpacing.md),
              Text(variante.texte(ctx.l10n), style: AppTypography.body),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.l10n.fermer),
          ),
        ],
      ),
    );

/// Nom et bouton des règles. Rien à l'écran pour la version classique.
class RappelVariante extends StatelessWidget {
  final Variante variante;

  const RappelVariante(this.variante, {super.key});

  @override
  Widget build(BuildContext context) => variante == Variante.classique
      ? const SizedBox.shrink()
      : Tooltip(
          message: context.l10n.regledelavariante,
          child: InkWell(
            onTap: () => dialogueVariante(context, variante),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      variante.titre(context.l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(Icons.info_outline, size: AppIconSize.sm),
                ],
              ),
            ),
          ),
        );
}
