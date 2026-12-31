/// ============================================================================
/// medaille_pin.dart — Dessin d'un pin.
///
/// Contenu principal :
///  - MedaillePin : centre (icône, texte ou couleur de cartes) dans le bord de son niveau ;
///    gris et plat s'il n'est pas obtenu.
///  - couleurPin() : couleur du centre selon le groupe.
///  - _PeintreMedaille : bord des niveaux bois à rubis, et tissu (sans niveau).
///  - _PeintreMedaille._dessinerDiamant() : couronne et laurier de diamant.
///
/// Dessiné dans un carré de 100, avec une épaisseur vue de face.
/// ============================================================================
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../models/pins.dart';
import '../models/textes_pins.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'couleurs_cartes.dart';
import 'icone_pomme.dart';

bool _enPatate(Pin pin) =>
    pin.pomme && AffichageJeu.skinPomme == SkinPomme.patate;

Color couleurPin(Pin pin) => _enPatate(pin)
    ? AppColors.pinPatate
    : switch (pin.groupe) {
        GroupePin.general => AppColors.pinGeneral,
        GroupePin.jass => AppColors.pinJass,
        GroupePin.mise => AppColors.pinMise,
        GroupePin.pomme => AppColors.pinPomme,
        GroupePin.rams => AppColors.pinRams,
        GroupePin.secret => AppColors.pinSecret,
      };

class MedaillePin extends StatelessWidget {
  final Pin pin;
  final NiveauPin? niveau; // null : sans niveau, ou pas obtenu
  final bool obtenu;
  final double taille;

  const MedaillePin({
    super.key,
    required this.pin,
    this.niveau,
    this.obtenu = true,
    required this.taille,
  });

  /// La couronne et le laurier dépassent : le diamant est dessiné plus petit.
  bool get _diamant => obtenu && niveau == NiveauPin.diamant;

  Color _couleurCentre(BuildContext context) => obtenu
      ? AppColors.surAccent
      : Theme.of(context).colorScheme.onSurface.withValues(
          // Pin secret : seulement une silhouette foncée
          alpha: pin.secret ? 0.8 : 0.45,
        );

