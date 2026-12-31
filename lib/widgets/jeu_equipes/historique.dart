/// ============================================================================
/// historique.dart — Panneau latéral d'une partie Jass / Mise.
///
/// Contenu principal :
///  - PanneauHistorique._buildEntete() : bandeau titre.
///  - PanneauHistorique._buildRepartition() : plis / annonces par équipe.
///  - CarteTour : un tour dépliable, avec qui a fait atout (et chibré) et la
///    couleur.
///  - CarteTour._buildAction() : un pli, une annonce ou un spécial.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/annonces.dart';
import '../../models/entree_point.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../couleurs_cartes.dart';
import '../etiquette.dart';

class PanneauHistorique extends StatelessWidget {
  final String nom1;
  final String nom2;
  final List<EntreePoint> historique;
  final List<Tour> tours;
  final String? Function(EntreePoint pli) nomAtout;
  final String? Function(EntreePoint pli) nomsChibres;
  final String? Function(String? id) nomJoueur;
  final ValueChanged<int> onRevenir;

  const PanneauHistorique({
    super.key,
    required this.nom1,
    required this.nom2,
    required this.historique,
    required this.tours,
    required this.nomAtout,
    required this.nomsChibres,
    required this.nomJoueur,
    required this.onRevenir,
  });

  double _somme(int equipe, [TypeGain? type]) => historique
      .where((e) => type == null || e.type == type)
      .fold(0.0, (s, e) => s + (equipe == 1 ? e.ptsEquipe1 : e.ptsEquipe2));

