/// ============================================================================
/// Page_Graphique.dart — Graphique des points d'une partie.
///
/// Contenu principal :
///  - Page_Graphique.ouvrir() : depuis une partie en cours ou terminée.
///  - build() : le graphique, ou un message s'il n'y a pas encore de points.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/courbe_points.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import '../widgets/barre_app.dart';
import '../widgets/graphique_points.dart';

class Page_Graphique extends StatelessWidget {
  final CourbePoints courbe;

  const Page_Graphique({super.key, required this.courbe});

  static Future<void> ouvrir(BuildContext context, CourbePoints courbe) {
    Sons.jouer(Son.graphique);
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => Page_Graphique(courbe: courbe)),
    );
  }

  Widget _buildVide(BuildContext context) => Center(
    child: Text(context.l10n.aucunpointenregistre, style: AppTypography.body),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(context.l10n.graphiquedespoints),
    body: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: courbe.vide
            ? _buildVide(context)
            : GraphiquePoints(courbe: courbe),
      ),
    ),
  );
}
