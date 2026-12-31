/// ============================================================================
/// lieu.dart — Où une partie a été jouée.
///
/// Contenu principal :
///  - Lieu : position ; memeQue() : moins de 50 m d'écart.
///  - LieuJoue.regrouper() : parties rassemblées par lieu.
///  - nomDuLieu() : nom choisi, sinon « Lieu 2 ».
///  - NomsLieux : noms donnés aux lieux (Hive `settings_box`).
/// ============================================================================
library;

import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';

import '../l10n/l10n_ext.dart';
import '../partie_enregistree.dart';

class Lieu {
  /// Deux positions plus proches sont le même lieu, en mètres.
  static const double ecartMax = 50;

  final double latitude;
  final double longitude;

  const Lieu(this.latitude, this.longitude);

  /// Distance en mètres, à vol d'oiseau.
  double distance(Lieu autre) {
    const rayonTerre = 6371000.0;
    double rad(double degres) => degres * pi / 180;
    final dLat = rad(autre.latitude - latitude);
    final dLon = rad(autre.longitude - longitude);
    final a =
        pow(sin(dLat / 2), 2) +
        cos(rad(latitude)) * cos(rad(autre.latitude)) * pow(sin(dLon / 2), 2);
    return 2 * rayonTerre * asin(min(1, sqrt(a)));
  }

  bool memeQue(Lieu autre) => distance(autre) <= ecartMax;

  /// Cinq décimales : environ un mètre.
  List<double> toJson() => [
    for (final v in [latitude, longitude]) (v * 1e5).round() / 1e5,
  ];

  /// null : position non enregistrée.
  static Lieu? fromJson(dynamic json) => json is List && json.length == 2
      ? Lieu((json[0] as num).toDouble(), (json[1] as num).toDouble())
      : null;
}

/// Un lieu et les parties qui y ont été jouées, de la plus récente à la plus
/// ancienne. Sa position est celle de la première partie.
class LieuJoue {
  final Lieu lieu;
  final List<PartieEnregistree> parties = [];

  LieuJoue(this.lieu);

  /// Les lieux où l'on a le plus joué en premier.
  static List<LieuJoue> regrouper(Iterable<PartieEnregistree> parties) {
    final lieux = <LieuJoue>[];
    final ordre = [...parties]..sort((a, b) => a.dateInt.compareTo(b.dateInt));
    for (final p in ordre) {
      final lieu = p.lieu;
      if (lieu == null) continue;
      var joue = lieux.where((l) => l.lieu.memeQue(lieu)).firstOrNull;
      if (joue == null) lieux.add(joue = LieuJoue(lieu));
      joue.parties.insert(0, p);
    }
    return lieux..sort((a, b) => b.parties.length.compareTo(a.parties.length));
  }
}

/// [lieux] : ceux de toutes les parties, pour garder les mêmes numéros partout.
String nomDuLieu(AppLocalizations l, List<LieuJoue> lieux, int i) =>
    NomsLieux.pour(lieux[i].lieu) ?? l.lieunumero(i + 1);

abstract final class NomsLieux {
  static const String _cle = 'nomsLieux';
  static Box get _box => Hive.box('settings_box');

  static List<({Lieu lieu, String nom})> get _tous => [
    for (final e in (_box.get(_cle) as List?) ?? const [])
      if (Lieu.fromJson((e as Map)['lieu']) case final lieu?)
        (lieu: lieu, nom: e['nom'].toString()),
  ];

  /// null : pas de nom.
  static String? pour(Lieu lieu) =>
      _tous.where((n) => n.lieu.memeQue(lieu)).firstOrNull?.nom;

  /// Un nom vide efface l'ancien.
  static Future<void> definir(Lieu lieu, String nom) => _box.put(_cle, [
    for (final n in _tous)
      if (!n.lieu.memeQue(lieu)) {'lieu': n.lieu.toJson(), 'nom': n.nom},
    if (nom.trim().isNotEmpty) {'lieu': lieu.toJson(), 'nom': nom.trim()},
  ]);
}
