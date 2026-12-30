/// ============================================================================
/// pins_joueur.dart — Pins à côté d'un nom, et annonce des nouveaux pins.
///
/// Contenu principal :
///  - PinsJoueur : rangée des pins d'un joueur, puis « +N ».
///  - PinsJoueur.presents() : au moins un joueur a un pin à montrer.
///  - annoncerNouveauxPins() : fenêtre au retour à l'accueil.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../calcul_pins.dart';
import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../models/textes_pins.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import 'medaille_pin.dart';

/// Rien pour un invité, un joueur sans pin, ou si les pins sont désactivés.
class PinsJoueur extends StatelessWidget {
  final String? id;
  final String? mode; // null : pins de tous les jeux
  final int? maximum; // null : réglage de l'application
  final double taille;
  final AlignmentGeometry alignement;
  final Color? couleurReste; // null : celle du thème

  const PinsJoueur({
    super.key,
    required this.id,
    this.mode,
    this.maximum,
    this.taille = AppIconSize.pin,
    this.alignement = Alignment.centerLeft,
    this.couleurReste,
  });

  static bool presents(Iterable<String?> ids, {String? mode}) => ids.any(
    (id) => CalculPins.affiches(id ?? '', mode: mode).pins.isNotEmpty,
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // Pommes ou patates : le réglage se change aussi pendant la partie
    listenable: AffichageJeu.skinPommeChange,
    builder: (context, _) => _buildRangee(context),
  );

  Widget _buildRangee(BuildContext context) {
    final (:pins, :reste) = CalculPins.affiches(
      id ?? '',
      mode: mode,
      maximum: maximum,
    );
    if (pins.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: taille,
      // Rétrécit quand la place manque, sans jamais couper
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignement,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final o in pins)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xxs),
                child: MedaillePin(
                  pin: o.pin,
                  niveau: o.niveau,
                  taille: taille,
                ),
              ),
            if (reste > 0)
              Text(
                '+$reste',
                style: AppTypography.captionStrong.copyWith(
                  color: couleurReste ?? AppColors.texteSecondaire,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Widget _buildNouveau(BuildContext context, NouveauPin n) => Padding(
  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
  child: Row(
    children: [
      MedaillePin(
        pin: n.obtenu.pin,
        niveau: n.obtenu.niveau,
        taille: AppIconSize.pinMoyen,
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n.nom, style: AppTypography.subtitle),
            Text(
              annonceNiveau(context.l10n, n.obtenu),
              style: AppTypography.body,
            ),
          ],
        ),
      ),
    ],
  ),
);

/// Pins gagnés pendant la partie et ses revanches ; rien s'il n'y en a pas.
Future<void> annoncerNouveauxPins(BuildContext context) async {
  final nouveaux = CalculPins.prendreNouveaux();
  if (nouveaux.isEmpty) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.nouveauxpins),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: nouveaux.length,
          itemBuilder: (ctx, i) => _buildNouveau(ctx, nouveaux[i]),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(ctx.l10n.ok),
        ),
      ],
    ),
  );
}
