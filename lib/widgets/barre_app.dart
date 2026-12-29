/// ============================================================================
/// barre_app.dart — Barre d'application commune à toutes les pages.
///
/// Contenu principal :
///  - BarreApp.build() : titre réduit si nécessaire + actions.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';

class BarreApp extends StatelessWidget implements PreferredSizeWidget {
  final String titre;
  final List<Widget>? actions;
  final bool retourAuto;

  const BarreApp(this.titre, {super.key, this.actions, this.retourAuto = true});

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.appBar);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: AppSizes.appBar,
    automaticallyImplyLeading: retourAuto,
    title: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(titre, style: AppTypography.headline, maxLines: 1),
    ),
    actions: actions,
  );
}
