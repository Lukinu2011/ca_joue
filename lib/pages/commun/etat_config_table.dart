/// ============================================================================
/// etat_config_table.dart — Préparation d'un jeu sans équipes (Pomme, Ram's).
///
/// Contenu principal :
///  - construireBoutonTable() / _ouvrirTable() : joueurs autour de la table.
///  - _completer() : joueurs manquants au lancement.
///  - avantDeCommencer() : qui a la blind (ou le plot) en premier.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/invites.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../../widgets/jeu_equipes/ordre_atout.dart';
import 'etat_config_partie.dart';

abstract class EtatConfigTable<T extends StatefulWidget>
    extends EtatConfigPartie<T> {
  /// Dans l'ordre de la table.
  List<Map<String, String>> joueurs = [];
  bool antiHoraire = false;

  /// Ram's : on désigne celui qui a la carte du plot.
  bool get plot => false;

  /// Places de la table quand elle est vide.
  int get placesMin => 3;

  /// Désigné au lancement (blind, ou plot si [plot]) ; null : pas de suivi.
  String? idDesigne;

  @override
  List<List<Map<String, String>>> get listesJoueurs => [joueurs];
  /// Les joueurs manquants sont demandés au lancement.
  @override
  bool get peutCommencer => true;

  static const int _joueursMin = 2, _joueursMax = 7;

  /// `false` si la fenêtre est annulée.
  Future<bool> _ouvrirTable({bool lancement = false}) async {
    final choix = await dialogueBlind(
      context,
      mode: mode,
      joueurs: joueurs,
      antiHoraire: antiHoraire,
      idBlind: idDesigne,
      seulementBlind: lancement,
      placesMin: placesMin,
      plot: plot,
      onAjouter: lancement
          ? null
          : (liste, listes, apres) =>
                ajouterJoueur(liste, listes: listes, apres: apres),
    );
    if (choix == null || !mounted) return false;
    setState(() {
      joueurs = choix.joueurs;
      antiHoraire = choix.antiHoraire;
      if (lancement) idDesigne = choix.idBlind;
    });
    return true;
  }

  /// Trop peu de joueurs : invités sans nom, ou choix autour de la table.
  /// `false` si la fenêtre est annulée.
  Future<bool> _completer() async {
    while (joueurs.length < _joueursMin) {
      final choix = await dialogueCompleterTable(
        context,
        minimum: _joueursMin,
        maximum: _joueursMax,
      );
      if (choix == null || !mounted) return false;
      if (choix.nombre case final nombre?) {
        setState(() {
          while (joueurs.length < nombre) {
            joueurs = [...joueurs, inviteGenerique(context.l10n, joueurs)];
          }
        });
      } else {
        // Le nombre est revérifié après la fenêtre
        await _ouvrirTable();
        if (!mounted) return false;
      }
    }
    return true;
  }

  @override
  Future<bool> avantDeCommencer() async =>
      await _completer() && mounted && await _ouvrirTable(lancement: true);

  Widget construireBoutonTable() => OutlinedButton.icon(
    onPressed: () {
      Sons.jouer(Son.table);
      _ouvrirTable();
    },
    icon: Icon(Icons.table_restaurant, size: AppIconSize.md),
    label: Text(
      '${context.l10n.joueurs} (${joueurs.length})',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.button,
    ),
  );
}
