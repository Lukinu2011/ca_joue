/// ============================================================================
/// icone_pomme.dart — Pommes de pénalité et oiseaux (Pomme et Ram's).
///
/// Contenu principal :
///  - IconePomme : pomme, ou patate selon l'apparence réglée ; poisson le
///    1er avril.
///  - IconeLot : plusieurs pommes en barres (tarte, ou paquet de chips).
///  - IconeOiseau : tous les plis d'un tour de Ram's.
///  - nomPomme() / nomPommes() : « Pomme » ou « Patate », et au pluriel.
///  - couleurPommes() : couleur des nombres de pommes ou de patates.
///  - symbolePomme / symboleOiseau / TextePomme : texte dont les symboles
///    deviennent des icônes.
///  - _PeintrePatate / _PeintreTarte / _PeintreChips : dessins, dans un carré de 100.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../models/premier_avril.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

String nomPomme(AppLocalizations l, [SkinPomme? skin]) =>
    skin == null && PremierAvril.actif
    ? l.poisson
    : switch (skin ?? AffichageJeu.skinPomme) {
      SkinPomme.pomme => l.pomme,
      SkinPomme.patate => l.patate,
    };

/// Dans les statistiques : le mot, à la place de l'icône.
String nomPommes(AppLocalizations l) => PremierAvril.actif
    ? l.poissons
    : switch (AffichageJeu.skinPomme) {
        SkinPomme.pomme => l.pommes,
        SkinPomme.patate => l.patates,
      };

/// Nombres de pommes : rouges, ou bruns quand ce sont des patates.
Color couleurPommes(BuildContext context) => switch (AffichageJeu.skinPomme) {
  SkinPomme.pomme => AppColors.statPommes,
  SkinPomme.patate => AppColors.nombrePatates(Theme.of(context).brightness),
};

class IconePomme extends StatelessWidget {
  /// Sur les cartes des joueurs, en chiffres comme en barres.
  static double get tailleCarte => AppIconSize.md;

  final double? taille; // null : [tailleCarte]
  final SkinPomme? skin; // null : réglage de l'application

  const IconePomme({super.key, this.taille, this.skin});

  // Une icône `const` n'est pas reconstruite avec sa page : elle écoute
  // elle-même le réglage.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AffichageJeu.skinPommeChange,
    builder: (context, _) => _buildIcone(context),
  );

  Widget _buildIcone(BuildContext context) {
    final taille = this.taille ?? tailleCarte;
    if (skin == null && PremierAvril.actif) {
      return FaIcon(
        FontAwesomeIcons.fish,
        size: taille,
        color: AppColors.poissonBleu,
        semanticLabel: context.l10n.poisson,
      );
    }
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

class IconeLot extends StatelessWidget {
  final double taille;

  const IconeLot({super.key, required this.taille});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AffichageJeu.skinPommeChange,
    builder: (context, _) => _buildIcone(context),
  );

  Widget _buildIcone(BuildContext context) => switch (AffichageJeu.skinPomme) {
    SkinPomme.pomme => _Dessin(
      const _PeintreTarte(),
      taille,
      context.l10n.tarteauxpommes,
    ),
    SkinPomme.patate => _Dessin(
      const _PeintreChips(),
      taille,
      context.l10n.paquetdechips,
    ),
  };
}

class IconeOiseau extends StatelessWidget {
  final double? taille; // null : [IconePomme.tailleCarte]

  const IconeOiseau({super.key, this.taille});

  @override
  Widget build(BuildContext context) => FaIcon(
    FontAwesomeIcons.dove,
    size: taille ?? IconePomme.tailleCarte,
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

/// Vue de côté : moule, croûte bombée fendue, et une pomme posée dessus.
class _PeintreTarte extends _Peintre {
  const _PeintreTarte();

  @override
  void dessiner(Canvas canvas) {
    // Moule
    canvas.drawPath(
      Path()
        ..moveTo(10, 68)
        ..lineTo(90, 68)
        ..lineTo(77, 96)
        ..lineTo(23, 96)
        ..close(),
      Paint()..color = AppColors.tarteMoule,
    );
    // Croûte
    final croute = Path()
      ..moveTo(6, 68)
      ..cubicTo(12, 26, 88, 26, 94, 68)
      ..close();
    canvas.drawPath(croute, Paint()..color = AppColors.tarteGarniture);
    final trait = Paint()
      ..color = AppColors.tartePate
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(30, 48), const Offset(24, 60), trait);
    canvas.drawLine(const Offset(50, 48), const Offset(50, 60), trait);
    canvas.drawLine(const Offset(70, 48), const Offset(76, 60), trait);
    // Bord festonné
    for (var x = 10.0; x <= 90; x += 16) {
      canvas.drawCircle(
        Offset(x, 69),
        9,
        Paint()..color = AppColors.tartePate,
      );
    }
    // Pomme
    final pomme = Paint()..color = AppColors.danger;
    canvas.drawCircle(const Offset(42, 25), 14, pomme);
    canvas.drawCircle(const Offset(58, 25), 14, pomme);
    canvas.drawOval(const Rect.fromLTRB(34, 18, 66, 42), pomme);
    canvas.drawOval(
      const Rect.fromLTRB(50, 1, 68, 11),
      Paint()..color = AppColors.carteVerte,
    );
  }
}

/// Sachet rouge : soudures, étiquette blanche, champ et deux chips.
class _PeintreChips extends _Peintre {
  const _PeintreChips();

  @override
  void dessiner(Canvas canvas) {
    final sachet = Path()
      ..moveTo(18, 4)
      ..lineTo(82, 4)
      ..quadraticBezierTo(78, 50, 84, 96)
      ..lineTo(16, 96)
      ..quadraticBezierTo(22, 50, 18, 4)
      ..close();
    canvas.drawPath(sachet, Paint()..color = AppColors.chipsSachet);
    canvas.save();
    canvas.clipPath(sachet);
    canvas.drawOval(
      const Rect.fromLTRB(0, 48, 100, 88),
      Paint()..color = AppColors.chipsChamp,
    );
    final bord = Paint()..color = AppColors.chipsBord;
    canvas.drawRect(const Rect.fromLTRB(0, 0, 100, 11), bord);
    canvas.drawRect(const Rect.fromLTRB(0, 89, 100, 100), bord);
    canvas.restore();
    canvas.drawRRect(
      RRect.fromLTRBR(37, 18, 63, 40, const Radius.circular(4)),
      Paint()..color = AppColors.blanc,
    );
    final contour = Paint()
      ..color = AppColors.patateOmbre
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final rect in const [
      Rect.fromLTRB(24, 52, 56, 80),
      Rect.fromLTRB(48, 46, 78, 72),
    ]) {
      canvas.drawOval(rect, Paint()..color = AppColors.chips);
      canvas.drawOval(rect, contour);
    }
  }
}
