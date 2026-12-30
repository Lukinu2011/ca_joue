/// ============================================================================
/// classement.dart — Éléments de la fenêtre de fin de la Pomme.
///
/// Contenu principal :
///  - PastillePlace : médaille numérotée.
///  - Podium : trois premiers.
///  - LigneClassement : joueurs à partir de la 4e place.
///  - StatsPomme : tableau des points, pommes et totaux.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../l10n/l10n_ext.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../icone_pomme.dart';

class ResultatJoueur {
  final String nom;
  final int points;
  final int pommes;
  const ResultatJoueur(this.nom, this.points, this.pommes);
  int get net => points - pommes;
}

/// Or, argent, bronze.
const List<Color> couleursPodium = [
  AppColors.couronne,
  AppColors.podiumArgent,
  AppColors.podiumBronze,
];

class PastillePlace extends StatelessWidget {
  final int place;
  final double taille;

  const PastillePlace({super.key, required this.place, required this.taille});

  @override
  Widget build(BuildContext context) => Container(
    width: taille,
    height: taille,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: place <= 3 ? couleursPodium[place - 1] : AppColors.podiumAutre,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.surAccent, width: 1.5),
      boxShadow: const [BoxShadow(color: AppColors.ombreLegere, blurRadius: 3)],
    ),
    child: Text(
      '$place',
      style: AppTypography.bodyStrong.copyWith(
        color: place <= 2 ? AppColors.texteSurPodium : AppColors.surAccent,
        height: 1,
      ),
    ),
  );
}

class Podium extends StatelessWidget {
  final List<ResultatJoueur> classement;

  const Podium({super.key, required this.classement});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      // 2e à gauche, 1er au centre, 3e à droite
      for (final i in [1, 0, 2])
        if (i < classement.length) Expanded(child: _buildMarche(context, i)),
    ],
  );

  Widget _buildMarche(BuildContext context, int i) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (i == 0)
        const FaIcon(
          FontAwesomeIcons.crown,
          color: AppColors.couronne,
          size: AppIconSize.lg,
        ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          classement[i].nom,
          maxLines: 1,
          style: AppTypography.bodyStrong,
        ),
      ),
      Text(
        '${classement[i].net} ${context.l10n.pts}',
        style: AppTypography.caption,
      ),
      const SizedBox(height: AppSpacing.xs),
      _buildSocle(i),
    ],
  );

  Widget _buildSocle(int i) => Container(
    height: const [96.0, 72.0, 56.0][i],
    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: couleursPodium[i],
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.md),
      ),
    ),
    child: Text(
      '${i + 1}',
      style: AppTypography.menu.copyWith(color: AppColors.texteSurPodium),
    ),
  );
}

class LigneClassement extends StatelessWidget {
  final int place;
  final ResultatJoueur joueur;

  const LigneClassement({super.key, required this.place, required this.joueur});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
    child: Row(
      children: [
        PastillePlace(place: place, taille: 26),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            joueur.nom,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '${joueur.net} ${context.l10n.pts}',
          style: AppTypography.bodyStrong,
        ),
      ],
    ),
  );
}

class StatsPomme extends StatelessWidget {
  final List<ResultatJoueur> classement;
  final String objectif;
  final int actions;

  const StatsPomme({
    super.key,
    required this.classement,
    required this.objectif,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final points = classement.fold(0, (s, j) => s + j.points);
    final pommes = classement.fold(0, (s, j) => s + j.pommes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.statistiquesdelapartie,
          textAlign: TextAlign.center,
          style: AppTypography.subtitle,
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildTableau(context),
        const SizedBox(height: AppSpacing.sm),
        for (final texte in [
          '${l.objectif} : $objectif ${l.pts}',
          l.actionsjouees(actions),
          l.totalpointspommes(points, pommes),
        ])
          TextePomme(texte, textAlign: TextAlign.center),
      ],
    );
  }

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

  Widget _buildTableau(BuildContext context) {
    final l = context.l10n;
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.4),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          children: [
            _buildCellule(l.joueur, gras: true, debut: true),
            _buildCellule(l.points, gras: true),
            _buildCellule(symbolePomme, gras: true),
            _buildCellule(l.net, gras: true),
          ],
        ),
        for (final j in classement)
          TableRow(
            children: [
              _buildCellule(j.nom, debut: true),
              _buildCellule('${j.points}'),
              _buildCellule('${j.pommes}'),
              _buildCellule('${j.net}', gras: true),
            ],
          ),
      ],
    );
  }
}
