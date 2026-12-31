/// ============================================================================
/// gestionnaire_comptes.dart — Accès aux données Hive (comptes et parties).
///
/// Contenu principal :
///  - sauvegarderCompte() / trouverJoueurParId() / recupererTousLesComptes() / supprimerCompte().
///  - enregistrerPartie() / recupererToutesLesParties() / supprimerPartie().
///  - revisionParties / revisionComptes : changent avec les données.
///  - recupererTousLesComptesAvecStats() / trouverJoueurParIdAvecStats().
///  - recupererTousLesJoueursAvecStats() : comptes + invités (affichage seulement).
/// ============================================================================
library;

import 'package:hive_flutter/hive_flutter.dart';
import 'calcul_pins.dart';
import 'compte_joueur.dart';
import 'partie_enregistree.dart';
import 'partie_stat.dart';

class GestionComptes {
  static final _box = Hive.box('comptes_box');

  /// Box des parties complètes (à ouvrir dans main.dart)
  static final _boxParties = Hive.box('parties_box');

  // ================= COMPTES =================

  /// Change à chaque compte modifié (pins choisis).
  static int revisionComptes = 0;

  static Future<void> sauvegarderCompte(CompteJoueur compte) async {
    await _box.put(compte.id, compte.toMap());
    revisionComptes++;
  }

  /// Compte "brut" : ne contient que les anciennes statistiques déjà
  /// sauvegardées dans le compte (avant le passage aux parties complètes).
  /// À utiliser pour modifier / re-sauvegarder un compte.
  static CompteJoueur? trouverJoueurParId(String id) {
    final valeur = _box.get(id);
    if (valeur == null) return null;
    return CompteJoueur.fromMap(Map<dynamic, dynamic>.from(valeur as Map));
  }

  static List<CompteJoueur> recupererTousLesComptes() {
    return _box.values.map((valeur) {
      return CompteJoueur.fromMap(Map<dynamic, dynamic>.from(valeur as Map));
    }).toList();
  }

  // ================= PARTIES =================

  /// Change à chaque partie ajoutée ou supprimée (calcul des pins).
  static int revisionParties = 0;

  /// Sauvegarde une partie complète. Les stats seront décomposées plus tard.
  static Future<void> enregistrerPartie(PartieEnregistree partie) async {
    await CalculPins.suivreEnregistrement(partie, () async {
      await _boxParties.put(partie.id, partie.toMap());
      revisionParties++;
    });
  }

  static List<PartieEnregistree> recupererToutesLesParties() {
    return _boxParties.values
        .map((v) => PartieEnregistree.fromMap(Map<dynamic, dynamic>.from(v as Map)))
        .toList();
  }

  static Future<void> supprimerPartie(String partieId) async {
    await _boxParties.delete(partieId);
    revisionParties++;
  }

  // ================= STATISTIQUES (décomposées) =================

  /// Comptes + invités (joueurs sans compte, regroupés par nom) avec leurs
  /// statistiques reconstruites à partir des parties.
  /// ⚠️ Pour l'affichage uniquement : ne pas re-sauvegarder ces objets.
  ///
  /// [parties] : seulement celles-ci (déjà filtrées) ; [garderAncienne] : la
  /// même chose pour les statistiques d'avant les parties complètes.
  static List<CompteJoueur> recupererTousLesJoueursAvecStats({
    List<PartieEnregistree>? parties,
    bool Function(PartieStat stat)? garderAncienne,
  }) {
    final comptes = recupererTousLesComptes();
    parties ??= recupererToutesLesParties();
    if (garderAncienne != null) {
      for (final c in comptes) {
        for (final stats in [c.partiesJass, c.partiesMise, c.partiesPomme]) {
          stats.removeWhere((s) => !garderAncienne(s));
        }
      }
    }
    for (final c in comptes) {
      _appliquerParties(c, parties);
    }

    final invites = <String, CompteJoueur>{};
    final partiesDejaVues = <String, Set<String>>{};
    for (final p in parties) {
      for (final j in p.tousLesJoueurs) {
        if (!j.estInvite) continue;
        final String nom = j.nom.trim().isEmpty ? 'Invité' : j.nom.trim();
        final String cle = nom.toLowerCase();
        // Deux invités du même nom dans une même partie : comptés une fois
        if (!(partiesDejaVues[cle] ??= <String>{}).add(p.id)) continue;
        final stat = p.statPour(j.id);
        if (stat == null) continue;
        final invite = invites.putIfAbsent(
          cle,
          () => CompteJoueur(
            id: 'invite:$cle',
            prenom: nom,
            nom: '',
            estInvite: true,
          ),
        );
        _ajouterStat(invite, p.mode, stat);
      }
    }
    for (final invite in invites.values) {
      _trierParties(invite);
    }
    return [...comptes, ...invites.values];
  }

  static void _ajouterStat(CompteJoueur compte, String mode, PartieStat stat) {
    switch (mode) {
      case 'mise':
        compte.partiesMise.add(stat);
        break;
      case 'pomme':
        compte.partiesPomme.add(stat);
        break;
      case 'rams':
        compte.partiesRams.add(stat);
        break;
      default:
        compte.partiesJass.add(stat);
    }
  }

  static void _trierParties(CompteJoueur compte) {
    compte.partiesJass.sort((a, b) => a.dateInt.compareTo(b.dateInt));
    compte.partiesMise.sort((a, b) => a.dateInt.compareTo(b.dateInt));
    compte.partiesPomme.sort((a, b) => a.dateInt.compareTo(b.dateInt));
    compte.partiesRams.sort((a, b) => a.dateInt.compareTo(b.dateInt));
  }

  static void _appliquerParties(
    CompteJoueur compte,
    List<PartieEnregistree> parties,
  ) {
    for (final p in parties) {
      final stat = p.statPour(compte.id);
      if (stat == null) continue;
      _ajouterStat(compte, p.mode, stat);
    }
    _trierParties(compte);
  }

  static Future<void> supprimerCompte(String id) async {  await _box.delete(id);}
}