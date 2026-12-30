/// ============================================================================
/// historique_rams.dart — Tours et statistiques d'une partie de Ram's.
///
/// Contenu principal :
///  - PanneauHistoriqueRams : les tours, dans le panneau latéral.
///  - StatsRams : tableau de la fenêtre de fin.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/rams.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../etiquette.dart';
import '../historique_joueurs.dart';
import '../icone_pomme.dart';
import '../jeu_equipes/ordre_atout.dart';

class PanneauHistoriqueRams extends StatelessWidget {
  final List<String> noms;
  final List<TourRams> tours;
  final int penalite;

  const PanneauHistoriqueRams({
    super.key,
    required this.noms,
    required this.tours,
    required this.penalite,
  });

  Widget _buildLigne(BuildContext context, int joueur, TourRams tour) {
    final l = context.l10n;
    final (texte, couleur) = switch (tour.plis[joueur]) {
      null => (l.passe, AppColors.discret),
      0 => ('$symbolePomme ${-penalite} ${l.pts}', AppColors.danger),
      final plis => (
        '${plis == ScoresRams.plisParTour ? '$symboleOiseau ' : ''}+$plis ${l.pts}',
        couleurGain(context, plis),
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              noms[joueur],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body,
            ),
          ),
          if (tour.blind == joueur) ...[
            Etiquette(l.blindprise),
            const SizedBox(width: AppSpacing.sm),
          ],
          TextePomme(
            texte,
            style: AppTypography.bodyStrong.copyWith(color: couleur),
          ),
        ],
      ),
    );
  }

  /// Qui avait le plot, et la blind en premier (mêmes couleurs qu'en partie).
  Widget _buildRoles(BuildContext context, TourRams tour) {
    final l = context.l10n;
    final avecBlind = noms.length < ScoresRams.joueursSansBlind;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          if (tour.plot case final plot?)
            PuceAtout(
              nom: '${l.carteduplot} : ${noms[plot]}',
              message: l.carteduplotaide(noms[plot]),
              plot: true,
            ),
          if (tour.premier case final premier? when avecBlind)
            PuceAtout(
              nom: '${l.blindenpremier} : ${noms[premier]}',
              message: l.blindenpremieraide(noms[premier]),
            ),
        ],
      ),
    );
  }

  Widget _buildTour(BuildContext context, int i) => Card(
    margin: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    elevation: AppElevation.basse,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${context.l10n.tourn}${i + 1}', style: AppTypography.subtitle),
          _buildRoles(context, tours[i]),
          for (var j = 0; j < noms.length; j++)
            _buildLigne(context, j, tours[i]),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Drawer(
    width: MediaQuery.sizeOf(context).width * 0.9,
    child: SafeArea(
      child: Column(
        children: [
          const EnteteHistorique(),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: tours.isEmpty
                ? Center(child: Text(context.l10n.aucunpointenregistre))
                : ListView.builder(
                    itemCount: tours.length,
                    itemBuilder: _buildTour,
                  ),
          ),
        ],
      ),
    ),
  );
}

class StatsRams extends StatelessWidget {
  final List<String> noms;
  final ScoresRams scores;
  final int objectif;

  const StatsRams({
    super.key,
    required this.noms,
    required this.scores,
    required this.objectif,
  });

  Widget _buildCellule(String texte, {bool gras = false, bool debut = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: TextePomme(
          texte,
          textAlign: debut ? TextAlign.start : TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gras ? AppTypography.captionStrong : AppTypography.caption,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.statistiquesdelapartie,
          textAlign: TextAlign.center,
          style: AppTypography.subtitle,
        ),
        const SizedBox(height: AppSpacing.sm),
        Table(
          columnWidths: const {0: FlexColumnWidth(1.6)},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                _buildCellule(l.joueur, gras: true, debut: true),
                for (final titre in [
                  l.plis,
                  symboleOiseau,
                  symbolePomme,
                  l.passes,
                  l.blind,
                  l.points,
                ])
                  // Rétrécit au lieu d'être coupé
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _buildCellule(titre, gras: true),
                  ),
              ],
            ),
            for (final j in scores.classement)
              TableRow(
                children: [
                  _buildCellule(noms[j], debut: true),
                  _buildCellule('${scores.plis(j)}'),
                  _buildCellule('${scores.oiseaux(j)}'),
                  _buildCellule('${scores.pommes(j)}'),
                  _buildCellule('${scores.passes(j)}'),
                  _buildCellule('${scores.blinds(j)}'),
                  _buildCellule('${scores.score(j)}', gras: true),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final texte in [
          '${l.objectif} : $objectif ${l.pts}',
          l.toursjoues(scores.tours.length),
        ])
          Text(texte, textAlign: TextAlign.center),
      ],
    );
  }
}
