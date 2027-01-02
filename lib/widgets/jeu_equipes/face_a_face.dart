/// ============================================================================
/// face_a_face.dart — Une moitié d'écran par équipe (Jass / Mise) : modes
/// « face à face » et « même sens ».
///
/// Contenu principal :
///  - margeSymetrique() : même marge en haut et en bas (encoche, barre système).
///  - MoitieEquipe : la moitié d'écran d'une équipe (score, saisie, annonces).
///  - BandeCentrale : variante, couleurs, menu, « Valider les points », historique.
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../pins_joueur.dart';
import 'ordre_atout.dart';
import 'saisie.dart';
import 'score.dart';

/// Garde le milieu de l'écran au milieu du téléphone.
double margeSymetrique(BuildContext context) {
  final marges = MediaQuery.viewPaddingOf(context);
  return max(marges.top, marges.bottom);
}

class MoitieEquipe extends StatelessWidget {
  final String? nom; // null : caché
  final List<Map<String, String>>? joueurs; // null : cachés
  final String mode; // pins à afficher
  final bool suiviAtout;
  final String? joueurAtout; // joueur de l'équipe qui doit faire atout
  final double total;
  final double totalAdverse;
  final double objectif;
  final double objectifAdverse;
  final Batons batons;
  final bool barres;
  final TextEditingController saisie;
  final bool invalide;
  final ValueChanged<String> onSaisie;
  final Widget? dernierPli; // bouton à côté de la saisie
  final VoidCallback onAnnonces;

  const MoitieEquipe({
    super.key,
    required this.nom,
    required this.joueurs,
    required this.mode,
    this.suiviAtout = false,
    this.joueurAtout,
    required this.total,
    required this.totalAdverse,
    required this.objectif,
    required this.objectifAdverse,
    required this.batons,
    required this.barres,
    required this.saisie,
    required this.invalide,
    required this.onSaisie,
    this.dernierPli,
    required this.onAnnonces,
  });

  /// ORDRE vu par l'équipe, du milieu du téléphone vers son bord.
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: Column(
      children: [
        _buildNom(),
        Expanded(child: _buildScore()),
        _buildObjectif(context),
        const SizedBox(height: AppSpacing.sm),
        _buildEntree(),
        const SizedBox(height: AppSpacing.sm),
        _buildBoutonAnnonces(context),
      ],
    ),
  );

  Widget _buildEntree() => Row(
    children: [
      Expanded(
        child: ChampPoints(
          controleur: saisie,
          libelle: nom,
          invalide: invalide,
          onChanged: onSaisie,
        ),
      ),
      if (dernierPli != null) ...[
        const SizedBox(width: AppSpacing.sm),
        dernierPli!,
      ],
    ],
  );

  Widget _buildNom() => Column(
    children: [
      if (nom != null)
        Text(
          nom!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.title,
        ),
      if (joueurs != null && joueurs!.isNotEmpty)
        Text(
          joueurs!.map((j) => j['nom']).join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption,
        ),
      if (joueurs != null) _buildPins(),
      if (suiviAtout) EmplacementAtout(nom: joueurAtout),
    ],
  );

  /// Dans l'ordre des noms ; un seul par joueur dès trois joueurs.
  Widget _buildPins() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final j in joueurs!)
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: PinsJoueur(
              id: j['id'],
              mode: mode,
              maximum: joueurs!.length > 2 ? 1 : null,
              taille: AppIconSize.md,
              alignement: Alignment.center,
            ),
          ),
        ),
    ],
  );

  Widget _buildScore() => LayoutBuilder(
    builder: (context, zone) {
      if (barres) {
        return Center(
          child: Ardoise(
            batons: batons,
            // Limité aussi en hauteur (écrans larges)
            taille: min(zone.maxWidth * 0.07, zone.maxHeight / 7),
          ),
        );
      }
      return Center(
        child: CercleEquipe(
          rayon: min(zone.maxHeight / 3, zone.maxWidth * 0.3),
          part: (total / objectif).clamp(0.0, 1.0),
          partAdverse: (totalAdverse / objectifAdverse).clamp(0.0, 1.0),
          total: total,
        ),
      );
    },
  );

  Widget _buildObjectif(BuildContext context) => Text(
    '${context.l10n.objectif}: ${objectif.toInt()} ${context.l10n.pts}',
    style: AppTypography.bodyStrong,
  );

  Widget _buildBoutonAnnonces(BuildContext context) => ElevatedButton(
    onPressed: () {
      Sons.jouer(Son.ouvrirAnnonces);
      onAnnonces();
    },
    style: context.boutons.annonce.merge(
      ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    ),
    child: Text(context.l10n.annonces, style: AppTypography.button),
  );
}

class BandeCentrale extends StatelessWidget {
  final Widget menu;
  final Widget? variante; // null : version classique
  final Widget couleurs;
  final Widget valider;
  final VoidCallback onHistorique;
  final VoidCallback onGraphique;

  const BandeCentrale({
    super.key,
    required this.menu,
    this.variante,
    required this.couleurs,
    required this.valider,
    required this.onHistorique,
    required this.onGraphique,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    elevation: AppElevation.moyenne,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?variante,
          couleurs,
          const SizedBox(height: AppSpacing.xs),
          _buildActions(context),
        ],
      ),
    ),
  );

  Widget _buildActions(BuildContext context) => Row(
    children: [
      menu,
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: valider),
      const SizedBox(width: AppSpacing.sm),
      _buildHistorique(context),
      _buildGraphique(context),
    ],
  );

  Widget _buildGraphique(BuildContext context) => IconButton(
    onPressed: onGraphique,
    tooltip: context.l10n.graphiquedespoints,
    icon: Icon(Icons.show_chart, size: AppIconSize.xl),
  );

  Widget _buildHistorique(BuildContext context) => IconButton(
    onPressed: () {
      Sons.jouer(Son.historique);
      onHistorique();
    },
    tooltip: context.l10n.historique,
    icon: Icon(Icons.history_edu, size: AppIconSize.xl),
  );
}
