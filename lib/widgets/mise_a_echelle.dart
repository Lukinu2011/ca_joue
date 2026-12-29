/// ============================================================================
/// mise_a_echelle.dart — Adapte toute l'interface à la taille de l'écran.
///
/// Contenu principal :
///  - MiseAEchelle.facteur() : agrandissement ou réduction pour un écran.
///  - MiseAEchelle.build() : dessine l'app à la taille de référence
///    (AppSizes.ecranReference), puis l'agrandit ou la réduit.
///
/// Placé une seule fois, dans MaterialApp.builder : pages, fenêtres et menus
/// n'ont pas à s'occuper de la taille de l'écran.
/// ============================================================================
library;

import 'dart:math';
import 'dart:ui' show DisplayFeature;

import 'package:flutter/material.dart';

import '../theme/app_dimensions.dart';

class MiseAEchelle extends StatelessWidget {
  final Widget child;

  const MiseAEchelle({super.key, required this.child});

  /// Le côté le plus juste décide : la page a toujours au moins la place de
  /// l'écran de référence. Limité pour rester lisible en écran partagé.
  static double facteur(Size ecran) => max(
    AppSizes.echelleMin,
    min(
      ecran.width / AppSizes.ecranReference.width,
      ecran.height / AppSizes.ecranReference.height,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final f = facteur(media.size);
    final taille = media.size / f;
    return MediaQuery(
      data: media.copyWith(
        size: taille,
        devicePixelRatio: media.devicePixelRatio * f,
        // Clavier, encoche et barres du téléphone gardent leur vraie taille
        padding: media.padding / f,
        viewPadding: media.viewPadding / f,
        viewInsets: media.viewInsets / f,
        systemGestureInsets: media.systemGestureInsets / f,
        displayFeatures: [
          for (final d in media.displayFeatures)
            DisplayFeature(
              bounds: Rect.fromLTRB(
                d.bounds.left / f,
                d.bounds.top / f,
                d.bounds.right / f,
                d.bounds.bottom / f,
              ),
              type: d.type,
              state: d.state,
            ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox.fromSize(size: taille, child: child),
      ),
    );
  }
}
