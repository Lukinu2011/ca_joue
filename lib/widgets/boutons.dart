/// ============================================================================
/// boutons.dart — Boutons réutilisables.
///
/// Contenu principal :
///  - Appui : rétrécit un peu dès que le doigt touche.
///  - BoutonMenu.build() : gros bouton de menu ; avec une icône, une ligne
///    pleine largeur (accueil), sinon un bouton centré (autres jeux).
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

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
  final IconData? icone;
  final VoidCallback onPressed;

  const BoutonMenu({
    super.key,
    required this.libelle,
    this.icone,
    required this.onPressed,
  });

  Widget _buildTexte(TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(libelle, maxLines: 1, style: style),
  );

  Widget _buildLigne(BuildContext context, IconData icone) {
    final couleurs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: AppSizes.pastilleMenu,
          height: AppSizes.pastilleMenu,
          decoration: BoxDecoration(
            color: couleurs.secondary,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(icone, color: couleurs.onSecondary, size: AppIconSize.lg),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _buildTexte(AppTypography.headline),
          ),
        ),
        Icon(Icons.chevron_right, color: couleurs.onSurfaceVariant),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final taille = MediaQuery.sizeOf(context);
    final icone = this.icone;
    return Appui(
      child: ElevatedButton(
        style: context.boutons.menu.merge(
          ElevatedButton.styleFrom(
            padding: icone == null
                ? null
                : const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            fixedSize: Size(taille.width * (icone == null ? 0.6 : 0.86),
                taille.height * (icone == null ? 0.1 : 0.09)),
          ),
        ),
        onPressed: onPressed,
        child: icone == null
            ? _buildTexte(AppTypography.menu)
            : _buildLigne(context, icone),
      ),
    );
  }
}
