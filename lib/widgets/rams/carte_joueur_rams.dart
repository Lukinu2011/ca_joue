/// ============================================================================
/// carte_joueur_rams.dart — Un joueur de Ram's et ses plis du tour.
///
/// Contenu principal :
///  - CarteJoueurRams : place, nom, score, progression, saisie,
///    ce qu'il peut prendre et la blind prise.
///  - ChoixPlis : « Passe », ou de 0 à 5 plis.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../models/rams.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../carte_progression.dart';
import '../icone_pomme.dart';
import '../jeu_equipes/ordre_atout.dart';
import '../pins_joueur.dart';
import '../points_en_barres.dart';
import '../pomme/classement.dart';

class CarteJoueurRams extends StatelessWidget {
  final String? id; // pins à afficher
  final String nom;
  final int score;
  final int plis;
  final int pommes;
  final int oiseaux; // tours avec tous les plis
  final bool barres; // points en barres, sans le total
  final double progression; // 0 à 1
  final Progression modeProgression;
  final int? place; // null : pas encore de tour
  final bool cartePlot; // le donneur : peut prendre la carte retournée
  final bool blindPremier; // peut prendre la blind en premier
  final bool blindPrise;
  final VoidCallback? onBlind; // null : pas de blind à ce nombre de joueurs
  final Widget saisie;

  const CarteJoueurRams({
    super.key,
    this.id,
    required this.nom,
    required this.score,
    required this.plis,
    required this.pommes,
    required this.oiseaux,
    this.barres = false,
    required this.progression,
    this.modeProgression = Progression.barre,
    required this.place,
    this.cartePlot = false,
    this.blindPremier = false,
    this.blindPrise = false,
    this.onBlind,
    required this.saisie,
  });

  Widget _buildCompte(String texte) => TextePomme(
    texte,
    style: AppTypography.bodyStrong,
    tailleIcone: IconePomme.tailleCarte,
  );

  Widget _buildEntete(BuildContext context) => Row(
    children: [
      if (place != null) ...[
        PastillePlace(place: place!, taille: 26),
        const SizedBox(width: AppSpacing.sm),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nom,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title,
            ),
            PinsJoueur(id: id, mode: 'rams', taille: AppIconSize.md),
          ],
        ),
      ),
      if (oiseaux > 0) ...[
        _buildCompte(
          barres ? symboleOiseau * oiseaux : '$oiseaux $symboleOiseau',
        ),
        const SizedBox(width: AppSpacing.md),
      ],
      if (!barres && pommes > 0) ...[
        _buildCompte(context.l10n.nombrepommes(pommes)),
        const SizedBox(width: AppSpacing.md),
      ],
      if (!barres)
        Text('$score ${context.l10n.pts}', style: AppTypography.headline),
    ],
  );

  /// Ce que le joueur peut prendre, et le bouton de la blind.
  Widget _buildBlind(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (cartePlot)
                PuceAtout(
                  nom: l.carteduplot,
                  message: l.carteduplotaide(nom),
                  plot: true,
                ),
              if (blindPremier)
                PuceAtout(
                  nom: l.blindenpremier,
                  message: l.blindenpremieraide(nom),
                ),
            ],
          ),
        ),
        if (onBlind != null)
          FilterChip(
            label: Text(l.blindprise, style: AppTypography.captionStrong),
            selected: blindPrise,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onSelected: (_) {
              Sons.jouer(Son.blind);
              onBlind!();
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => CarteProgression(
    mode: modeProgression,
    valeur: progression,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          _buildEntete(context),
          const SizedBox(height: AppSpacing.xs),
          if (barres) ...[
            PointsEnBarres(
              points: plis,
              pommes: pommes,
              annules: plis - score,
              pommesParLot: ScoresRams.pommesParTarte,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (cartePlot || blindPremier || onBlind != null) ...[
            _buildBlind(context),
            const SizedBox(height: AppSpacing.xs),
          ],
          saisie,
        ],
      ),
    ),
  );
}

class ChoixPlis extends StatelessWidget {
  final bool choisi; // false : rien d'indiqué pour ce tour
  final int? plis; // null : passe
  final bool peutPasser; // false : il a pris la blind
  final int maximum; // plis encore libres, les siens compris
  final ValueChanged<int?> onChoix;

  const ChoixPlis({
    super.key,
    required this.choisi,
    required this.plis,
    this.peutPasser = true,
    required this.maximum,
    required this.onChoix,
  });

  Widget _buildCase(BuildContext context, int? valeur) {
    final couleurs = Theme.of(context).colorScheme;
    final actif = choisi && plis == valeur;
    final possible = valeur == null ? peutPasser : valeur <= maximum;
    final fond = actif ? couleurs.primary : couleurs.surfaceContainerHighest;
    final texte = actif ? couleurs.onPrimary : couleurs.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: actif,
      enabled: possible,
      child: Material(
        color: possible ? fond : fond.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: possible
              ? () {
                  Sons.jouer(Son.plisRams);
                  onChoix(valeur);
                }
              : null,
          child: SizedBox(
            height: AppSizes.boutonCouleur,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  valeur == null ? context.l10n.passe : '$valeur',
                  style: AppTypography.subtitle.copyWith(
                    color: possible ? texte : texte.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 2, child: _buildCase(context, null)),
      for (var n = 0; n <= ScoresRams.plisParTour; n++) ...[
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: _buildCase(context, n)),
      ],
    ],
  );
}
