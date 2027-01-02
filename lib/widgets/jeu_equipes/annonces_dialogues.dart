/// ============================================================================
/// annonces_dialogues.dart — Fenêtres liées aux annonces et points spéciaux.
///
/// Contenu principal :
///  - dialogueAnnonces() : choix d'une annonce (avec blocages).
///  - dialogueAnnonceForcee() : annonce même bloquée.
///  - dialogueConflitAnnonce() : annonce adverse déjà présente.
///  - dialogueMenuSpecial() / dialoguePointsSpeciaux()
///  - _boutonAnnonce() / _groupeAnnonces() / _selecteurEquipe()
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/annonces.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';

typedef ChoixAnnonce =
    void Function(BuildContext dialogue, String cle, double points);

Widget _boutonAnnonce(
  BuildContext context,
  String libelle,
  VoidCallback? onTap,
) => Padding(
  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
  child: ElevatedButton(
    style: context.boutons.annonce.merge(
      ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
    ),
    onPressed: onTap == null
        ? null
        : () {
            Sons.jouer(Son.choixAnnonce);
            onTap();
          },
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(libelle, style: AppTypography.buttonLarge),
    ),
  ),
);

Widget _groupeAnnonces(String titre, List<Widget> boutons) => Padding(
  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
  child: Material(
    borderRadius: BorderRadius.circular(AppRadius.md),
    elevation: AppElevation.haute,
    child: ExpansionTile(
      onExpansionChanged: Sons.deplier,
      title: Text(titre),
      shape: const Border(),
      childrenPadding: const EdgeInsets.all(AppSpacing.lg),
      children: boutons,
    ),
  ),
);

Widget _annuler(BuildContext context) => TextButton(
  onPressed: () => Navigator.of(context).pop(),
  child: Text(context.l10n.annuler),
);

void dialogueAnnonces(
  BuildContext context, {
  required String nomEquipe,
  required Set<String> dejaFaites, // annonces du tour en cours
  required double annonceAdverse,
  required ChoixAnnonce onChoix,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) {
      final l = ctx.l10n;
      bool bloquee(String cle) =>
          annonceAdverse > 0 &&
          cle != Annonces.stock &&
          Annonces.valeurs[cle]! < annonceAdverse;
      Widget bouton(String cle, {bool unique = false}) => _boutonAnnonce(
        ctx,
        libelleAnnonce(l, cle),
        bloquee(cle) || (unique && dejaFaites.contains(cle))
            ? null
            : () => onChoix(
                ctx,
                cle,
                Annonces.valeurs[cle] ?? Annonces.pointsStock,
              ),
      );
      return AlertDialog(
        title: Text('${l.annonces} : $nomEquipe'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (annonceAdverse > 0) ...[
                Text(
                  l.annoncesbloquees(annonceAdverse.toInt()),
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              _groupeAnnonces(l.suite, [
                for (final a in Annonces.suites) bouton(a),
              ]),
              _groupeAnnonces(l.carre, [
                for (final a in Annonces.carres) bouton(a, unique: true),
              ]),
              bouton(Annonces.stock, unique: true),
            ],
          ),
        ),
        actions: [_annuler(ctx)],
      );
    },
  );
}

Widget _selecteurEquipe(
  String nom1,
  String nom2,
  int equipe,
  ValueChanged<int> onChange,
) => SegmentedButton<int>(
  showSelectedIcon: false,
  segments: [
    for (final (i, nom) in [(1, nom1), (2, nom2)])
      ButtonSegment(
        value: i,
        label: Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
  ],
  selected: {equipe},
  onSelectionChanged: (s) => onChange(s.first),
);

void dialogueAnnonceForcee(
  BuildContext context, {
  required String nom1,
  required String nom2,
  required void Function(int equipe, String cle, double points) onChoix,
}) {
  var equipe = 1;
  final toutes = {...Annonces.valeurs, Annonces.stock: Annonces.pointsStock};
  showDialog<void>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (ctx, maj) => AlertDialog(
        title: Text(ctx.l10n.ajouteruneannonce),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _selecteurEquipe(
                nom1,
                nom2,
                equipe,
                (e) => maj(() => equipe = e),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final a in toutes.entries)
                _boutonAnnonce(
                  ctx,
                  '${libelleAnnonce(ctx.l10n, a.key)} (${a.value.toInt()})',
                  () {
                    Navigator.of(ctx).pop();
                    onChoix(equipe, a.key, a.value);
                  },
                ),
            ],
          ),
        ),
        actions: [_annuler(ctx)],
      ),
    ),
  );
}

