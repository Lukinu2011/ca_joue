/// ============================================================================
/// fin_partie.dart — Contenu de la fenêtre de fin de partie Jass / Mise.
///
/// Contenu principal :
///  - CarteEquipeFin : équipe, joueurs, score, couronne du gagnant.
///  - LigneStat : valeur 1 | libellé | valeur 2.
///  - StatsPartie : tableau des statistiques de la partie.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/annonces.dart';
import '../../models/entree_point.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';

class CarteEquipeFin extends StatelessWidget {
  final String nom;
  final List<String> joueurs;
  final int score;
  final bool gagnante;

  const CarteEquipeFin({
    super.key,
    required this.nom,
    required this.joueurs,
    required this.score,
    required this.gagnante,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: gagnante ? 0 : AppSpacing.md),
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        _buildCarte(context),
        if (gagnante) const Positioned(top: 0, child: _Couronne()),
      ],
    ),
  );

  Widget _buildCarte(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14), // place pour la couronne
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: couleurs.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: gagnante ? AppColors.succes : couleurs.outline,
          width: gagnante ? 3 : 1,
        ),
        boxShadow: gagnante
            ? const [
                BoxShadow(
                  color: AppColors.ombreMoyenne,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            nom,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.subtitle,
          ),
          const Divider(height: 14),
          if (joueurs.isEmpty)
            const Text('—')
          else
            for (final j in joueurs)
              Text(j, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.sm),
          Text('$score ${context.l10n.pts}', style: AppTypography.subtitle),
        ],
      ),
    );
  }
}

class _Couronne extends StatelessWidget {
  const _Couronne();

  @override
  Widget build(BuildContext context) => const FaIcon(
    FontAwesomeIcons.crown,
    color: AppColors.couronne,
    size: AppIconSize.xl,
    shadows: [Shadow(color: AppColors.ombreTexte, blurRadius: 4)],
  );
}

class LigneStat extends StatelessWidget {
  final String valeur1;
  final String libelle;
  final String valeur2;

  const LigneStat(this.valeur1, this.libelle, this.valeur2, {super.key});

  Widget _cellule(String texte, TextStyle style, [int flex = 1]) => Expanded(
    flex: flex,
    child: Text(texte, textAlign: TextAlign.center, style: style),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
    child: Row(
      children: [
        _cellule(valeur1, AppTypography.bodyStrong),
        _cellule(libelle, AppTypography.caption, 2),
        _cellule(valeur2, AppTypography.bodyStrong),
      ],
    ),
  );
}

class StatsPartie extends StatelessWidget {
  final List<EntreePoint> historique;
  final double objectif1;
  final double objectif2;
  final int nbTours;

  const StatsPartie({
    super.key,
    required this.historique,
    required this.objectif1,
    required this.objectif2,
    required this.nbTours,
  });

  Iterable<EntreePoint> _entrees(int equipe) =>
      historique.where((e) => (equipe == 1 ? e.ptsEquipe1 : e.ptsEquipe2) > 0);

  int _points(int equipe, TypeGain type) =>
      _entrees(equipe)
          .where((e) => e.type == type)
          .fold(0.0, (s, e) => s + (equipe == 1 ? e.ptsEquipe1 : e.ptsEquipe2))
          .toInt();

  LigneStat _ligne(String libelle, int Function(int equipe) valeur) =>
      LigneStat('${valeur(1)}', libelle, '${valeur(2)}');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    int nombre(int equipe, bool Function(EntreePoint e) test) =>
        _entrees(equipe).where(test).length;
    final speciaux =
        _points(1, TypeGain.special) + _points(2, TypeGain.special);
    return Column(
      children: [
        Text(l.statistiquesdelapartie, style: AppTypography.subtitle),
        const SizedBox(height: AppSpacing.sm),
        _ligne(l.pointsdesplis, (e) => _points(e, TypeGain.plie)),
        _ligne(l.pointdesannonces, (e) => _points(e, TypeGain.annonce)),
        if (speciaux > 0)
          _ligne(l.pointsspeciaux, (e) => _points(e, TypeGain.special)),
        _ligne(l.annonces, (e) => nombre(e, (x) => x.type == TypeGain.annonce)),
        _ligne(
          l.matchs,
          (e) => nombre(e, (x) => x.description == Annonces.match),
        ),
        _ligne(
          l.annoncestock,
          (e) => nombre(e, (x) => x.description == Annonces.stock),
        ),
        LigneStat('${objectif1.toInt()}', l.objectif, '${objectif2.toInt()}'),
        const SizedBox(height: AppSpacing.xs),
        Text(l.toursjoues(nbTours)),
      ],
    );
  }
}
