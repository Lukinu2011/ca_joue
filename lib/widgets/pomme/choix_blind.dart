/// ============================================================================
/// choix_blind.dart — Qui a pris la blind pendant le tour (Pomme).
///
/// Contenu principal :
///  - BoutonBlindPrise : ouvre le choix et rappelle la réponse.
///  - dialogueBlindPrise() : un joueur ou personne ; plusieurs joueurs avec la
///    variante où chacun a sa blind.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';

class BoutonBlindPrise extends StatelessWidget {
  final List<String>? noms; // vide : personne ; null : pas indiqué
  final VoidCallback? onPressed;

  const BoutonBlindPrise({
    super.key,
    required this.noms,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final texte = switch (noms) {
      null => l.quiaprisblind,
      [] => l.blindprisepersonne,
      final n => l.blindprisepar(n.join(', ')),
    };
    return OutlinedButton(
      onPressed: onPressed == null
          ? null
          : () {
              Sons.jouer(Son.blind);
              onPressed!();
            },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      child: Text(
        texte,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: noms == null ? AppTypography.body : AppTypography.bodyStrong,
      ),
    );
  }
}

/// Clés des joueurs choisis, ou null si la fenêtre est annulée.
Future<Set<String>?> dialogueBlindPrise(
  BuildContext context, {
  required List<({String cle, String nom})> joueurs,
  required Set<String>? choisis,
  required bool multiple,
}) => showDialog<Set<String>>(
  context: context,
  builder: (_) => _DialogueBlindPrise(
    joueurs: joueurs,
    choisis: choisis,
    multiple: multiple,
  ),
);

class _DialogueBlindPrise extends StatefulWidget {
  final List<({String cle, String nom})> joueurs;
  final Set<String>? choisis;
  final bool multiple;

  const _DialogueBlindPrise({
    required this.joueurs,
    required this.choisis,
    required this.multiple,
  });

  @override
  State<_DialogueBlindPrise> createState() => _DialogueBlindPriseState();
}

class _DialogueBlindPriseState extends State<_DialogueBlindPrise> {
  late final Set<String> _choisis = {...?widget.choisis};

  void _fermer(Set<String> choix) => Navigator.of(context).pop(choix);

  /// Un seul joueur possible : le toucher suffit.
  void _toucher(String cle) {
    Sons.jouer(Son.blind);
    if (!widget.multiple) return _fermer({cle});
    setState(() {
      if (!_choisis.remove(cle)) _choisis.add(cle);
    });
  }

  Widget _buildJoueur(({String cle, String nom}) joueur) {
    final choisi = _choisis.contains(joueur.cle);
    return ListTile(
      dense: true,
      selected: choisi,
      title: Text(
        joueur.nom,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.subtitle,
      ),
      trailing: widget.multiple
          ? Icon(choisi ? Icons.check_box : Icons.check_box_outline_blank)
          : choisi
          ? const Icon(Icons.check)
          : null,
      onTap: () => _toucher(joueur.cle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.quiaprisblind, style: AppTypography.title),
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final j in widget.joueurs) _buildJoueur(j),
            const Divider(),
            ListTile(
              dense: true,
              selected: widget.choisis?.isEmpty ?? false,
              leading: const Icon(Icons.block),
              title: Text(l.personne, style: AppTypography.subtitle),
              onTap: () {
                Sons.jouer(Son.blind);
                _fermer({});
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.annuler),
        ),
        if (widget.multiple)
          FilledButton(
            onPressed: _choisis.isEmpty ? null : () => _fermer(_choisis),
            child: Text(l.valider),
          ),
      ],
    );
  }
}
