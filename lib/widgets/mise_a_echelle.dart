/// ============================================================================
/// mise_a_echelle.dart — Adapte toute l'interface à la taille de l'écran.
///
/// Contenu principal :
///  - MiseAEchelle.facteur() : agrandissement ou réduction pour un écran.
///  - MiseAEchelle.build() : dessine l'app à la taille de référence
///    (AppSizes.ecranReference), puis l'agrandit ou la réduit.
///  - _bords() : bord de sécurité en haut et en bas, sur téléphone.
///
/// Placé une seule fois, dans MaterialApp.builder : pages, fenêtres et menus
/// n'ont pas à s'occuper de la taille de l'écran.
/// ============================================================================
library;

import 'dart:math';
import 'dart:ui' show DisplayFeature;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_dimensions.dart';

class MiseAEchelle extends StatelessWidget {
  final Widget child;
  final double facteurTexte; // réglage de l'application

  const MiseAEchelle({
    super.key,
    this.facteurTexte = 1,
    required this.child,
  });

  /// Le côté le plus juste décide : la page a toujours au moins la place de
  /// l'écran de référence. Limité pour rester lisible en écran partagé.
  static double facteur(Size ecran) => max(
    AppSizes.echelleMin,
    min(
      ecran.width / AppSizes.ecranReference.width,
      ecran.height / AppSizes.ecranReference.height,
    ),
  );

  /// Au moins [AppSizes.bordSecurite], même quand les barres sont cachées.
  static EdgeInsets _bords(EdgeInsets marges) =>
      switch (defaultTargetPlatform) {
        TargetPlatform.android || TargetPlatform.iOS => marges.copyWith(
          top: max(marges.top, AppSizes.bordSecurite),
          bottom: max(marges.bottom, AppSizes.bordSecurite),
        ),
        _ => marges,
      };

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final f = facteur(media.size);
    final taille = media.size / f;
    return MediaQuery(
      data: media.copyWith(
        size: taille,
        textScaler: facteurTexte == 1
            ? media.textScaler
            : EchelleTexte(media.textScaler, facteurTexte),
        devicePixelRatio: media.devicePixelRatio * f,
        // Clavier, encoche et barres du téléphone gardent leur vraie taille
        padding: media.viewInsets.bottom > 0
            ? _bords(media.padding / f).copyWith(
                bottom: media.padding.bottom / f, // déjà au-dessus du clavier
              )
            : _bords(media.padding / f),
        viewPadding: _bords(media.viewPadding / f),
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

/// Taille choisie dans l'application, en plus de celle du téléphone.
class EchelleTexte extends TextScaler {
  final TextScaler telephone;
  final double facteur;

  const EchelleTexte(this.telephone, this.facteur);

  @override
  double scale(double fontSize) => telephone.scale(fontSize * facteur);

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => telephone.textScaleFactor * facteur;

  @override
  bool operator ==(Object other) =>
      other is EchelleTexte &&
      other.telephone == telephone &&
      other.facteur == facteur;

  @override
  int get hashCode => Object.hash(telephone, facteur);
}
