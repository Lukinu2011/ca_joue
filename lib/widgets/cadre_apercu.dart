/// ============================================================================
/// cadre_apercu.dart — Fenêtre d'aperçu d'une partie sauvegardée.
///
/// Contenu principal :
///  - CadreApercu : titre, contenu qui défile et bouton « Fermer ».
///
/// Contenus : jeu_equipes/apercu_partie.dart et pomme/apercu_pomme.dart.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/variante.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import 'choix_variante.dart';

class CadreApercu extends StatelessWidget {
  final Map<String, dynamic> data; // partie telle qu'elle est sauvegardée
  final Widget child;

  const CadreApercu({super.key, required this.data, required this.child});

  @override
  Widget build(BuildContext context) {
    final nom = (data['nompartie'] ?? '').toString();
    return AlertDialog(
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      titlePadding: const EdgeInsets.all(AppSpacing.lg),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      actionsPadding: const EdgeInsets.all(AppSpacing.sm),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nom.isEmpty ? context.l10n.nouvellepartie : nom,
            style: AppTypography.title,
          ),
          RappelVariante(Variante.parNom(data['variante'])),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: child,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.fermer),
        ),
      ],
    );
  }
}
