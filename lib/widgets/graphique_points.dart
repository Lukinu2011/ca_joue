/// ============================================================================
/// graphique_points.dart — Courbes lisses des scores d'une partie.
///
/// Contenu principal :
///  - GraphiquePoints : les courbes, l'objectif en tirets, et la légende.
///    Toucher ou glisser montre les scores à ce moment.
///  - couleurCourbe() : une couleur fixe par équipe ou joueur.
///  - _PeintreCourbes : axes, courbes et repère.
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/courbe_points.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';

/// Au-delà de huit : gris, plutôt qu'une couleur déjà prise.
Color couleurCourbe(BuildContext context, int i) {
  final couleurs = Theme.of(context).brightness == Brightness.dark
      ? AppColors.courbesSombre
      : AppColors.courbesClair;
  return i < couleurs.length ? couleurs[i] : AppColors.discret;
}

/// « 45 min » ou « 1 h 20 ».
String dureeCourte(double secondes) {
  final minutes = (secondes / 60).round();
  return minutes < 60
      ? '$minutes min'
      : '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')}';
}

class GraphiquePoints extends StatefulWidget {
  final CourbePoints courbe;

  const GraphiquePoints({super.key, required this.courbe});

  @override
  State<GraphiquePoints> createState() => _GraphiquePointsState();
}

class _GraphiquePointsState extends State<GraphiquePoints>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dessin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  int? _choisi; // moment touché ; null : la fin

  CourbePoints get _courbe => widget.courbe;
  int get _moment => min(_choisi ?? _courbe.x.length - 1, _courbe.x.length - 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Animations réduites dans le téléphone : courbes déjà dessinées
    if (MediaQuery.disableAnimationsOf(context)) {
      _dessin.value = 1;
    } else if (_dessin.isDismissed) {
      _dessin.forward();
    }
  }

  @override
  void dispose() {
    _dessin.dispose();
    super.dispose();
  }

  String _texteMoment(double x) => _courbe.parHeure
      ? dureeCourte(x)
      : context.l10n.actionnumero(x.round());

  void _toucher(Offset position, _Zone zone) {
    final i = _courbe.plusProche(zone.valeurX(position.dx));
    if (i != _choisi) setState(() => _choisi = i);
  }

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildCourbes() => LayoutBuilder(
    builder: (context, contraintes) {
      final couleurs = Theme.of(context).colorScheme;
      final style = AppTypography.caption.copyWith(
        color: couleurs.onSurfaceVariant,
      );
      final textes = MediaQuery.textScalerOf(context);
      final zone = _Zone.pour(contraintes.biggest, _courbe, style, textes);
      return Semantics(
        label: [
          for (final (i, nom) in _courbe.noms.indexed)
            '$nom : ${_courbe.scores[i].last.round()} ${context.l10n.pts}',
        ].join(', '),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Dès que le doigt touche, puis tout le long du geste
          onTapDown: (d) => _toucher(d.localPosition, zone),
          onHorizontalDragStart: (d) => _toucher(d.localPosition, zone),
          onHorizontalDragUpdate: (d) => _toucher(d.localPosition, zone),
          child: AnimatedBuilder(
            animation: _dessin,
            builder: (context, _) => CustomPaint(
              size: contraintes.biggest,
              painter: _PeintreCourbes(
                courbe: _courbe,
                zone: zone,
                avancee: Curves.easeOutCubic.transform(_dessin.value),
                choisi: _choisi,
                couleurs: [
                  for (var i = 0; i < _courbe.noms.length; i++)
                    couleurCourbe(context, i),
                ],
                fond: Theme.of(context).scaffoldBackgroundColor,
                grille: couleurs.onSurface.withValues(alpha: 0.12),
                axe: couleurs.onSurface.withValues(alpha: 0.4),
                style: style,
                textes: textes,
                texteX: _texteMoment,
                texteObjectif: (o) => [
                  context.l10n.objectif,
                  ?o.nom,
                  '${o.valeur.round()}',
                ].join(' '),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _buildLigne(int i) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Container(
          width: AppSpacing.lg,
          height: AppSpacing.xs,
          decoration: BoxDecoration(
            color: couleurCourbe(context, i),
            borderRadius: BorderRadius.circular(AppSpacing.xxs),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            _courbe.noms[i],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body,
          ),
        ),
        Text(
          '${_courbe.scores[i][_moment].round()} ${context.l10n.pts}',
          style: AppTypography.subtitle,
        ),
      ],
    ),
  );

  /// Légende et valeurs du moment choisi : rien ne cache les courbes.
  Widget _buildLegende() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _choisi == null
            ? context.l10n.scoreactuel
            : _texteMoment(_courbe.x[_moment]),
        style: AppTypography.bodyStrong,
      ),
      const SizedBox(height: AppSpacing.xs),
      for (var i = 0; i < _courbe.noms.length; i++) _buildLigne(i),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(flex: 3, child: _buildCourbes()),
      const SizedBox(height: AppSpacing.md),
      Flexible(flex: 2, child: SingleChildScrollView(child: _buildLegende())),
    ],
  );
}

/// Place du dessin, et passage des valeurs aux pixels.
class _Zone {
  final Rect cadre;
  final double maxX, minY, maxY;
  final List<double> graduationsY;

  const _Zone(this.cadre, this.maxX, this.minY, this.maxY, this.graduationsY);