  Widget _buildCentre(BuildContext context, double cote) {
    final couleur = _couleurCentre(context);
    final ombres = obtenu
        ? [
            Shadow(
              offset: Offset(0, cote * 0.05),
              blurRadius: cote * 0.05,
              color: AppColors.ombreTexte,
            ),
          ]
        : null;
    if (pin.texte case final texte?) {
      return SizedBox(
        width: cote * 1.6,
        height: cote,
        child: FittedBox(
          child: Text(
            texte,
            style: AppTypography.score.copyWith(
              color: couleur,
              shadows: ombres,
            ),
          ),
        ),
      );
    }
    if (pin.couleur case final symbole?) {
      // Fond blanc comme une carte : les symboles noirs restent lisibles
      return Opacity(
        opacity: obtenu ? 1 : 0.45,
        child: Container(
          padding: EdgeInsets.all(cote * 0.2),
          decoration: const BoxDecoration(
            color: AppColors.blanc,
            shape: BoxShape.circle,
          ),
          child: SymboleCouleur(symbole, taille: cote),
        ),
      );
    }
    if (pin.cle == 'cueilleur' && obtenu && _enPatate(pin)) {
      return IconePomme(taille: cote * 1.2, skin: SkinPomme.patate);
    }
    return FaIcon(pin.icone, size: cote, color: couleur, shadows: ombres);
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    // Mélangé au fond : discret dans tous les thèmes
    Color gris(double part) =>
        Color.lerp(couleurs.surface, couleurs.onSurface, part)!;
    final echelle = _diamant ? 0.72 : 0.94;
    // Le milieu du disque n'est pas celui du dessin complet
    final decalage = taille * (_diamant ? 0.055 : -0.03);
    return Semantics(
      label: nomPin(context.l10n, pin),
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox.square(
            dimension: taille,
            child: CustomPaint(
              painter: _PeintreMedaille(
                niveau: niveau,
                rarete: pin.rarete,
                obtenu: obtenu,
                centre: obtenu ? couleurPin(pin) : gris(0.08),
                grisBord: gris(0.2),
                echelle: echelle,
                decalage: decalage,
              ),
              child: Transform.translate(
                offset: Offset(0, decalage),
                child: Center(
                  child: _buildCentre(context, taille * 0.31 * echelle),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
//                           DESSIN
// ============================================================
const Offset _milieu = Offset(50, 50);

/// [degres] : 0 en haut, dans le sens des aiguilles d'une montre.
Offset _point(double rayon, double degres) {
  final a = degres * pi / 180;
  return Offset(50 + rayon * sin(a), 50 - rayon * cos(a));
}

Path _polygone(List<Offset> points) => Path()..addPolygon(points, true);

Path _contour(double Function(double angle) rayon) => _polygone([
  for (var k = 0; k < 180; k++) _point(rayon(k * pi / 90), k * 2.0),
]);

/// Entre 0 et 1, en dents de scie.
double _dents(double x) => ((x / pi) % 2 - 1).abs();

final List<Path> _bords = [
  _contour((a) => 42),
  _contour((a) => 45 * cos(pi / 8) / cos(a % (pi / 4) - pi / 8)),
  _contour((a) => 42 + 1.6 * cos(20 * a)),
  _contour((a) => 43 + 3 * cos(12 * a)),
  _contour((a) => 40 + 8 * cos(4 * a).abs()),
  // Plaque de silicium : ronde, avec un méplat en bas
  _contour((a) => (a - pi).abs() < 0.42 ? 44 * cos(0.42) / cos(a - pi) : 44),
  _contour((a) => 38 + 11 * _dents(12 * a)),
];
final Path _bordTissu = _bords[NiveauPin.argent.index];
final Path _bordDiamant = _polygone([
  for (var k = 0; k < 12; k++) _point(42, 15 + k * 30),
]);

class _PeintreMedaille extends CustomPainter {
  final NiveauPin? niveau;
  final RaretePin? rarete; // pin sans niveau
  final bool obtenu;
  final Color centre;
  final Color grisBord;
  final double echelle;
  final double decalage;

  const _PeintreMedaille({
    required this.niveau,
    required this.rarete,
    required this.obtenu,
    required this.centre,
    required this.grisBord,
    required this.echelle,
    required this.decalage,
  });

  static const Color _blanc = AppColors.blanc;
  static const Color _noir = AppColors.noir;

  static Paint _plein(Color c) => Paint()..color = c;
  static Paint _trait(Color c, double largeur) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = largeur
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final unite = size.width / 100;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2 + decalage);
    canvas.scale(unite * echelle);
    canvas.translate(-50, -50);
    if (!obtenu) {
      canvas.drawCircle(_milieu, 42, _plein(grisBord));
      canvas.drawCircle(_milieu, 32, _plein(centre));
    } else if (niveau == NiveauPin.diamant) {
      _dessinerDiamant(canvas);
      _dessinerDisque(canvas);
      _eclat(canvas, const Offset(82, 30), 8);
      _eclat(canvas, const Offset(20, 72), 5);
    } else {
      _dessinerBord(canvas);
      _dessinerDisque(canvas);
      if (rarete == RaretePin.legendaire) {
        _eclat(canvas, const Offset(84, 22), 10);
        _eclat(canvas, const Offset(14, 74), 7);
      }
    }
    canvas.restore();
  }

  // ================= BOIS À RUBIS, ET TISSU =================
  void _dessinerBord(Canvas canvas) {
    final n = niveau;
    final forme = n == null ? _bordTissu : _bords[n.index];
    final (haut, bas, tranche) = n == null
        ? AppColors.pinRaretes[(rarete ?? RaretePin.commun).index]
        : AppColors.pinNiveaux[n.index];

    // Ombre, puis la tranche : l'épaisseur de la médaille
    canvas.drawPath(
      forme.shift(const Offset(0, 9)),
      _plein(AppColors.ombreLegere),
    );
    for (var e = 6.0; e > 0; e -= 1.5) {
      canvas.drawPath(forme.shift(Offset(0, e)), _plein(tranche));
    }
    canvas.drawPath(
      forme,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(5, 5),
          const Offset(95, 95),
          [haut, bas],
        ),
    );
    switch (n) {
      case null:
        _dessinerTissu(canvas, forme);
      case NiveauPin.silicium:
        _dessinerRayons(canvas);
      case NiveauPin.rubis:
        _dessinerFacettesRubis(canvas);
      case _:
    }
    // Bord éclairé par le haut
    canvas.drawPath(
      forme,
      _trait(_blanc, 1.8)
        ..shader = ui.Gradient.linear(
          const Offset(0, 4),
          const Offset(0, 96),
          [
            _blanc.withValues(alpha: 0.85),
            _blanc.withValues(alpha: 0),
            _noir.withValues(alpha: 0.35),
          ],
          [0, 0.5, 1],
        ),
    );
  }

  void _dessinerTissu(Canvas canvas, Path forme) {
    canvas.save();
    canvas.clipPath(forme);
    final clair = _trait(AppColors.pinTrameClaire, 1.3);
    final sombre = _trait(AppColors.pinTrameSombre, 1.3);
    for (var y = 0.0; y < 100; y += 5) {
      for (var x = 0.0; x < 100; x += 5) {
        // Caché par le disque
        if ((Offset(x + 2.5, y + 2.5) - _milieu).distance < 28) continue;
        canvas
          ..drawLine(Offset(x, y + 1.2), Offset(x + 2.5, y + 1.2), clair)
          ..drawLine(Offset(x + 2.5, y + 3.7), Offset(x + 5, y + 3.7), clair)
          ..drawLine(Offset(x + 1.2, y + 2.5), Offset(x + 1.2, y + 5), sombre)
          ..drawLine(Offset(x + 3.7, y), Offset(x + 3.7, y + 2.5), sombre);
      }
    }
    canvas.restore();
    // Couture
    final fil = _trait(AppColors.pinCouture, 1.7);
    final cercle = Rect.fromCircle(center: _milieu, radius: 37.5);
    for (var k = 0; k < 32; k++) {
      canvas.drawArc(cercle, k * pi / 16, pi / 16 * 0.6, false, fil);
    }
  }

  void _dessinerRayons(Canvas canvas) {
    final trait = _trait(_blanc.withValues(alpha: 0.6), 1.6);
    for (var k = 0; k < 24; k++) {
      canvas.drawLine(_point(42, k * 15), _point(34, k * 15), trait);
    }
  }

  void _dessinerFacettesRubis(Canvas canvas) {
    for (var k = 0; k < 12; k++) {
      final a = k * 30.0;
      final pointe = _point(49, a), base = _point(30, a);
      canvas
        ..drawPath(
          _polygone([pointe, _point(33, a + 11), base]),
          _plein(_blanc.withValues(alpha: 0.33)),
        )
        ..drawPath(
          _polygone([pointe, _point(33, a - 11), base]),
          _plein(AppColors.pinRubisOmbre),
        );
    }
  }

  // ================= DISQUE =================
  /// Creusé dans le bord, et légèrement bombé.
  void _dessinerDisque(Canvas canvas) {
    canvas.drawCircle(
      _milieu,
      34,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, 16), const Offset(0, 84), [
          _noir.withValues(alpha: 0.6),
          _blanc.withValues(alpha: 0.7),
        ]),
    );
    const rayon = 31.5;
    canvas.drawCircle(_milieu, rayon, _plein(centre));
    canvas.drawCircle(
      _milieu,
      rayon,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(44, 37),
          50,
          [
            _blanc.withValues(alpha: 0.28),
            _blanc.withValues(alpha: 0),
            _noir.withValues(alpha: 0.38),
          ],
          [0, 0.55, 1],
        ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(19.5, 46)
        ..arcToPoint(
          const Offset(80.5, 46),
          radius: const Radius.circular(31),
        )
        ..arcToPoint(
          const Offset(19.5, 46),
          radius: const Radius.elliptical(32, 29),
          clockwise: false,
        ),
      _plein(_noir.withValues(alpha: 0.4)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(25, 62)
        ..arcToPoint(
          const Offset(75, 62),
          radius: const Radius.circular(28),
          clockwise: false,
        )
        ..arcToPoint(
          const Offset(25, 62),
          radius: const Radius.elliptical(29, 24),
        ),
      _plein(_blanc.withValues(alpha: 0.27)),
    );
  }

  // ================= DIAMANT =================
  void _dessinerDiamant(Canvas canvas) {
    // La même forme, foncée et plus bas : l'épaisseur
    canvas.save();
    canvas.translate(0, 6);
    _corpsDiamant(canvas, AppColors.pinDiamantTranche);
    canvas.restore();
    _corpsDiamant(canvas, null);
  }

  /// [uni] : tout dans cette couleur (tranche).
  void _corpsDiamant(Canvas canvas, Color? uni) {
    final contour = uni ?? AppColors.pinDiamantContour;
    final facettes = AppColors.pinDiamantFacettes;
    Paint p(Color c) => _plein(uni ?? c);

    // Laurier : six feuilles de chaque côté, du bas vers la couronne
    for (final (k, d) in const <double>[164, 140, 116, 92, 68, 46].indexed) {
      final longueur = 13 + min(k, 3) * 1.2;
      for (final cote in const [-1, 1]) {
        final place = _point(50, cote * d);
        canvas
          ..save()
          ..translate(place.dx, place.dy)
          ..rotate((cote * (d - 52)) * pi / 180);
        _feuille(canvas, longueur, contour, p);
        canvas.restore();
      }
    }

    // Anneau à facettes, éclairé en haut à gauche
    canvas
      ..drawPath(_bordDiamant, _plein(contour))
      ..drawPath(_bordDiamant, _trait(contour, 7));
    for (var k = 0; k < 12; k++) {
      final a = 15 + k * 30.0;
      final lumiere = (1 + cos((a + 15 + 40) * pi / 180)) / 2;
      final facette = _polygone([
        _point(42, a),
        _point(42, a + 30),
        _point(33, a + 30),
        _point(33, a),
      ]);
      canvas
        ..drawPath(facette, p(facettes[min(4, (lumiere * 5).floor())]))
        ..drawPath(facette, _trait(contour, 1));
    }
    _couronne(canvas, contour, p);
  }

  void _feuille(
    Canvas canvas,
    double l,
    Color contour,
    Paint Function(Color) p,
  ) {
    const w = 6.5;
    final haut = Offset(0, -l), bas = Offset(0, l * 0.6);
    final droite = Offset(w, -l * 0.35), gauche = Offset(-w, -l * 0.35);
    final basDroite = Offset(w * 0.6, l * 0.35);
    final basGauche = Offset(-w * 0.6, l * 0.35);
    final forme = _polygone([
      haut,
      droite,
      basDroite,
      bas,
      basGauche,
      gauche,
    ]);
    final facettes = AppColors.pinDiamantFacettes;
    canvas
      ..drawPath(forme, _trait(contour, 3))
      ..drawPath(forme, p(facettes[2]))
      ..drawPath(
        _polygone([haut, bas, basGauche, gauche]),
        p(facettes[4]),
      )
      ..drawPath(
        _polygone([haut, droite, Offset(0, -l * 0.1)]),
        p(facettes[3]),
      );
  }

  void _couronne(Canvas canvas, Color contour, Paint Function(Color) p) {
    final facettes = AppColors.pinDiamantFacettes;
    final corps = Path()
      ..moveTo(31, 11)
      ..lineTo(24, -13)
      ..lineTo(38, -4)
      ..lineTo(50, -23)
      ..lineTo(62, -4)
      ..lineTo(76, -13)
      ..lineTo(69, 11)
      ..quadraticBezierTo(50, 5, 31, 11)
      ..close();
    final bandeau = Path()
      ..moveTo(31, 11)
      ..quadraticBezierTo(50, 5, 69, 11)
      ..lineTo(68, 18)
      ..quadraticBezierTo(50, 12, 32, 18)
      ..close();
    canvas
      ..drawPath(corps, _trait(contour, 3))
      ..drawPath(corps, p(facettes[2]))
      ..drawPath(
        _polygone(const [
          Offset(31.5, 9),
          Offset(24.5, -12),
          Offset(38, -4),
          Offset(36, 8),
        ]),
        p(facettes[4]),
      )
      ..drawPath(
        _polygone(const [
          Offset(50, -22),
          Offset(38, -4),
          Offset(42, 6),
          Offset(50, 6),
        ]),
        p(facettes[4]),
      )
      ..drawPath(
        _polygone(const [
          Offset(68.5, 9),
          Offset(75.5, -12),
          Offset(62, -4),
          Offset(64, 8),
        ]),
        p(facettes[0]),
      )
      ..drawPath(bandeau, p(facettes[4]))
      ..drawPath(bandeau, _trait(contour, 2.5));
    for (final (x, y, r) in const [
      (24.0, -14.0, 3.2),
      (50.0, -24.0, 4.0),
      (76.0, -14.0, 3.2),
    ]) {
      canvas
        ..drawCircle(Offset(x, y), r + 1, _plein(contour))
        ..drawCircle(Offset(x, y), r - 0.5, p(_blanc));
    }
    final joyau = _polygone(const [
      Offset(50, -10),
      Offset(55, -3),
      Offset(50, 4),
      Offset(45, -3),
    ]);
    canvas
      ..drawPath(joyau, p(_blanc))
      ..drawPath(joyau, _trait(contour, 1.5));
  }

  void _eclat(Canvas canvas, Offset c, double r) {
    const creux = 0.15;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(
          c.dx + r * creux,
          c.dy - r * creux,
          c.dx + r,
          c.dy,
        )
        ..quadraticBezierTo(
          c.dx + r * creux,
          c.dy + r * creux,
          c.dx,
          c.dy + r,
        )
        ..quadraticBezierTo(
          c.dx - r * creux,
          c.dy + r * creux,
          c.dx - r,
          c.dy,
        )
        ..quadraticBezierTo(
          c.dx - r * creux,
          c.dy - r * creux,
          c.dx,
          c.dy - r,
        ),
      _plein(_blanc),
    );
  }

  @override
  bool shouldRepaint(_PeintreMedaille old) =>
      old.niveau != niveau ||
      old.rarete != rarete ||
      old.obtenu != obtenu ||
      old.centre != centre ||
      old.grisBord != grisBord ||
      old.echelle != echelle ||
      old.decalage != decalage;
}
