/// ============================================================================
/// score.dart — Affichage des scores Jass / Mise.
///
/// Contenu principal :
///  - LigneObjectif : objectif(s) + bouton de changement de vue.
///  - CerclesScore / CercleEquipe : anneaux de score (vue numérique).
///  - Batons.depuis() : décompose les points en 100 / 50 / 20 / reste.
///  - VueBatons / Ardoise : ardoise à bâtons (vue classique).
///  - PeintreBarres / _PeintreCroix : dessin des bâtons et des croix.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../l10n/l10n_ext.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';

class LigneObjectif extends StatelessWidget {
  final double objectif1;
  final double objectif2;
  final bool separes; // Mise : un objectif par équipe
  final VoidCallback onChangerVue;

  const LigneObjectif({
    super.key,
    required this.objectif1,
    required this.objectif2,
    required this.separes,
    required this.onChangerVue,
  });

  Widget _texte(BuildContext context, double objectif) => Expanded(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '${context.l10n.objectif}: ${objectif.toInt()} ${context.l10n.pts}',
        style: AppTypography.bodyStrong,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (!separes) const SizedBox(width: 48),
      _texte(context, objectif1),
      if (separes) _texte(context, objectif2),
      IconButton(
        onPressed: onChangerVue,
        icon: Icon(
          Icons.swap_horizontal_circle_outlined,
          size: AppIconSize.xl,
        ),
      ),
    ],
  );
}

class CerclesScore extends StatelessWidget {
  final double total1;
  final double total2;
  final double objectif1;
  final double objectif2;

  const CerclesScore({
    super.key,
    required this.total1,
    required this.total2,
    required this.objectif1,
    required this.objectif2,
  });

  @override
  Widget build(BuildContext context) {
    final part1 = (total1 / objectif1).clamp(0.0, 1.0);
    final part2 = (total2 / objectif2).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, contraintes) {
        final rayon = contraintes.maxWidth * 0.15;
        return SizedBox(
          height: rayon * 2.085,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              CercleEquipe(
                rayon: rayon,
                part: part1,
                partAdverse: part2,
                total: total1,
              ),
              CercleEquipe(
                rayon: rayon,
                part: part2,
                partAdverse: part1,
                total: total2,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Anneau de l'adversaire dessous, anneau de l'équipe par-dessus.
class CercleEquipe extends StatelessWidget {
  final double rayon;
  final double part;
  final double partAdverse;
  final double total;

  const CercleEquipe({
    super.key,
    required this.rayon,
    required this.part,
    required this.partAdverse,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).extension<ThemeCouleurs>()!;
    return Stack(
      alignment: Alignment.center,
      children: [
        _buildAnneau(
          partAdverse,
          couleurs.couleurprogressionadversairecustom!,
          couleurs.couleurprogressionfondcustom!,
        ),
        _buildAnneau(
          part,
          couleurs.couleurprogressioncustom!,
          AppColors.transparent,
          centre: _buildCompteur(),
        ),
      ],
    );
  }

  Widget _buildAnneau(
    double valeur,
    Color couleur,
    Color fond, {
    Widget? centre,
  }) => CircularPercentIndicator(
    percent: valeur,
    radius: rayon,
    lineWidth: rayon * 0.35,
    progressBorderColor: AppColors.noir,
    animation: true,
    animateFromLastPercent: true,
    animationDuration: 1000,
    progressColor: couleur,
    backgroundColor: fond,
    center: centre,
  );

  Widget _buildCompteur() => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: total),
    duration: const Duration(seconds: 1),
    curve: Curves.easeOutCubic,
    builder: (_, valeur, _) =>
        Text('${valeur.toInt()}', style: AppTypography.score),
  );
}

class Batons {
  final int centaines, cinquantaines, vingtaines, reste;
  const Batons(this.centaines, this.cinquantaines, this.vingtaines, this.reste);

  /// Le reste d'une entrée est reporté sur la suivante.
  factory Batons.depuis(Iterable<double> entrees) {
    var cent = 0, cinquante = 0, vingt = 0, reste = 0;
    for (final points in entrees) {
      var v = reste + points.toInt();
      cent += v ~/ 100;
      v %= 100;
      cinquante += v ~/ 50;
      v %= 50;
      vingt += v ~/ 20;
      reste = v % 20;
    }
    return Batons(cent, cinquante, vingt, reste);
  }
}

class VueBatons extends StatelessWidget {
  final Batons equipe1;
  final Batons equipe2;

  const VueBatons({super.key, required this.equipe1, required this.equipe2});

  @override
  Widget build(BuildContext context) {
    final largeur = MediaQuery.sizeOf(context).width;
    return Row(
      children: [
        Expanded(
          child: Ardoise(batons: equipe1, taille: largeur * 0.05),
        ),
        Container(
          height: largeur * 0.3,
          width: 2,
          color: Theme.of(context).dividerColor,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        ),
        Expanded(
          child: Ardoise(batons: equipe2, taille: largeur * 0.05),
        ),
      ],
    );
  }
}

/// Ardoise d'une équipe ; [taille] est la hauteur d'un bâton.
class Ardoise extends StatelessWidget {
  final Batons batons;
  final double taille;

  const Ardoise({super.key, required this.batons, required this.taille});

  @override
  Widget build(BuildContext context) {
    final couleur = Theme.of(context).colorScheme.onSurface;
    final ecart = SizedBox(height: taille * 1.6);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomPaint(
              painter: PeintreBarres(batons.centaines, taille, couleur),
            ),
            ecart,
            CustomPaint(
              painter: _PeintreCroix(batons.cinquantaines, taille, couleur),
            ),
            ecart,
            CustomPaint(
              painter: PeintreBarres(batons.vingtaines, taille, couleur),
            ),
            SizedBox(height: taille * 0.8),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.lg),
          child: Text('${batons.reste}', style: AppTypography.subtitle),
        ),
      ],
    );
  }
}

