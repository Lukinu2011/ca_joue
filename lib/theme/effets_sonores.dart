/// ============================================================================
/// effets_sonores.dart — Petits sons des boutons et des parties.
///
/// Contenu principal :
///  - Son : les sons, du moins au plus important.
///  - Sons.volume / definirVolume() : réglage en % (Hive `settings_box`).
///  - Sons.preparer() : charge les sons au démarrage.
///  - Sons.deplier() : ligne qui se déplie ou se replie.
///  - Sons.jouer() : joue un son ; un seul par action, le plus important.
///
/// Les boutons sonnent par l'encre du thème (`EncreHaptique`). Fichiers
/// assets/sons/ préparés par outils/sons.py depuis des sons libres (CC0).
/// ============================================================================
library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Un son par élément, chacun avec son fichier : pour en changer un, modifier
/// sa ligne dans outils/sons.py. ORDRE : valider un pli appuie sur un bouton,
/// ajoute des points et peut faire gagner ; seul le dernier s'entend.
/// bouton : tous les boutons sans son à eux.
enum Son {
  bouton,
  menuAccueil,
  parametres,
  commencer,
  sauvegarder,
  charger,
  graphique,
  uniteGraphique,
  historique,
  regles,
  table,
  terminer,
  quitter,
  refuser,
  confirmer,
  liste,
  menuPartie,
  voletFerme,
  voletOuvert,
  interrupteur,
  atout,
  ouvrirAnnonces,
  choixAnnonce,
  dernierPli,
  blind,
  plisRams,
  equipeComptage,
  carteComptage,
  chibrer,
  tourSuivant,
  annulation,
  retourTour,
  pomme,
  pointPomme,
  tourRams,
  pli,
  finComptage,
  pointsSpeciaux,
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
    // Fichiers identiques : un seul lecteur, le démarrage reste léger
    final pareils = <String, List<Son>>{};
    for (final son in Son.values) {
      try {
        final octets = await rootBundle.load('assets/${_fichier(son)}');
        final contenu = String.fromCharCodes(Uint8List.sublistView(octets));
        pareils.putIfAbsent(contenu, () => []).add(son);
      } catch (e) {
        debugPrint('Son ${son.name} : $e');
      }
    }
    await Future.wait(pareils.values.map(_charger));
  }

  static String _fichier(Son son) => 'sons/${son.name}.wav';

  static Future<void> _charger(List<Son> sons) async {
    try {
      // Sans suivi de la position, qui redessinerait l'écran en continu
      final lecteur = AudioPlayer()..positionUpdater = null;
      await lecteur.setPlayerMode(PlayerMode.lowLatency);
      await lecteur.setReleaseMode(ReleaseMode.stop);
      await lecteur.setSource(AssetSource(_fichier(sons.first)));
      for (final son in sons) {
        _lecteurs[son] = lecteur;
      }
    } catch (e) {
      debugPrint('Son ${sons.first.name} : $e');
    }
  }

  static void deplier(bool ouvert) =>
      jouer(ouvert ? Son.voletOuvert : Son.voletFerme);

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
