/// ============================================================================
/// couleurs_cartes.dart — Symboles et choix de la couleur d'atout.
///
/// Contenu principal :
///  - nomCouleur() : nom traduit selon le jeu de cartes réglé.
///  - SymboleCouleur : symbole seul (cartes romandes ou allemandes).
///  - PastilleCouleur : petit symbole sur fond de carte (historiques).
///  - ChoixCouleur : les quatre boutons des pages de jeu, et l'accès au
///    comptage avancé.
///  - _PeintreRomand / _PeintreAllemand : dessins, dans un carré de 100.
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../models/couleur_carte.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';

String nomCouleur(AppLocalizations l, CouleurCarte couleur) {
  final allemandes = AffichageJeu.cartesAllemandes;
  return switch (couleur) {
    CouleurCarte.coeur => allemandes ? l.carteroses : l.cartecoeur,
    CouleurCarte.carreau => allemandes ? l.cartegrelots : l.cartecarreau,
    CouleurCarte.pique => allemandes ? l.carteecussons : l.cartepique,
    CouleurCarte.trefle => allemandes ? l.carteglands : l.cartetrefle,
  };
}

class SymboleCouleur extends StatelessWidget {
  final CouleurCarte couleur;
  final double taille;
  final bool? allemandes; // null : réglage de l'application

  const SymboleCouleur(
    this.couleur, {
    super.key,
    required this.taille,
    this.allemandes,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(taille),
    painter: allemandes ?? AffichageJeu.cartesAllemandes
        ? _PeintreAllemand(couleur)
        : _PeintreRomand(couleur),
  );
}

/// Fond blanc comme une carte : lisible sur tous les thèmes.
class PastilleCouleur extends StatelessWidget {
  final CouleurCarte couleur;

  const PastilleCouleur(this.couleur, {super.key});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: nomCouleur(context.l10n, couleur),
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.bordureNeutre),
      ),
      child: SymboleCouleur(couleur, taille: AppIconSize.sm),
    ),
  );
}

/// Toucher la couleur choisie la retire.
class ChoixCouleur extends StatelessWidget {
  final CouleurCarte? choisie;
  final ValueChanged<CouleurCarte?> onChoix;
  final VoidCallback? onComptage; // null : pas de bouton

  const ChoixCouleur({
    super.key,
    required this.choisie,
    required this.onChoix,
    this.onComptage,
  });

