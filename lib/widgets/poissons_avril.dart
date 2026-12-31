/// ============================================================================
/// poissons_avril.dart — Poissons qui nagent sur l'accueil le 1er avril.
///
/// Contenu principal :
///  - PoissonsAvril : poissons derrière [child] ; en toucher un le fait fuir.
///
/// Les autres jours, seulement [child].
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../l10n/l10n_ext.dart';
import '../models/premier_avril.dart';
import '../theme/app_colors.dart';
import 'messages.dart';

typedef _Poisson = ({
  double hauteur, // part de l'écran
  double taille,
  double depart, // part de la traversée
  int tours, // traversées par boucle
  bool versLaDroite,
  Color couleur,
});

class PoissonsAvril extends StatefulWidget {
  final Widget child;

  const PoissonsAvril({super.key, required this.child});

  @override
  State<PoissonsAvril> createState() => _PoissonsAvrilState();
}

class _PoissonsAvrilState extends State<PoissonsAvril>
    with SingleTickerProviderStateMixin {
  static const Duration _boucle = Duration(seconds: 40);
  static const List<_Poisson> _poissons = [
    (hauteur: .04, taille: 34, depart: .15, tours: 3, versLaDroite: true, couleur: AppColors.poissonOrange),
    (hauteur: .2, taille: 24, depart: .7, tours: 4, versLaDroite: false, couleur: AppColors.poissonBleu),
    (hauteur: .42, taille: 40, depart: .4, tours: 2, versLaDroite: true, couleur: AppColors.poissonVert),
    (hauteur: .6, taille: 28, depart: .1, tours: 3, versLaDroite: false, couleur: AppColors.poissonRose),
    (hauteur: .76, taille: 36, depart: .85, tours: 2, versLaDroite: false, couleur: AppColors.poissonOrange),
    (hauteur: .9, taille: 30, depart: .55, tours: 4, versLaDroite: true, couleur: AppColors.poissonBleu),
  ];

  late final AnimationController _temps = AnimationController(
    vsync: this,
    duration: _boucle,
  );
  final Set<int> _enfuis = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Animations réduites dans le téléphone : poissons immobiles
    final nage = PremierAvril.actif && !MediaQuery.disableAnimationsOf(context);
    if (nage && !_temps.isAnimating) _temps.repeat();
    if (!nage) _temps.stop();
  }

  @override
  void dispose() {
    _temps.dispose();
    super.dispose();
  }

  void _toucher(int i) {
    setState(() => _enfuis.add(i));
    afficherSucces(context, context.l10n.poissondavril);
  }

  Widget _buildPoisson(int i, Size zone) {
    final p = _poissons[i];
    final part = (p.depart + _temps.value * p.tours) % 1;
    // De bord à bord, en entrant et en sortant complètement
    final x = part * (zone.width + p.taille * 2) - p.taille * 1.5;
    final y = p.hauteur * (zone.height - p.taille) + 6 * sin(part * 6 * pi);
    return Positioned(
      left: p.versLaDroite ? x : zone.width - x - p.taille,
      top: y,
      child: AnimatedScale(
        scale: _enfuis.contains(i) ? 0 : 1,
        duration: const Duration(milliseconds: 300),
        child: GestureDetector(
          onTap: () => _toucher(i),
          child: Transform.flip(
            flipX: !p.versLaDroite,
            child: ExcludeSemantics(
              child: FaIcon(
                FontAwesomeIcons.fish,
                size: p.taille,
                color: p.couleur,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBanc() => LayoutBuilder(
    builder: (context, zone) => AnimatedBuilder(
      animation: _temps,
      builder: (context, _) => Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (var i = 0; i < _poissons.length; i++)
            _buildPoisson(i, zone.biggest),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => !PremierAvril.actif
      ? widget.child
      : Stack(
          children: [
            Positioned.fill(child: _buildBanc()),
            widget.child,
          ],
        );
}
