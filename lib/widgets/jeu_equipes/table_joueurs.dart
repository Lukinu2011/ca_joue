/// ============================================================================
/// table_joueurs.dart — Dessin de la table des joueurs.
///
/// Contenu principal :
///  - CadreSiege : une place (contour, fond, nom de l'équipe).
///  - SiegeJoueur : place occupée par un joueur.
///  - PlateauTable : le milieu de la table.
///  - PlateauLecture : milieu en lecture seule, avec le sens.
///  - DispositionTable : les places autour du plateau.
///
/// Utilisé par la fenêtre des équipes (modifiable) et par l'aperçu d'une
/// partie sauvegardée (lecture seule).
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/ordre_atout.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../pins_joueur.dart';

class CadreSiege extends StatelessWidget {
  final Widget haut;
  final String? nomEquipe; // null : partie sans équipes
  final Color bordure;
  final double epaisseur;
  final Color? fond;
  final Color? texte;
  final VoidCallback? onTap;

  const CadreSiege({
    super.key,
    required this.haut,
    required this.nomEquipe,
    required this.bordure,
    this.epaisseur = 1,
    this.fond,
    this.texte,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    color: fond,
    margin: const EdgeInsets.all(AppSpacing.xxs),
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      side: BorderSide(color: bordure, width: epaisseur),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            haut,
            if (nomEquipe != null)
              Text(
                nomEquipe!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(color: texte),
              ),
          ],
        ),
      ),
    ),
  );
}

class SiegeJoueur extends StatelessWidget {
  final String? id; // null : sans pins
  final String? mode;
  final String nom;
  final int equipe;
  final String? nomEquipe;
  final bool atout; // joueur qui doit faire atout
  final bool plot; // Ram's : [atout] désigne la carte du plot
  final bool choisi; // premier joueur touché pour un échange
  final double reste; // 1 au début d'un déplacement, 0 quand il est terminé
  final VoidCallback? onTap;

  const SiegeJoueur({
    super.key,
    this.id,
    this.mode,
    required this.nom,
    required this.equipe,
    required this.nomEquipe,
    this.atout = false,
    this.plot = false,
    this.choisi = false,
    this.reste = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final contour = equipe == 1 ? couleurs.primary : couleurs.outline;
    final (fond, texte) = !atout
        ? (null, null)
        : plot
        ? (context.couleurPlot, AppColors.surAccent)
        : (context.couleurAtout, context.texteAtout);
    return CadreSiege(
      bordure: choisi
          ? AppColors.edition
          : Color.lerp(contour, AppColors.succes, reste)!,
      epaisseur: choisi ? 3 : 1.5 + 2 * reste,
      fond: fond,
      texte: texte,
      nomEquipe: nomEquipe,
      onTap: onTap,
      haut: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            // Sans « [Invité] » : les places sont étroites
            nom.replaceAll(RegExp(r'\s*\[.*?\]'), ''),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyStrong.copyWith(color: texte),
          ),
          PinsJoueur(
            id: id,
            mode: mode,
            taille: AppIconSize.sm,
            alignement: Alignment.center,
            couleurReste: texte,
          ),
        ],
      ),
    );
  }
}

class PlateauTable extends StatelessWidget {
  final Widget child;

  const PlateauTable({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: couleurs.surfaceContainer,
        border: Border.all(color: couleurs.outline),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      child: child,
    );
  }
}

class PlateauLecture extends StatelessWidget {
  final bool? antiHoraire; // null : partie sans suivi, le sens n'a pas de but

  const PlateauLecture({super.key, required this.antiHoraire});

  @override
  Widget build(BuildContext context) {
    final anti = antiHoraire;
    return PlateauTable(
      child: anti == null
          ? const Icon(Icons.table_restaurant, size: AppIconSize.lg)
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  anti ? Icons.rotate_left : Icons.rotate_right,
                  size: AppIconSize.lg,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  anti ? context.l10n.antihoraire : context.l10n.horaire,
                  style: AppTypography.body,
                ),
              ],
            ),
    );
  }
}

/// Sens horaire : rangée du haut vers la droite, puis celle du bas vers la
/// gauche.
class DispositionTable extends StatelessWidget {
  final List<Siege> places;
  final Widget Function(int place, Siege siege) construirePlace;
  final Widget plateau;

  const DispositionTable({
    super.key,
    required this.places,
    required this.construirePlace,
    required this.plateau,
  });

  Widget _place(int i) => Expanded(child: construirePlace(i, places[i]));

  @override
  Widget build(BuildContext context) {
    final milieu = (places.length + 1) ~/ 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Plateau dessiné en premier : les joueurs glissent par-dessus
        Column(
          verticalDirection: VerticalDirection.up,
          children: [
            plateau,
            Row(children: [for (var i = 0; i < milieu; i++) _place(i)]),
          ],
        ),
        Row(
          children: [
            for (var i = places.length - 1; i >= milieu; i--) _place(i),
          ],
        ),
      ],
    );
  }
}