/// Retourne 'retirer', 'continuer' ou null (annulé).
Future<String?> dialogueConflitAnnonce(
  BuildContext context, {
  required String nomAdverse,
  required String cle,
  required double adverse,
}) => showDialog<String>(
  context: context,
  barrierDismissible: false,
  builder: (ctx) => AlertDialog(
    title: Text(ctx.l10n.annoncedejapresente),
    content: Text(
      ctx.l10n.annonceconflitmessage(
        nomAdverse,
        adverse.toInt(),
        libelleAnnonce(ctx.l10n, cle),
      ),
    ),
    actions: [
      _annuler(ctx),
      TextButton(
        onPressed: () => Navigator.of(ctx).pop('retirer'),
        child: Text(ctx.l10n.retirerannoncede(nomAdverse)),
      ),
      FilledButton(
        onPressed: () => Navigator.of(ctx).pop('continuer'),
        child: Text(ctx.l10n.continuerquandmeme),
      ),
    ],
  ),
);

void dialogueMenuSpecial(
  BuildContext context, {
  required VoidCallback onAnnonce,
  required VoidCallback onPoints,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) {
      Widget choix(
        IconData icone,
        Color couleur,
        String titre,
        String detail,
        VoidCallback action,
      ) => ListTile(
        leading: Icon(icone, color: couleur),
        title: Text(titre),
        subtitle: Text(detail),
        onTap: () {
          Navigator.of(ctx).pop();
          action();
        },
      );
      return AlertDialog(
        title: Text(ctx.l10n.annoncepointsspeciaux),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            choix(
              Icons.campaign,
              AppColors.annonce,
              ctx.l10n.ajouteruneannonce,
              ctx.l10n.memesibloquee,
              onAnnonce,
            ),
            choix(
              Icons.star,
              AppColors.special,
              ctx.l10n.pointsspeciaux,
              ctx.l10n.pointsspeciauxdetail,
              onPoints,
            ),
          ],
        ),
        actions: [_annuler(ctx)],
      );
    },
  );
}

void dialoguePointsSpeciaux(
  BuildContext context, {
  required String nom1,
  required String nom2,
  required void Function(int equipe, double points) onValider,
}) {
  var equipe = 1;
  final controleur = TextEditingController();
  showDialog<void>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (ctx, maj) {
        final points = int.tryParse(controleur.text) ?? 0;
        return AlertDialog(
          title: Text(ctx.l10n.pointsspeciaux),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ctx.l10n.pointsspeciauxexplication),
              const SizedBox(height: AppSpacing.md),
              _selecteurEquipe(
                nom1,
                nom2,
                equipe,
                (e) => maj(() => equipe = e),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controleur,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 5,
                decoration: InputDecoration(
                  labelText: ctx.l10n.points,
                  suffixText: ctx.l10n.pts,
                  counterText: '',
                ),
                onChanged: (_) => maj(() {}),
              ),
            ],
          ),
          actions: [
            _annuler(ctx),
            FilledButton(
              onPressed: points > 0
                  ? () {
                      Navigator.of(ctx).pop();
                      onValider(equipe, points.toDouble());
                    }
                  : null,
              child: Text(ctx.l10n.ajouter),
            ),
          ],
        );
      },
    ),
  );
}
