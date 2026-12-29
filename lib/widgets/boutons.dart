/// ============================================================================
/// boutons.dart — Boutons réutilisables.
///
/// Contenu principal :
///  - BoutonMenu.build() : gros bouton de menu (accueil, autres jeux).
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

class BoutonMenu extends StatelessWidget {
  final String libelle;
  final VoidCallback onPressed;

  const BoutonMenu({super.key, required this.libelle, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final taille = MediaQuery.sizeOf(context);
    return ElevatedButton(
      style: context.boutons.menu.merge(
        ElevatedButton.styleFrom(
          fixedSize: Size(taille.width * 0.6, taille.height * 0.1),
        ),
      ),
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(libelle, maxLines: 1, style: AppTypography.menu),
      ),
    );
  }
}
