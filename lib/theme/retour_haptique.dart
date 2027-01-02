/// ============================================================================
/// retour_haptique.dart — Petite vibration quand on appuie sur un bouton.
///
/// Contenu principal :
///  - RetourHaptique.actif / definirActif() : réglage (Hive `settings_box`).
///  - RetourHaptique.vibrer() : vibre si le réglage est activé.
///  - RetourHaptique.basculer() : vibration et son d'un interrupteur.
///  - EncreHaptique : effet d'encre du thème, qui vibre et sonne quand l'appui
///    est validé. Couvre d'un coup tous les boutons, listes et menus.
///
/// Un interrupteur ou une case touchés directement n'ont pas d'encre : leur
/// `onChanged` appelle basculer().
/// ============================================================================
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'effets_sonores.dart';

abstract final class RetourHaptique {
  static final Stopwatch _depuisVibration = Stopwatch();

  static bool get actif =>
      Hive.box('settings_box').get('retourHaptique', defaultValue: false) ==
      true;

  static Future<void> definirActif(bool valeur) =>
      Hive.box('settings_box').put('retourHaptique', valeur);

  /// Un même appui peut arriver deux fois (ligne et interrupteur) : une seule
  /// vibration.
  static void vibrer() {
    if (!actif) return;
    if (_depuisVibration.isRunning &&
        _depuisVibration.elapsedMilliseconds < 50) {
      return;
    }
    _depuisVibration
      ..reset()
      ..start();
    HapticFeedback.lightImpact();
  }

  /// Interrupteur ou case à cocher.
  static void basculer() {
    vibrer();
    Sons.jouer(Son.interrupteur);
  }
}

/// Même encre que Flutter par défaut, avec la vibration et le son en plus.
class EncreHaptique extends InteractiveInkFeatureFactory {
  const EncreHaptique();

  static InteractiveInkFeatureFactory get _encre =>
      defaultTargetPlatform == TargetPlatform.android && !kIsWeb
      ? InkSparkle.splashFactory
      : InkRipple.splashFactory;

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    final appui = _AppuiHaptique(
      controller: controller,
      referenceBox: referenceBox,
      color: color,
      customBorder: customBorder,
      onRemoved: onRemoved,
    );
    appui._encre = _encre.create(
      controller: controller,
      referenceBox: referenceBox,
      position: position,
      color: color,
      textDirection: textDirection,
      containedInkWell: containedInkWell,
      rectCallback: rectCallback,
      borderRadius: borderRadius,
      customBorder: customBorder,
      radius: radius,
      onRemoved: appui._encreTerminee,
    );
    return appui;
  }
}

/// Un appui en cours : ne dessine rien, transmet tout à la vraie encre.
class _AppuiHaptique extends InteractiveInkFeature {
  _AppuiHaptique({
    required super.controller,
    required super.referenceBox,
    required super.color,
    super.customBorder,
    super.onRemoved,
  });

  late final InteractiveInkFeature _encre;
  bool _encreActive = true;
  bool _appuiFini = false;

  /// L'encre peut s'effacer avant que le doigt se lève (appui prolongé) :
  /// l'appui reste alors suivi jusqu'à sa fin, sinon il ne vibrerait pas.
  void _encreTerminee() {
    if (!_encreActive) return;
    _encreActive = false;
    if (_appuiFini) dispose();
  }

  void _finir(VoidCallback finEncre) {
    _appuiFini = true;
    _encreActive ? finEncre() : dispose();
  }

  @override
  void confirm() {
    RetourHaptique.vibrer();
    Sons.jouer(Son.bouton);
    _finir(_encre.confirm);
  }

  @override
  void cancel() => _finir(_encre.cancel);

  @override
  set color(Color value) {
    super.color = value;
    if (_encreActive) _encre.color = value;
  }

  @override
  set customBorder(ShapeBorder? value) {
    super.customBorder = value;
    if (_encreActive) _encre.customBorder = value;
  }

  @override
  void dispose() {
    if (_encreActive) {
      _encreActive = false;
      _encre.dispose();
    }
    super.dispose();
  }

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {}
}