/// Bâtons groupés par cinq (le cinquième barre les quatre autres). Les
/// [annules] derniers ont la couleur [couleurAnnules].
class PeintreBarres extends CustomPainter {
  final int total;
  final double taille;
  final Color couleur;
  final int annules;
  final Color? couleurAnnules;
  const PeintreBarres(
    this.total,
    this.taille,
    this.couleur, {
    this.annules = 0,
    this.couleurAnnules,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    Paint trait(int i) => Paint()
      ..color = i >= total - annules ? couleurAnnules ?? couleur : couleur
      ..strokeWidth = taille * 0.13;
    var x = taille * 0.1;
    final espace = taille * 0.25;
    for (var g = 0; g < total ~/ 5; g++) {
      final debut = x;
      for (var i = 0; i < 4; i++) {
        canvas.drawLine(Offset(x, 2), Offset(x, taille), trait(g * 5 + i));
        x += espace;
      }
      canvas.drawLine(
        Offset(debut - 2, taille),
        Offset(x - espace + 2, 2),
        trait(g * 5 + 4),
      );
      x += taille * 0.3;
    }
    for (var i = total ~/ 5 * 5; i < total; i++) {
      canvas.drawLine(Offset(x, 2), Offset(x, taille), trait(i));
      x += espace;
    }
  }

  @override
  bool shouldRepaint(PeintreBarres old) =>
      old.total != total ||
      old.couleur != couleur ||
      old.taille != taille ||
      old.annules != annules ||
      old.couleurAnnules != couleurAnnules;
}

/// Cinquantaines : deux forment une croix.
class _PeintreCroix extends CustomPainter {
  final int total;
  final double taille;
  final Color couleur;
  _PeintreCroix(this.total, this.taille, this.couleur);

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final trait = Paint()
      ..color = couleur
      ..strokeWidth = taille * 0.13;
    var x = taille * 0.1;
    final largeur = taille * 0.6;
    for (var i = 0; i < total ~/ 2; i++) {
      canvas.drawLine(Offset(x, taille - 2), Offset(x + largeur, 2), trait);
      canvas.drawLine(Offset(x, 2), Offset(x + largeur, taille - 2), trait);
      x += largeur + taille * 0.3;
    }
    if (total.isOdd) {
      canvas.drawLine(Offset(x, taille - 2), Offset(x + largeur, 2), trait);
    }
  }

  @override
  bool shouldRepaint(_PeintreCroix old) =>
      old.total != total || old.couleur != couleur || old.taille != taille;
}
