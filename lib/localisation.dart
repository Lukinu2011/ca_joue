/// ============================================================================
/// localisation.dart — Position du téléphone pendant une partie.
///
/// Contenu principal :
///  - Localisation.activer() : demande l'autorisation, puis active le réglage.
///  - Localisation.preparer() : cherche la position au début d'une partie,
///    sans faire attendre.
///  - Localisation.lire() : position trouvée, au moment d'enregistrer.
///
/// Réglage désactivé au départ. La position n'est écrite que dans la partie
/// enregistrée ; l'app ne l'envoie nulle part.
/// ============================================================================
library;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/lieu.dart';

enum ResultatActivation { active, refusee, gpsEteint }

abstract final class Localisation {
  static const String _cle = 'enregistrerLieux';

  /// Moins précis : impossible de reconnaître un lieu à 50 m.
  static const double _precisionMin = 150;
  static const Duration _attenteMax = Duration(seconds: 3);

  static Future<Lieu?>? _recherche;

  /// Remplacée dans les tests.
  @visibleForTesting
  static Future<Lieu?> Function() chercher = _chercher;

  static bool get active =>
      Hive.box('settings_box').get(_cle, defaultValue: false) == true;

  static Future<void> desactiver() {
    _recherche = null;
    return Hive.box('settings_box').put(_cle, false);
  }

  static Future<ResultatActivation> activer() async {
    try {
      if (!await _autorisee(demander: true)) return ResultatActivation.refusee;
      if (!await Geolocator.isLocationServiceEnabled()) {
        return ResultatActivation.gpsEteint;
      }
    } catch (e) {
      debugPrint('Localisation : $e');
      return ResultatActivation.refusee;
    }
    await Hive.box('settings_box').put(_cle, true);
    return ResultatActivation.active;
  }

  static Future<bool> _autorisee({bool demander = false}) async {
    var droit = await Geolocator.checkPermission();
    if (demander && droit == LocationPermission.denied) {
      droit = await Geolocator.requestPermission();
    }
    return droit == LocationPermission.always ||
        droit == LocationPermission.whileInUse;
  }

  static void preparer() => _recherche = active ? _sansErreur() : null;

  /// Une panne de position ne doit jamais empêcher d'enregistrer la partie.
  static Future<Lieu?> _sansErreur() async {
    try {
      return await chercher();
    } catch (e) {
      debugPrint('Localisation : $e');
      return null;
    }
  }

  /// null : réglage désactivé, ou position introuvable. N'attend pas longtemps.
  static Future<Lieu?> lire() async {
    if (!active) return null;
    if (_recherche == null) preparer();
    final lieu = await _recherche!.timeout(_attenteMax, onTimeout: () => null);
    if (lieu == null) _recherche = null; // à chercher de nouveau
    return lieu;
  }

  static Future<Lieu?> _chercher() async {
    try {
      if (!await _autorisee()) return null;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 30),
        ),
      );
      return p.accuracy > _precisionMin ? null : Lieu(p.latitude, p.longitude);
    } catch (e) {
      debugPrint('Localisation : $e');
      return null;
    }
  }
}
