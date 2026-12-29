/// ============================================================================
/// Page_Jass_setup.dart — Préparation d'une partie de Jass.
///
/// Contenu principal :
///  - Page_Jass_setup.sauvegarderlaconfigauto() : mémorise la dernière config.
///  - construireChampsObjectif() : objectif unique.
///  - donneesObjectif() / appliquerObjectif() / lignesObjectif()
///  - construirePartie() : ouvre Page_Jass_game.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../widgets/sauvegardes.dart';
import '../commun/etat_config_equipes.dart';
import 'Page_Jass_game.dart';

class Page_Jass_setup extends StatefulWidget {
  const Page_Jass_setup({super.key});

  static Future<void> sauvegarderlaconfigauto({
    required String nompartie,
    required String objectif,
    required String nomequipe1,
    required String nomequipe2,
    required List<Map<String, String>> joueurequipe1,
    required List<Map<String, String>> joueurequipe2,
    bool atoutAntiHoraire = false,
  }) => ecrireSauvegardeAuto(ClesSauvegarde.config('jass'), {
    'nomSauvegarde': 'Dernière configurations jouée',
    'nompartie': nompartie,
    'objectif': objectif,
    'nomequipe1': nomequipe1,
    'nomequipe2': nomequipe2,
    'joueurequipe1': joueurequipe1,
    'joueurequipe2': joueurequipe2,
    if (atoutAntiHoraire) 'atoutAntiHoraire': true,
    'dateModification': horodatage(),
  });

  @override
  State<Page_Jass_setup> createState() => _Page_Jass_setupState();
}

class _Page_Jass_setupState extends EtatConfigEquipes<Page_Jass_setup> {
  final TextEditingController _objectif = TextEditingController();

  @override
  String get mode => 'jass';
  @override
  String get titre => context.l10n.jass;
  @override
  bool get avecMelange => true;

  @override
  void dispose() {
    _objectif.dispose();
    super.dispose();
  }

  @override
  Widget construireChampsObjectif() => construireChampNombre(_objectif, indiceObjectif(1));

  @override
  List<TextEditingController> get champsObjectif => [_objectif];

  @override
  Map<String, dynamic> donneesObjectif() => {'objectif': _objectif.text.trim()};

  @override
  void appliquerObjectif(Map<String, dynamic> data) =>
      _objectif.text = data['objectif'] ?? '';

  @override
  List<String> lignesObjectif(Map<String, dynamic> data) {
    final o = (data['objectif'] ?? '').toString();
    return ['${context.l10n.objectif}: ${o.isEmpty ? AffichageJeu.objectifBase(mode) : o} ${context.l10n.pts}'];
  }

  @override
  Future<bool> peutChargerPartie() => Page_Jass_game.peutcharger();

  @override
  Future<void> sauvegarderConfigAuto() =>
      Page_Jass_setup.sauvegarderlaconfigauto(
        nompartie: nomPartie.text.trim(),
        objectif: _objectif.text.trim(),
        nomequipe1: nomEquipe1.text.trim(),
        nomequipe2: nomEquipe2.text.trim(),
        joueurequipe1: equipe1,
        joueurequipe2: equipe2,
        atoutAntiHoraire: atoutAntiHoraire,
      );

  @override
  Widget construirePartie({required bool chargementAuto}) => Page_Jass_game(
    ouvrirchargementauto: chargementAuto,
    nompartie: nomPartie.text.trim(),
    objectif: objectifPour(_objectif),
    nomequipe1: nomEquipe1.text.trim(),
    nomequipe2: nomEquipe2.text.trim(),
    joueurequipe1: equipe1,
    joueurequipe2: equipe2,
    atout: atout,
  );
}
