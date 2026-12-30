/// ============================================================================
/// icone_pomme.dart — Pommes de pénalité et oiseaux (Pomme et Ram's).
///
/// Contenu principal :
///  - IconePomme : pomme, ou patate selon l'apparence réglée.
///  - IconeTarte : dix pommes, en affichage barres.
///  - IconeOiseau : tous les plis d'un tour de Ram's.
///  - nomPomme() : « Pomme » ou « Patate ».
///  - symbolePomme / symboleOiseau / TextePomme : texte dont les symboles
///    deviennent des icônes.
///  - _PeintrePatate / _PeintreTarte : dessins, dans un carré de 100.
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

String nomPomme(AppLocalizations l, [SkinPomme? skin]) =>
    switch (skin ?? AffichageJeu.skinPomme) {
      SkinPomme.pomme => l.pomme,
      SkinPomme.patate => l.patate,
    };

class IconePomme extends StatelessWidget {
  /// Sur les cartes des joueurs, en chiffres comme en barres.
  static const double tailleCarte = AppIconSize.md;

  final double taille;
  final SkinPomme? skin; // null : réglage de l'application

  const IconePomme({super.key, this.taille = tailleCarte, this.skin});

  @override
  Widget build(BuildContext context) {
    final choisi = skin ?? AffichageJeu.skinPomme;
    final nom = nomPomme(context.l10n, choisi);
    return switch (choisi) {
      SkinPomme.pomme => FaIcon(
        FontAwesomeIcons.appleWhole,
        size: taille,
        color: AppColors.danger,
        semanticLabel: nom,
      ),
      SkinPomme.patate => _Dessin(const _PeintrePatate(), taille, nom),
    };
  }
}

class IconeTarte extends StatelessWidget {
  /// Nombre de pommes dans une tarte.
  static const int pommes = 10;

  final double taille;

  const IconeTarte({super.key, required this.taille});

  @override
  Widget build(BuildContext context) =>
      _Dessin(const _PeintreTarte(), taille, context.l10n.tarteauxpommes);
}

class IconeOiseau extends StatelessWidget {
  final double taille;

  const IconeOiseau({super.key, this.taille = IconePomme.tailleCarte});

  @override
  Widget build(BuildContext context) => FaIcon(
    FontAwesomeIcons.dove,
    size: taille,
    color: AppColors.couleurOr(Theme.of(context).brightness),
    semanticLabel: context.l10n.oiseau,
  );
}

class _Dessin extends StatelessWidget {
  final CustomPainter peintre;
  final double taille;
  final String nom;

  const _Dessin(this.peintre, this.taille, this.nom);

  @override
  Widget build(BuildContext context) => Semantics(
    label: nom,
    child: CustomPaint(size: Size.square(taille), painter: peintre),
  );
}

/// Utilisés dans les textes (« 2 🍎 ») ; jamais affichés tels quels.
const String symbolePomme = '🍎';
const String symboleOiseau = '🐦';

class TextePomme extends StatelessWidget {
  final String texte;
  final TextStyle? style;
  final double? tailleIcone; // null : celle du texte
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TextePomme(
    this.texte, {
    super.key,
    this.style,
    this.tailleIcone,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  static final RegExp _symboles = RegExp('$symbolePomme|$symboleOiseau');

  @override
  Widget build(BuildContext context) {
    final taille =
        tailleIcone ??
        (style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize)!;
    final morceaux = <InlineSpan>[];
    texte.splitMapJoin(
      _symboles,
      onMatch: (m) {
        morceaux.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: m[0] == symboleOiseau
                ? IconeOiseau(taille: taille)
                : IconePomme(taille: taille),
          ),
        );
        return '';
      },
      onNonMatch: (t) {
        if (t.isNotEmpty) morceaux.add(TextSpan(text: t));
        return '';
      },
    );
    return Text.rich(
      TextSpan(children: morceaux),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

// ============================================================
//                          DESSINS
// ============================================================
abstract class _Peintre extends CustomPainter {
  const _Peintre();

  void dessiner(Canvas canvas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    dessiner(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Peintre ancien) => false;
}

class _PeintrePatate extends _Peintre {
  const _PeintrePatate();

  @override
  void dessiner(Canvas canvas) {
    final corps = Path()
      ..moveTo(12, 60)
      ..cubicTo(6, 36, 28, 16, 50, 18)
      ..cubicTo(66, 19, 74, 10, 86, 22)
      ..cubicTo(102, 40, 94, 74, 68, 84)
      ..cubicTo(46, 93, 18, 86, 12, 60)
      ..close();
    canvas.drawPath(corps, Paint()..color = AppColors.patate);
    canvas.drawPath(
      corps,
      Paint()
        ..color = AppColors.patateOmbre
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    final yeux = Paint()..color = AppColors.patateOmbre;
    for (final (x, y) in const [(36.0, 42.0), (62.0, 36.0), (72.0, 58.0), (44.0, 68.0)]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 11, height: 7),
        yeux,
      );
    }
  }
}

/// Vue de dessus : bord festonné, garniture et croisillons.
class _PeintreTarte extends _Peintre {
  const _PeintreTarte();

  @override
  void dessiner(Canvas canvas) {
    const centre = Offset(50, 50);
    final pate = Paint()..color = AppColors.tartePate;
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6;
      canvas.drawCircle(centre + Offset(cos(a), sin(a)) * 38, 11, pate);
    }
    canvas.drawCircle(centre, 40, pate);
    final garniture = Rect.fromCircle(center: centre, radius: 32);
    canvas.drawOval(garniture, Paint()..color = AppColors.tarteGarniture);
    canvas.save();
    canvas.clipPath(Path()..addOval(garniture));
    final bande = Paint()
      ..color = AppColors.tartePate
      ..strokeWidth = 8;
    for (final d in const [-20.0, 0.0, 20.0]) {
      canvas.drawLine(Offset(50 + d - 40, 10), Offset(50 + d + 40, 90), bande);
      canvas.drawLine(Offset(50 + d + 40, 10), Offset(50 + d - 40, 90), bande);
    }
    canvas.restore();
  }
}
