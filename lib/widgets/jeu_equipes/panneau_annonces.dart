/// ============================================================================
/// panneau_annonces.dart — Annonces du mode « face à face ».
///
/// Le panneau est posé DANS la moitié de l'équipe (ce n'est pas un dialogue) :
/// il ne touche pas la bande centrale et l'autre côté reste utilisable.
///
/// Contenu principal :
///  - PanneauAnnoncesEquipe._buildChoix() : liste des annonces.
///  - _buildEntete() / _buildLigne() / _buildBouton()
///  - question : à la place de la liste, qui a annoncé.
///  - _buildConflit() : confirmation si l'adversaire a déjà annoncé.
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/annonces.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';

class PanneauAnnoncesEquipe extends StatelessWidget {
  final String nomEquipe;
  final String nomAdverse;
  final double adverse; // plus grosse annonce adverse du tour
  final Set<String> dejaFaites; // annonces du tour en cours
  final String? conflit; // annonce en attente de confirmation
  final Widget? question; // remplace la liste des annonces
  final ValueChanged<String> onChoix;
  final VoidCallback onRetirerAdverse;
  final VoidCallback onContinuer;
  final VoidCallback onAnnulerConflit;
  final VoidCallback onFermer;

  const PanneauAnnoncesEquipe({
    super.key,
    required this.nomEquipe,
    required this.nomAdverse,
    required this.adverse,
    required this.dejaFaites,
    required this.conflit,
    this.question,
    required this.onChoix,
    required this.onRetirerAdverse,
    required this.onContinuer,
    required this.onAnnulerConflit,
    required this.onFermer,
  });

  static const double _hauteurMinLigne = 40;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xs),
    child: Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      elevation: AppElevation.haute,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: question != null
            ? _buildQuestion(context)
            : conflit == null
            ? _buildChoix(context)
            : _buildConflit(context, conflit!),
      ),
    ),
  );

  Widget _buildQuestion(BuildContext context) => Column(
    children: [
      _buildEntete(context),
      Expanded(child: Center(child: question)),
    ],
  );

  Widget _buildChoix(BuildContext context) {
    const cles = [...Annonces.suites, ...Annonces.carres, Annonces.stock];
    return Column(
      children: [
        _buildEntete(context),
        if (adverse > 0)
          Text(
            context.l10n.annoncesbloquees(adverse.toInt()),
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption,
          ),
        Expanded(
          // Les lignes remplissent la place ; défilement si elle manque.
          child: LayoutBuilder(
            builder: (context, zone) {
              final lignes = (cles.length / 2).ceil();
              final hauteur = max(_hauteurMinLigne, zone.maxHeight / lignes);
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (var i = 0; i < cles.length; i += 2)
                    SizedBox(
                      height: hauteur,
                      child: _buildLigne(
                        context,
                        cles[i],
                        i + 1 < cles.length ? cles[i + 1] : null,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEntete(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          '${context.l10n.annonces} : $nomEquipe',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.subtitle,
        ),
      ),
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: context.l10n.annuler,
        icon: const Icon(Icons.close),
        onPressed: onFermer,
      ),
    ],
  );

  Widget _buildLigne(BuildContext context, String gauche, String? droite) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildBouton(context, gauche)),
          Expanded(
            child: droite == null
                ? const SizedBox.shrink()
                : _buildBouton(context, droite),
          ),
        ],
      );

  Widget _buildBouton(BuildContext context, String cle) {
    // Le Stöck n'est jamais bloqué par l'adversaire ; les suites sont
    // répétables, les carrés et le Stöck une seule fois par tour.
    final bloque =
        adverse > 0 &&
        cle != Annonces.stock &&
        Annonces.valeurs[cle]! < adverse;
    final dejaPrise =
        !Annonces.suites.contains(cle) && dejaFaites.contains(cle);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ).merge(context.boutons.annonce),
        onPressed: bloque || dejaPrise
            ? null
            : () {
                Sons.jouer(Son.choixAnnonce);
                onChoix(cle);
              },
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            libelleAnnonce(context.l10n, cle),
            style: AppTypography.button,
          ),
        ),
      ),
    );
  }

  Widget _buildConflit(BuildContext context, String cle) {
    final l = context.l10n;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.annoncedejapresente, style: AppTypography.title),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l.annonceconflitmessage(
                nomAdverse,
                adverse.toInt(),
                libelleAnnonce(l, cle),
              ),
              textAlign: TextAlign.center,
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                TextButton(onPressed: onAnnulerConflit, child: Text(l.annuler)),
                TextButton(
                  onPressed: onRetirerAdverse,
                  child: Text(l.retirerannoncede(nomAdverse)),
                ),
                FilledButton(
                  onPressed: onContinuer,
                  child: Text(l.continuerquandmeme),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