  factory _Zone.pour(
    Size taille,
    CourbePoints courbe,
    TextStyle style,
    TextScaler textes,
  ) {
    final graduations = CourbePoints.graduations(
      courbe.minimum,
      courbe.maximum,
    );
    double largeur(double v) => _texte('${v.round()}', style, textes).width;
    final gauche = graduations.map(largeur).reduce(max) + AppSpacing.sm;
    final ligne = _texte('0', style, textes).height;
    return _Zone(
      Rect.fromLTRB(
        gauche,
        ligne, // place du nom de l'objectif
        max(gauche + 1, taille.width - AppSpacing.md),
        max(ligne + 1, taille.height - ligne - AppSpacing.sm),
      ),
      courbe.x.last,
      graduations.first,
      graduations.last,
      graduations,
    );
  }

  double x(double valeur) => cadre.left + valeur / maxX * cadre.width;
  double y(double valeur) =>
      cadre.bottom - (valeur - minY) / (maxY - minY) * cadre.height;
  double valeurX(double pixel) => (pixel - cadre.left) / cadre.width * maxX;
}

TextPainter _texte(String texte, TextStyle style, TextScaler echelle) =>
    TextPainter(
      text: TextSpan(text: texte, style: style),
      textDirection: TextDirection.ltr,
      textScaler: echelle,
      maxLines: 1,
    )..layout();

class _PeintreCourbes extends CustomPainter {
  final CourbePoints courbe;
  final _Zone zone;
  final double avancee; // 0 à 1 : part déjà dessinée
  final int? choisi;
  final List<Color> couleurs;
  final Color fond;
  final Color grille;
  final Color axe;
  final TextStyle style;
  final TextScaler textes;
  final String Function(double x) texteX;
  final String Function(ObjectifCourbe objectif) texteObjectif;

  const _PeintreCourbes({
    required this.courbe,
    required this.zone,
    required this.avancee,
    required this.choisi,
    required this.couleurs,
    required this.fond,
    required this.grille,
    required this.axe,
    required this.style,
    required this.textes,
    required this.texteX,
    required this.texteObjectif,
  });

  static const double _epaisseur = 2.5;

  void _axes(Canvas canvas) {
    final cadre = zone.cadre;
    for (final v in zone.graduationsY) {
      final y = zone.y(v);
      canvas.drawLine(
        Offset(cadre.left, y),
        Offset(cadre.right, y),
        Paint()
          ..color = v == 0 ? axe : grille
          ..strokeWidth = 1,
      );
      final t = _texte('${v.round()}', style, textes);
      t.paint(
        canvas,
        Offset(cadre.left - AppSpacing.sm - t.width, y - t.height / 2),
      );
    }
    // Début, milieu et fin suffisent : le reste se lit en glissant
    for (final part in const [0.0, 0.5, 1.0]) {
      if (!courbe.parHeure && part == 0.5 && courbe.x.last < 4) continue;
      final t = _texte(texteX(courbe.x.last * part), style, textes);
      final x = cadre.left + cadre.width * part - t.width * part;
      t.paint(canvas, Offset(x, cadre.bottom + AppSpacing.xs));
    }
  }

  void _objectif(Canvas canvas, ObjectifCourbe objectif) {
    final y = zone.y(objectif.valeur);
    final trait = Paint()
      ..color = style.color!
      ..strokeWidth = 1.5;
    for (var x = zone.cadre.left; x < zone.cadre.right; x += 10) {
      canvas.drawLine(
        Offset(x, y),
        Offset(min(x + 6, zone.cadre.right), y),
        trait,
      );
    }
    final t = _texte(texteObjectif(objectif), style, textes);
    t.paint(canvas, Offset(zone.cadre.left + AppSpacing.xs, y - t.height));
  }

  Path _chemin(List<double> y) {
    final x = courbe.x;
    final m = CourbePoints.tangentes(x, y);
    final chemin = Path()..moveTo(zone.x(x[0]), zone.y(y[0]));
    for (var i = 0; i < x.length - 1; i++) {
      final h = (x[i + 1] - x[i]) / 3;
      chemin.cubicTo(
        zone.x(x[i] + h),
        zone.y(y[i] + m[i] * h),
        zone.x(x[i + 1] - h),
        zone.y(y[i + 1] - m[i + 1] * h),
        zone.x(x[i + 1]),
        zone.y(y[i + 1]),
      );
    }
    return chemin;
  }

  void _point(Canvas canvas, Offset centre, Color couleur) => canvas
    ..drawCircle(centre, 7, Paint()..color = fond)
    ..drawCircle(centre, 5, Paint()..color = couleur);

  @override
  void paint(Canvas canvas, Size size) {
    _axes(canvas);
    for (final o in courbe.objectifs) {
      _objectif(canvas, o);
    }
    final moment = choisi;
    if (moment != null) {
      final x = zone.x(courbe.x[moment]);
      canvas.drawLine(
        Offset(x, zone.cadre.top),
        Offset(x, zone.cadre.bottom),
        Paint()
          ..color = axe
          ..strokeWidth = 1,
      );
    }
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        0,
        0,
        zone.cadre.left + (size.width - zone.cadre.left) * avancee,
        size.height,
      ),
    );
    for (final (i, y) in courbe.scores.indexed) {
      canvas.drawPath(
        _chemin(y),
        Paint()
          ..color = couleurs[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = _epaisseur
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final reperes = moment ?? courbe.x.length - 1;
    for (final (i, y) in courbe.scores.indexed) {
      _point(
        canvas,
        Offset(zone.x(courbe.x[reperes]), zone.y(y[reperes])),
        couleurs[i],
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PeintreCourbes old) =>
      old.courbe != courbe ||
      old.avancee != avancee ||
      old.choisi != choisi ||
      old.zone.cadre != zone.cadre ||
      old.fond != fond ||
      old.style != style;
}