  Widget _buildBouton(BuildContext context, CouleurCarte couleur) {
    final active = choisie == couleur;
    final forme = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      side: BorderSide(
        color: active ? context.couleurAtout : AppColors.bordureNeutre,
        width: active ? 3 : 1,
      ),
    );
    return Semantics(
      button: true,
      selected: active,
      label: nomCouleur(context.l10n, couleur),
      child: Tooltip(
        message: nomCouleur(context.l10n, couleur),
        excludeFromSemantics: true,
        child: AnimatedOpacity(
          // Les autres couleurs s'effacent quand une est choisie
          opacity: choisie == null || active ? 1 : 0.45,
          duration: const Duration(milliseconds: 150),
          child: Material(
            color: AppColors.blanc,
            shape: forme,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onChoix(active ? null : couleur),
              child: SizedBox(
                height: AppSizes.boutonCouleur,
                child: Center(
                  child: SymboleCouleur(couleur, taille: AppIconSize.lg),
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
      for (final (i, c) in CouleurCarte.values.indexed) ...[
        if (i > 0) const SizedBox(width: AppSpacing.sm),
        Expanded(child: _buildBouton(context, c)),
      ],
      if (onComptage != null) ...[
        const SizedBox(width: AppSpacing.sm),
        IconButton.filledTonal(
          onPressed: onComptage,
          tooltip: context.l10n.comptageavance,
          style: context.boutons.iconeCarree,
          icon: const Icon(Icons.calculate, size: AppIconSize.lg),
        ),
      ],
    ],
  );
}

// ============================================================
//                          DESSINS
// ============================================================
abstract class _Peintre extends CustomPainter {
  final CouleurCarte couleur;

  const _Peintre(this.couleur);

  void dessiner(Canvas canvas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    dessiner(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Peintre ancien) =>
      ancien.runtimeType != runtimeType || ancien.couleur != couleur;
}

Paint _plein(Color c) => Paint()..color = c;

Paint _trait(Color c, double largeur) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = largeur
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _PeintreRomand extends _Peintre {
  const _PeintreRomand(super.couleur);

  @override
  void dessiner(Canvas canvas) {
    final rouge = _plein(AppColors.carteRouge);
    final noir = _plein(AppColors.carteNoire);
    switch (couleur) {
      case CouleurCarte.coeur:
        canvas.drawPath(
          Path()
            ..moveTo(50, 92)
            ..cubicTo(22, 66, 6, 50, 6, 31)
            ..cubicTo(6, 16, 17, 8, 28, 8)
            ..cubicTo(39, 8, 47, 15, 50, 25)
            ..cubicTo(53, 15, 61, 8, 72, 8)
            ..cubicTo(83, 8, 94, 16, 94, 31)
            ..cubicTo(94, 50, 78, 66, 50, 92)
            ..close(),
          rouge,
        );
      case CouleurCarte.carreau:
        canvas.drawPath(
          Path()..addPolygon(const [
            Offset(50, 4),
            Offset(86, 50),
            Offset(50, 96),
            Offset(14, 50),
          ], true),
          rouge,
        );
      case CouleurCarte.pique:
        canvas.drawPath(
          Path()
            ..moveTo(50, 5)
            ..cubicTo(62, 27, 94, 42, 94, 62)
            ..cubicTo(94, 75, 84, 82, 74, 82)
            ..cubicTo(65, 82, 57, 78, 54, 71)
            ..cubicTo(55, 82, 58, 90, 65, 95)
            ..lineTo(35, 95)
            ..cubicTo(42, 90, 45, 82, 46, 71)
            ..cubicTo(43, 78, 35, 82, 26, 82)
            ..cubicTo(16, 82, 6, 75, 6, 62)
            ..cubicTo(6, 42, 38, 27, 50, 5)
            ..close(),
          noir,
        );
      case CouleurCarte.trefle:
        for (final centre in const [
          Offset(50, 26),
          Offset(27, 58),
          Offset(73, 58),
        ]) {
          canvas.drawCircle(centre, 21, noir);
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 40)
            ..lineTo(56, 40)
            ..cubicTo(54, 70, 57, 88, 66, 95)
            ..lineTo(34, 95)
            ..cubicTo(43, 88, 46, 70, 44, 40)
            ..close(),
          noir,
        );
    }
  }
}

class _PeintreAllemand extends _Peintre {
  const _PeintreAllemand(super.couleur);

  @override
  void dessiner(Canvas canvas) => switch (couleur) {
    CouleurCarte.coeur => _rose(canvas),
    CouleurCarte.carreau => _grelot(canvas),
    CouleurCarte.pique => _ecusson(canvas),
    CouleurCarte.trefle => _gland(canvas),
  };

  static final Paint _contour = _trait(AppColors.carteNoire, 4);

  void _rose(Canvas canvas) {
    const centre = Offset(50, 50);
    Offset autour(double angle, double rayon) =>
        centre + Offset(sin(angle), -cos(angle)) * rayon;
    // Feuilles entre les pétales
    for (var i = 0; i < 5; i++) {
      final a = (i + 0.5) * 2 * pi / 5;
      canvas.drawPath(
        Path()..addPolygon([
          autour(a - 0.3, 26),
          autour(a, 49),
          autour(a + 0.3, 26),
        ], true),
        _plein(AppColors.carteVerte),
      );
    }
    for (var i = 0; i < 5; i++) {
      final petale = autour(i * 2 * pi / 5, 27);
      canvas.drawCircle(petale, 18, _plein(AppColors.carteRouge));
      canvas.drawCircle(petale, 18, _trait(AppColors.carteNoire, 3));
    }
    canvas.drawCircle(centre, 15, _plein(AppColors.carteJaune));
    canvas.drawCircle(centre, 15, _trait(AppColors.carteNoire, 3));
  }

  void _grelot(Canvas canvas) {
    const centre = Offset(50, 54);
    canvas.drawCircle(const Offset(50, 12), 8, _contour);
    canvas.drawCircle(centre, 38, _plein(AppColors.carteJaune));
    canvas.drawRect(
      const Rect.fromLTRB(13, 46, 87, 58),
      _plein(AppColors.carteRouge),
    );
    canvas.drawCircle(centre, 38, _contour);
    // Fente du grelot
    canvas.drawCircle(const Offset(50, 70), 5, _plein(AppColors.carteNoire));
    canvas.drawLine(const Offset(50, 70), const Offset(50, 90), _contour);
  }

  void _ecusson(Canvas canvas) {
    final forme = Path()
      ..moveTo(12, 10)
      ..lineTo(88, 10)
      ..lineTo(88, 48)
      ..cubicTo(88, 72, 70, 86, 50, 95)
      ..cubicTo(30, 86, 12, 72, 12, 48)
      ..close();
    canvas.drawPath(forme, _plein(AppColors.carteJaune));
    canvas.save();
    canvas.clipPath(forme);
    canvas.drawRect(
      const Rect.fromLTRB(0, 0, 50, 100),
      _plein(AppColors.carteNoire),
    );
    canvas.restore();
    canvas.drawPath(forme, _contour);
  }

  void _gland(Canvas canvas) {
    final fruit = Path()
      ..moveTo(24, 42)
      ..cubicTo(22, 70, 38, 84, 50, 95)
      ..cubicTo(62, 84, 78, 70, 76, 42)
      ..close();
    final chapeau = Path()
      ..moveTo(16, 46)
      ..cubicTo(16, 22, 34, 16, 50, 16)
      ..cubicTo(66, 16, 84, 22, 84, 46)
      ..close();
    canvas.drawLine(const Offset(50, 16), const Offset(56, 4), _contour);
    canvas.drawPath(fruit, _plein(AppColors.carteJaune));
    canvas.drawPath(fruit, _contour);
    canvas.drawPath(chapeau, _plein(AppColors.carteVerte));
    canvas.drawPath(chapeau, _contour);
  }
}
