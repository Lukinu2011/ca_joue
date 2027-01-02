/// ============================================================================
/// boutons.dart — Boutons réutilisables.
///
/// Contenu principal :
///  - Appui : rétrécit un peu dès que le doigt touche.
///  - BoutonMenu : ligne d'un menu (accueil, autres jeux), avec son icône.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';

class Appui extends StatefulWidget {
  final Widget child;

  const Appui({super.key, required this.child});

  @override
  State<Appui> createState() => _AppuiState();
}

class _AppuiState extends State<Appui> {
  bool _appuye = false;

  void _changer(bool valeur) {
    if (_appuye != valeur) setState(() => _appuye = valeur);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _changer(true),
    onPointerUp: (_) => _changer(false),
    onPointerCancel: (_) => _changer(false),
    child: AnimatedScale(
      // Animations réduites : l'encre du bouton suffit
      scale: _appuye && !MediaQuery.disableAnimationsOf(context) ? 0.97 : 1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

class BoutonMenu extends StatelessWidget {
  final String libelle;
  final IconData icone;
  final bool fleche; // ouvre une page
  final VoidCallback onPressed;

  const BoutonMenu({
    super.key,
    required this.libelle,
    required this.icone,
    this.fleche = true,
    required this.onPressed,
  });

  Widget _buildPastille(ColorScheme couleurs) => Container(
    width: AppSizes.pastilleMenu,
    height: AppSizes.pastilleMenu,
    decoration: BoxDecoration(
      color: couleurs.secondary,
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    child: Icon(icone, color: couleurs.onSecondary, size: AppIconSize.lg),
  );

  Widget _buildTexte() => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(libelle, maxLines: 1, style: AppTypography.headline),
  );

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final taille = MediaQuery.sizeOf(context);
    return Appui(
      child: ElevatedButton(
        style: context.boutons.menu.merge(
          ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            fixedSize: Size(taille.width * 0.86, taille.height * 0.09),
          ),
        ),
        onPressed: () {
          Sons.jouer(Son.menuAccueil);
          onPressed();
        },
        child: Row(
          children: [
            _buildPastille(couleurs),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: _buildTexte()),
            if (fleche)
              Icon(Icons.chevron_right, color: couleurs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
