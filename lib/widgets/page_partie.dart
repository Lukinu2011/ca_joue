/// ============================================================================
/// page_partie.dart — Cadre commun des écrans de jeu : on n'en sort pas par
/// erreur.
///
/// Contenu principal :
///  - PagePartie : glisser depuis le bord ou le bouton retour du téléphone ne
///    quitte pas la partie ; seul le menu « ☰ » le fait. Le retour ferme
///    l'historique, ou ce que [onRetour] ferme.
/// ============================================================================
library;

import 'package:flutter/material.dart';

class PagePartie extends StatelessWidget {
  final GlobalKey<ScaffoldState> cleScaffold;
  final VoidCallback? onRetour; // historique fermé
  final Widget child;

  const PagePartie({
    super.key,
    required this.cleScaffold,
    this.onRetour,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (parti, _) {
      if (parti) return;
      final page = cleScaffold.currentState;
      page != null && page.isDrawerOpen ? page.closeDrawer() : onRetour?.call();
    },
    child: child,
  );
}
