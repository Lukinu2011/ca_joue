/// ============================================================================
/// calendrier_annee.dart — Une année de parties : un mois par ligne, un jour
/// par case, plus foncée (ou plus claire en sombre) s'il y a plus de parties.
///
/// Contenu principal :
///  - CalendrierAnnee : la grille et le total de chaque mois ; toucher ou
///    glisser choisit un jour.
///  - LegendeCalendrier : nombre de parties de chaque couleur.
///  - couleurCalendrier() : couleur d'une case.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/calendrier_parties.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';

Color couleurCalendrier(BuildContext context, int parties) {
  final theme = Theme.of(context);
  if (parties == 0) return theme.colorScheme.surfaceContainerHighest;
  final teintes = theme.brightness == Brightness.dark
      ? AppColors.calendrierSombre
      : AppColors.calendrierClair;
  return teintes[parties.clamp(1, teintes.length) - 1];
}

class CalendrierAnnee extends StatelessWidget {
  final int annee;
  final CalendrierParties parties;
  final DateTime? choisi;
  final ValueChanged<DateTime> onJour;

  const CalendrierAnnee({
    super.key,
    required this.annee,
    required this.parties,
    required this.choisi,
    required this.onJour,
  });

  static const double _hauteur = AppSizes.ligneCalendrier * 12;

  static int _joursDuMois(int annee, int mois) =>
      DateTime(annee, mois + 1, 0).day;

  /// « janv », tiré de « 2 janv. » : aussi en romanche.
  static String _nomMois(BuildContext context, int mois) =>
      MaterialLocalizations.of(context)
          .formatShortMonthDay(DateTime(2025, mois, 2))
          .replaceAll(RegExp(r'[\d.\s]'), '');

  void _toucher(Offset position, double largeur) {
    final mois = (position.dy / AppSizes.ligneCalendrier).floor().clamp(0, 11);
    final jour = (position.dx / largeur * 31).floor().clamp(0, 30) + 1;
    if (jour <= _joursDuMois(annee, mois + 1)) {
      onJour(DateTime(annee, mois + 1, jour));
    }
  }

  Widget _buildColonne(String Function(int mois) texte, TextAlign cote) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var mois = 1; mois <= 12; mois++)
            SizedBox(
              height: AppSizes.ligneCalendrier,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: cote == TextAlign.start
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Text(texte(mois), style: AppTypography.caption),
              ),
            ),
        ],
      );

  Widget _buildGrille(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) {
      final largeur = contraintes.maxWidth;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _toucher(d.localPosition, largeur),
        onHorizontalDragStart: (d) => _toucher(d.localPosition, largeur),
        onHorizontalDragUpdate: (d) => _toucher(d.localPosition, largeur),
        child: CustomPaint(
          size: Size(largeur, _hauteur),
          painter: _PeintreAnnee(
            annee: annee,
            parties: parties,
            choisi: choisi?.year == annee ? choisi : null,
            couleurs: [
              for (var n = 0; n <= AppColors.calendrierClair.length; n++)
                couleurCalendrier(context, n),
            ],
            contour: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );
    },
  );

  Widget _buildTitre(BuildContext context) => Semantics(
    header: true,
    child: Row(
      children: [
        Expanded(child: Text('$annee', style: AppTypography.title)),
        Text(
          context.l10n.nombreparties(parties.deLAnnee(annee)),
          style: AppTypography.body,
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          _buildTitre(context),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              SizedBox(
                width: AppSizes.iconeChamp,
                child: _buildColonne(
                  (mois) => _nomMois(context, mois),
                  TextAlign.start,
                ),
              ),
              Expanded(child: _buildGrille(context)),
              SizedBox(
                width: AppSizes.puceAtout,
                child: _buildColonne(
                  (mois) => '${parties.duMois(annee, mois)}',
                  TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _PeintreAnnee extends CustomPainter {
  final int annee;
  final CalendrierParties parties;
  final DateTime? choisi;
  final List<Color> couleurs; // selon le nombre de parties
  final Color contour;

  const _PeintreAnnee({
    required this.annee,
    required this.parties,
    required this.choisi,
    required this.couleurs,
    required this.contour,
  });

  static const double _ecart = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final largeur = size.width / 31;
    final hauteur = size.height / 12;
    for (var mois = 1; mois <= 12; mois++) {
      final jours = CalendrierAnnee._joursDuMois(annee, mois);
      for (var jour = 1; jour <= jours; jour++) {
        final date = DateTime(annee, mois, jour);
        final nombre = parties.duJour(date);
        final case_ = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            (jour - 1) * largeur + _ecart / 2,
            (mois - 1) * hauteur + _ecart / 2,
            largeur - _ecart,
            hauteur - _ecart,
          ),
          const Radius.circular(AppSpacing.xxs),
        );
        canvas.drawRRect(
          case_,
          Paint()..color = couleurs[nombre.clamp(0, couleurs.length - 1)],
        );
        if (date == choisi) {
          canvas.drawRRect(
            case_.inflate(_ecart / 2),
            Paint()
              ..color = contour
              ..style = PaintingStyle.stroke
              ..strokeWidth = _ecart,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PeintreAnnee old) =>
      old.parties != parties ||
      old.choisi != choisi ||
      old.annee != annee ||
      old.contour != contour;
}

class LegendeCalendrier extends StatelessWidget {
  const LegendeCalendrier({super.key});

  @override
  Widget build(BuildContext context) {
    final maximum = AppColors.calendrierClair.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var n = 0; n <= maximum; n++) ...[
          if (n > 0) const SizedBox(width: AppSpacing.md),
          Container(
            width: AppSpacing.md,
            height: AppSpacing.md,
            decoration: BoxDecoration(
              color: couleurCalendrier(context, n),
              borderRadius: BorderRadius.circular(AppSpacing.xxs),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(n == maximum ? '$n+' : '$n', style: AppTypography.caption),
        ],
      ],
    );
  }
}
