/// ============================================================================
/// choix_joueur.dart — Désigner un joueur : qui annonce, qui fait le dernier pli.
///
/// Contenu principal :
///  - ReponseJoueur : joueur choisi, ou question passée.
///  - ListeJoueursAChoisir : boutons des joueurs, et « Passer » si facultatif.
///  - dialogueChoixJoueur() : la même liste dans une fenêtre.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';

/// [id] null : question passée.
typedef ReponseJoueur = ({String? id});

class ListeJoueursAChoisir extends StatelessWidget {
  final String titre;
  final List<Map<String, String>> joueurs;
  final bool obligatoire;
  final ValueChanged<ReponseJoueur> onChoix;

  const ListeJoueursAChoisir({
    super.key,
    required this.titre,
    required this.joueurs,
    required this.obligatoire,
    required this.onChoix,
  });

  Widget _buildJoueur(Map<String, String> joueur) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: FilledButton.tonal(
      onPressed: () => onChoix((id: joueur['id'])),
      child: Text(
        joueur['nom'] ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.button,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(titre, textAlign: TextAlign.center, style: AppTypography.title),
        const SizedBox(height: AppSpacing.md),
        for (final j in joueurs) _buildJoueur(j),
        if (!obligatoire)
          TextButton(
            onPressed: () => onChoix((id: null)),
            child: Text(context.l10n.passer),
          ),
      ],
    ),
  );
}

/// null : fenêtre fermée sans répondre.
Future<ReponseJoueur?> dialogueChoixJoueur(
  BuildContext context, {
  required String titre,
  required List<Map<String, String>> joueurs,
  required bool obligatoire,
}) => showDialog<ReponseJoueur>(
  context: context,
  builder: (ctx) => AlertDialog(
    content: SizedBox(
      width: double.maxFinite,
      child: ListeJoueursAChoisir(
        titre: titre,
        joueurs: joueurs,
        obligatoire: obligatoire,
        onChoix: (r) => Navigator.of(ctx).pop(r),
      ),
    ),
  ),
);
