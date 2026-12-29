/// ============================================================================
/// Page_Mise_game.dart — Partie de Mise en cours.
///
/// Contenu principal :
///  - Page_Mise_game.peutcharger() : existe-t-il une partie sauvegardée ?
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
import 'Page_Mise_setup.dart';

class Page_Mise_game extends StatefulWidget {
  final bool ouvrirchargementauto;
  final String nompartie;
  final String objectif1;
  final String objectif2;
  final String nomequipe1;
  final String nomequipe2;
  final List<Map<String, String>> joueurequipe1;
  final List<Map<String, String>> joueurequipe2;
  final OrdreAtout? atout;

  const Page_Mise_game({
    super.key,
    required this.nompartie,
    required this.objectif1,
    required this.objectif2,
    required this.nomequipe1,
    required this.nomequipe2,
    required this.joueurequipe1,
    required this.joueurequipe2,
    this.ouvrirchargementauto = false,
    this.atout,
  });

  static Future<bool> peutcharger() =>
      aDesSauvegardes(ClesSauvegarde.partie('mise'));

  @override
  State<Page_Mise_game> createState() => _Page_Mise_gameState();
}

class _Page_Mise_gameState extends EtatJeuEquipes<Page_Mise_game> {
  late String _objectif1 = widget.objectif1;
  late String _objectif2 = widget.objectif2;

  @override
  String get mode => 'mise';
  @override
  String get titrePartie => context.l10n.partiedemise;
  @override
  String get texteObjectif1 => _objectif1;
  @override
  String get texteObjectif2 => _objectif2;
  @override
  bool get objectifsSepares => true;

  @override
  Map<String, String> donneesObjectif() => {
    'objectif1': _objectif1,
    'objectif2': _objectif2,
  };

  @override
  void appliquerObjectif(Map<String, dynamic> data) {
    _objectif1 = data['objectif1'] ?? _objectif1;
    _objectif2 = data['objectif2'] ?? _objectif2;
  }

  @override
  List<String> lignesObjectif(Map<String, dynamic> data) {
    final l = context.l10n;
    String ligne(int i, String equipe) {
      final o = (data['objectif$i'] ?? '').toString();
      return '${l.objectif} $equipe : ${o.isEmpty ? 1000 : o} ${l.pts}';
    }

    return [ligne(1, l.equipe1), ligne(2, l.equipe2)];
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
  }) => Page_Mise_setup.sauvegarderlaconfigauto(
    nompartie: nompartie,
    objectif1: _objectif1,
    objectif2: _objectif2,
    nomequipe1: nomequipe1,
    nomequipe2: nomequipe2,
    joueurequipe1: joueurequipe1,
    joueurequipe2: joueurequipe2,
    atoutAntiHoraire: atoutAntiHoraire,
  );

  @override
  Widget construirePageConfig() => const Page_Mise_setup();
}