  @override
  Widget build(BuildContext context) => Drawer(
    width: MediaQuery.sizeOf(context).width * 0.9,
    child: SafeArea(
      child: Column(
        children: [
          _buildEntete(context),
          _buildRepartition(context),
          const Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: Divider(thickness: 1.5),
          ),
          Expanded(child: _buildListe(context)),
        ],
      ),
    ),
  );

  Widget _buildEntete(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.lg),
    color: Theme.of(context).primaryColor,
    child: Text(
      context.l10n.historiquedelapartie,
      style: AppTypography.title.copyWith(color: AppColors.surAccent),
    ),
  );

  Widget _buildRepartition(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Card(
      elevation: AppElevation.moyenne,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text(
              context.l10n.repartitiondespoints,
              style: AppTypography.subtitle,
            ),
            const Divider(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildColonne(context, 1, CrossAxisAlignment.start),
                _buildColonne(context, 2, CrossAxisAlignment.end),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildColonne(
    BuildContext context,
    int equipe,
    CrossAxisAlignment alignement,
  ) {
    final l = context.l10n;
    final total = _somme(equipe);
    final aligne = equipe == 1 ? TextAlign.start : TextAlign.end;
    Widget ligne(String libelle, TypeGain type) {
      final points = _somme(equipe, type);
      final pourcent = total > 0 ? points / total * 100 : 0.0;
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(
          '$libelle: ${points.toInt()} ${l.pts}\n(${pourcent.toStringAsFixed(1)}%)',
          textAlign: aligne,
          style: AppTypography.body,
        ),
      );
    }

    final special = _somme(equipe, TypeGain.special);
    return Expanded(
      child: Column(
        crossAxisAlignment: alignement,
        children: [
          Text(equipe == 1 ? nom1 : nom2, style: AppTypography.bodyStrong),
          ligne(l.plies, TypeGain.plie),
          ligne(l.annonces, TypeGain.annonce),
          if (special > 0)
            Text(
              '${l.pointsspecial}: ${special.toInt()} ${l.pts}',
              style: AppTypography.body,
            ),
        ],
      ),
    );
  }

  Widget _buildListe(BuildContext context) {
    if (tours.isEmpty) {
      return Center(child: Text(context.l10n.aucunpointenregistre));
    }
    return ListView.builder(
      itemCount: tours.length,
      itemBuilder: (context, i) => CarteTour(
        tour: tours[i],
        nom1: nom1,
        nom2: nom2,
        nomAtout: nomAtout(tours[i].actions.last),
        nomsChibres: nomsChibres(tours[i].actions.last),
        nomJoueur: nomJoueur,
        onRevenir: () => onRevenir(i),
      ),
    );
  }
}

/// Un tour dépliable, avec qui a fait atout.
class CarteTour extends StatelessWidget {
  final Tour tour;
  final String nom1;
  final String nom2;
  final String? nomAtout; // null : atout non suivi
  final String? nomsChibres; // null : personne n'a chibré
  final String? Function(String? id) nomJoueur; // annonces
  final VoidCallback? onRevenir; // null : lecture seule

  const CarteTour({
    super.key,
    required this.tour,
    required this.nom1,
    required this.nom2,
    this.nomAtout,
    this.nomsChibres,
    required this.nomJoueur,
    this.onRevenir,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget total(String nom, double points) => Text(
      '$nom: ${points.toInt()} ${l.pts}',
      style: AppTypography.captionStrong.copyWith(color: AppColors.discret),
    );
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      elevation: AppElevation.basse,
      child: ExpansionTile(
        shape: const Border(),
        title: Row(
          children: [
            Text('${l.tourn}${tour.numero}', style: AppTypography.subtitle),
            if (tour.actions.last.couleurAtout case final couleur?) ...[
              const SizedBox(width: AppSpacing.sm),
              PastilleCouleur(couleur),
            ],
            if (tour.compteDouble) ...[
              const SizedBox(width: AppSpacing.sm),
              Etiquette(l.tourdouble),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            total(nom1, tour.totalPtsEq1),
            total(nom2, tour.totalPtsEq2),
            if (nomAtout != null)
              Text(
                [
                  l.faitatout(nomAtout!),
                  if (nomsChibres != null) l.chibrepar(nomsChibres!),
                ].join(' · '),
                style: AppTypography.caption,
              ),
          ],
        ),
        trailing: onRevenir == null
            ? null
            : IconButton(
                icon: const Icon(Icons.undo, color: AppColors.annonce),
                tooltip: l.reveniracetour,
                onPressed: onRevenir,
              ),
        children: [for (final a in tour.actions) _buildAction(context, a)],
      ),
    );
  }

  /// Points notés : c'est le total du tour qui est doublé.
  Widget _buildAction(BuildContext context, EntreePoint action) {
    final l = context.l10n;
    final (icone, couleur, base) = switch (action.type) {
      TypeGain.plie => (Icons.style, AppColors.pli, l.plies),
      TypeGain.annonce => (Icons.campaign, AppColors.annonce, l.annonces),
      TypeGain.special => (Icons.star, AppColors.special, l.pointsspecial),
    };
    final detail = action.description ?? '';
    final aRebours = estMatchARebours(
      description: action.description,
      atoutEquipe: action.atoutEquipe,
      ptsEquipe1: action.ptsEquipe1,
      ptsEquipe2: action.ptsEquipe2,
    );
    final titre = detail.isEmpty || detail == Annonces.special
        ? base
        : '$base (${aRebours ? l.matcharebours : libelleAnnonce(l, detail)})';
    final pli = action.type == TypeGain.plie;
    final auteur = nomJoueur(action.annoncePar);
    final dernier = switch (action.dernierPli) {
      1 => nom1,
      2 => nom2,
      _ => null,
    };
    return Container(
      color: pli
          ? AppColors.noir.withValues(alpha: 0.03)
          : AppColors.transparent,
      child: ListTile(
        dense: true,
        leading: Icon(icone, size: AppIconSize.md, color: couleur),
        title: Text(
          auteur == null ? titre : '$titre · $auteur',
          style: pli ? AppTypography.bodyStrong : AppTypography.body,
        ),
        subtitle: Text(
          '$nom1: ${action.brut(1).toInt()} ${l.pts}   |   '
          '$nom2: ${action.brut(2).toInt()} ${l.pts}'
          '${dernier == null ? '' : '\n${l.dernierplide(dernier)}'}',
          style: AppTypography.caption,
        ),
      ),
    );
  }
}
