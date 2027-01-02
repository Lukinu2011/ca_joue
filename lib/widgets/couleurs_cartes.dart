/// ============================================================================
/// couleurs_cartes.dart — Symboles et choix de la couleur d'atout.
///
/// Contenu principal :
///  - nomCouleur() : nom traduit selon le jeu de cartes réglé.
///  - SymboleCouleur : symbole seul (cartes romandes ou allemandes).
///  - PastilleCouleur : petit symbole sur fond de carte (historiques).
///  - ChoixCouleur : les quatre boutons des pages de jeu, et l'accès au
///    comptage avancé.
///  - _PeintreRomand / _PeintreAllemand : dessins, dans un carré de 100 ; les
///    mêmes que dans outils/dessin_cartes.py (figures).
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
import '../theme/effets_sonores.dart';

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
  final Widget? action; // bouton en plus, après les couleurs

  const ChoixCouleur({
    super.key,
    required this.choisie,
    required this.onChoix,
    this.onComptage,
    this.action,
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
              onTap: () {
                Sons.jouer(Son.atout);
                onChoix(active ? null : couleur);
              },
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
      if (action != null) ...[const SizedBox(width: AppSpacing.sm), action!],
      if (onComptage != null) ...[
        const SizedBox(width: AppSpacing.sm),
        IconButton.filledTonal(
          onPressed: onComptage,
          tooltip: context.l10n.comptageavance,
          style: context.boutons.iconeCarree,
          icon: Icon(Icons.calculate, size: AppIconSize.lg),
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
            ..moveTo(50, 90)
            ..cubicTo(22, 66, 7, 50, 7, 32)
            ..cubicTo(7, 18, 18, 9, 29, 9)
            ..cubicTo(39, 9, 47, 15, 50, 25)
            ..cubicTo(53, 15, 61, 9, 71, 9)
            ..cubicTo(82, 9, 93, 18, 93, 32)
            ..cubicTo(93, 50, 78, 66, 50, 90)
            ..close(),
          rouge,
        );
      case CouleurCarte.carreau:
        canvas.drawPath(
          Path()
            ..moveTo(50, 5)
            ..quadraticBezierTo(64, 29, 86, 50)
            ..quadraticBezierTo(64, 71, 50, 95)
            ..quadraticBezierTo(36, 71, 14, 50)
            ..quadraticBezierTo(36, 29, 50, 5)
            ..close(),
          rouge,
        );
      case CouleurCarte.pique:
        canvas.drawPath(
          Path()
            ..moveTo(50, 6)
            ..cubicTo(61, 28, 92, 42, 92, 62)
            ..cubicTo(92, 76, 80, 82, 71, 82)
            ..cubicTo(63, 82, 57, 79, 54, 73)
            ..quadraticBezierTo(55, 87, 65, 94)
            ..lineTo(35, 94)
            ..quadraticBezierTo(45, 87, 46, 73)
            ..cubicTo(43, 79, 37, 82, 29, 82)
            ..cubicTo(20, 82, 8, 76, 8, 62)
            ..cubicTo(8, 42, 39, 28, 50, 6)
            ..close(),
          noir,
        );
      case CouleurCarte.trefle:
        for (final centre in const [
          Offset(50, 28),
          Offset(27, 60),
          Offset(73, 60),
        ]) {
          canvas.drawCircle(centre, 21, noir);
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 45)
            ..lineTo(56, 45)
            ..quadraticBezierTo(54, 82, 65, 94)
            ..lineTo(35, 94)
            ..quadraticBezierTo(46, 82, 44, 45)
            ..close(),
          noir,
        );
    }
  }
}

class _PeintreAllemand extends _Peintre {
  const _PeintreAllemand(super.couleur);

  static final Paint _rouge = _plein(AppColors.carteRouge);
  static final Paint _noir = _plein(AppColors.carteNoire);
  static final Paint _jaune = _plein(AppColors.carteJaune);
  static final Paint _vert = _plein(AppColors.carteVerte);

  @override
  void dessiner(Canvas canvas) => switch (couleur) {
    CouleurCarte.coeur => _rose(canvas),
    CouleurCarte.carreau => _grelot(canvas),
    CouleurCarte.pique => _ecusson(canvas),
    CouleurCarte.trefle => _gland(canvas),
  };

  void _rose(Canvas canvas) {
    const centre = Offset(50, 50);
    void tour(double depart, double rayon, double taille, Paint couleur) {
      for (var i = 0; i < 5; i++) {
        final a = (i + depart) * 2 * pi / 5;
        canvas.drawCircle(
          centre + Offset(sin(a), -cos(a)) * rayon,
          taille,
          couleur,
        );
      }
    }

    tour(0.5, 37, 10, _vert); // feuilles entre les pétales
    tour(0, 26, 19, _jaune);
    canvas.drawCircle(centre, 14, _rouge);
  }

  void _grelot(Canvas canvas) {
    final boule = Rect.fromCircle(center: const Offset(50, 56), radius: 38);
    canvas.drawCircle(
      const Offset(50, 14),
      8,
      Paint()
        ..color = AppColors.carteNoire
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.drawOval(boule, _jaune);
    canvas.save();
    canvas.clipPath(Path()..addOval(boule));
    canvas.drawRect(const Rect.fromLTRB(0, 50, 100, 63), _rouge);
    canvas.restore();
    // Fente du grelot
    canvas.drawCircle(const Offset(50, 74), 5, _noir);
    canvas.drawRect(const Rect.fromLTRB(47.5, 74, 52.5, 93), _noir);
  }

  void _ecusson(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(12, 10)
        ..lineTo(88, 10)
        ..lineTo(88, 50)
        ..cubicTo(88, 73, 70, 87, 50, 95)
        ..cubicTo(30, 87, 12, 73, 12, 50)
        ..close(),
      _noir,
    );
    canvas.drawRect(const Rect.fromLTRB(43, 22, 57, 76), _jaune);
    canvas.drawRect(const Rect.fromLTRB(27, 36, 73, 50), _jaune);
  }

  void _gland(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromLTRBR(46, 3, 54, 23, const Radius.circular(4)),
      _vert,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 44)
        ..lineTo(76, 44)
        ..cubicTo(77, 70, 62, 86, 50, 96)
        ..cubicTo(38, 86, 23, 70, 24, 44)
        ..close(),
      _jaune,
    );
    canvas.drawPath(
      Path()
        ..moveTo(15, 48)
        ..cubicTo(15, 26, 32, 17, 50, 17)
        ..cubicTo(68, 17, 85, 26, 85, 48)
        ..quadraticBezierTo(85, 52, 80, 52)
        ..lineTo(20, 52)
        ..quadraticBezierTo(15, 52, 15, 48)
        ..close(),
      _vert,
    );
  }
}
