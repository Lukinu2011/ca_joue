/// ============================================================================
/// Page_Jass_game.dart — Partie de Jass en cours.
///
/// Contenu principal :
///  - Page_Jass_game.peutcharger() : existe-t-il une partie sauvegardée ?
///  - donneesObjectif() / appliquerObjectif() / lignesObjectif()
///  - sauvegarderConfig() : mémorise la configuration après un chargement.
///
/// Règles, affichage et disposition : pages/commun/etat_jeu_equipes.dart.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/ordre_atout.dart';
import '../../widgets/sauvegardes.dart';
import '../commun/etat_jeu_equipes.dart';
import 'Page_Jass_setup.dart';

class Page_Jass_game extends StatefulWidget {
  final bool ouvrirchargementauto;
  final String nompartie;
  final String objectif;
  final String nomequipe1;
  final String nomequipe2;
  final List<Map<String, String>> joueurequipe1;
  final List<Map<String, String>> joueurequipe2;
  final OrdreAtout? atout;

  const Page_Jass_game({
    super.key,
    required this.nompartie,
    required this.objectif,
    required this.nomequipe1,
    required this.nomequipe2,
    required this.joueurequipe1,
    required this.joueurequipe2,
    this.ouvrirchargementauto = false,
    this.atout,
  });

  static Future<bool> peutcharger() =>
      aDesSauvegardes(ClesSauvegarde.partie('jass'));

  @override
  State<Page_Jass_game> createState() => _Page_Jass_gameState();
}

class _Page_Jass_gameState extends EtatJeuEquipes<Page_Jass_game> {
  late String _objectif = widget.objectif;

  @override
  String get mode => 'jass';
  @override
  String get titrePartie => context.l10n.partiedejass;
  @override
  String get texteObjectif1 => _objectif;
  @override
  String get texteObjectif2 => _objectif;
  @override
  bool get objectifsSepares => false;

  @override
  Map<String, String> donneesObjectif() => {'objectif': _objectif};

  @override
  void appliquerObjectif(Map<String, dynamic> data) =>
      _objectif = data['objectif'] ?? _objectif;

  @override
  List<String> lignesObjectif(Map<String, dynamic> data) {
    final o = (data['objectif'] ?? '').toString();
    return ['${context.l10n.objectif}: ${o.isEmpty ? 1000 : o} ${context.l10n.pts}'];
  }

  @override
  ConfigEquipes get config => ConfigEquipes(
    nompartie: widget.nompartie,
    nomequipe1: widget.nomequipe1,
    nomequipe2: widget.nomequipe2,
    joueurequipe1: widget.joueurequipe1,
    joueurequipe2: widget.joueurequipe2,
    chargementAuto: widget.ouvrirchargementauto,
    atout: widget.atout,
  );

  @override
  Future<void> sauvegarderConfig({
    required String nompartie,
    required String nomequipe1,
    required String nomequipe2,
    required List<Map<String, String>> joueurequipe1,
    required List<Map<String, String>> joueurequipe2,
  }) => Page_Jass_setup.sauvegarderlaconfigauto(
    nompartie: nompartie,
    objectif: _objectif,
    nomequipe1: nomequipe1,
    nomequipe2: nomequipe2,
    joueurequipe1: joueurequipe1,
    joueurequipe2: joueurequipe2,
    atoutAntiHoraire: atoutAntiHoraire,
  );

  @override
  Widget construirePageConfig() => const Page_Jass_setup();
}
