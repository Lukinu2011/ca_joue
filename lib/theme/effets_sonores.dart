/// ============================================================================
/// effets_sonores.dart — Petits sons des boutons et des parties.
///
/// Contenu principal :
///  - Son : les sons, du moins au plus important.
///  - Sons.volume / definirVolume() : réglage en % (Hive `settings_box`).
///  - Sons.preparer() : charge les sons au démarrage.
///  - Sons.deplier() : menu ou liste qui s'ouvre ou se ferme.
///  - Sons.jouer() : joue un son ; un seul par action, le plus important.
///
/// Les boutons sonnent par l'encre du thème (`EncreHaptique`). Fichiers
/// assets/sons/ préparés par outils/sons.py depuis des sons libres (CC0).
/// ============================================================================
library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Chaque nom est celui d'un fichier. ORDRE : valider un pli appuie sur un
/// bouton, ajoute des points et peut faire gagner ; seul le dernier s'entend.
/// bouton : tous les boutons sans son à eux. jeu : boutons qui font avancer la
/// partie (atout, annonces, plis, blind).
enum Son {
  bouton,
  menuFerme,
  menuOuvert,
  interrupteur,
  jeu,
  tour,
  annulation,
  pomme,
  points,
  annonce,
  match,
  erreur,
  victoire,
}

abstract final class Sons {
  static const int volumeMax = 100, volumeInitial = 70;
  static const int pasVolume = 10;

  static final Map<Son, AudioPlayer> _lecteurs = {};
  static Son? _attente;

  /// Reçoit le son choisi ; null (tests, sons pas encore prêts) : silence.
  @visibleForTesting
  static void Function(Son son)? sortie;

  /// 0 : désactivé.
  static int get volume =>
      (Hive.box('settings_box').get('volumeSons', defaultValue: volumeInitial)
              as num)
          .toInt()
          .clamp(0, volumeMax);

  static Future<void> definirVolume(int valeur) =>
      Hive.box('settings_box').put('volumeSons', valeur);

  /// Sans son disponible sur l'appareil, l'application marche en silence.
  static Future<void> preparer() async {
    sortie = _lancer;
    try {
      // Sons du système : muets en mode silencieux, sans couper la musique
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.assistanceSonification,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
        ),
      );
    } catch (e) {
      debugPrint('Sons : $e');
    }
    await Future.wait(Son.values.map(_charger));
  }

  static Future<void> _charger(Son son) async {
    try {
      // Sans suivi de la position, qui redessinerait l'écran en continu
      final lecteur = AudioPlayer()..positionUpdater = null;
      await lecteur.setPlayerMode(PlayerMode.lowLatency);
      await lecteur.setReleaseMode(ReleaseMode.stop);
      await lecteur.setSource(AssetSource('sons/${son.name}.wav'));
      _lecteurs[son] = lecteur;
    } catch (e) {
      debugPrint('Son ${son.name} : $e');
    }
  }

  static void deplier(bool ouvert) =>
      jouer(ouvert ? Son.menuOuvert : Son.menuFerme);

  /// Attend la fin de l'action en cours pour ne garder qu'un son.
  static void jouer(Son son) {
    if (sortie == null || volume == 0) return;
    final attente = _attente;
    if (attente == null) {
      Timer.run(() {
        final choisi = _attente!;
        _attente = null;
        sortie?.call(choisi);
      });
    }
    if (attente == null || son.index > attente.index) _attente = son;
  }

  static Future<void> _lancer(Son son) async {
    final lecteur = _lecteurs[son];
    if (lecteur == null) return;
    // L'oreille entend mal les écarts quand le son est fort
    final force = volume / volumeMax;
    try {
      await lecteur.stop();
      await lecteur.setVolume(force * force);
      await lecteur.resume();
    } catch (e) {
      debugPrint('Son ${son.name} : $e');
    }
  }
}
