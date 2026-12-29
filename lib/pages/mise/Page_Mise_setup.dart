/// ============================================================================
/// Page_Mise_setup.dart — Préparation d'une partie de Mise.
///
/// Contenu principal :
///  - Page_Mise_setup.sauvegarderlaconfigauto() : mémorise la dernière config.
///  - construireChampsObjectif() : un objectif par équipe.
///  - donneesObjectif() / appliquerObjectif() / lignesObjectif()
///  - construirePartie() : ouvre Page_Mise_game.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../../l10n/l10n_ext.dart';
import '../../theme/app_dimensions.dart';
import '../../models/affichage_jeu.dart';
import '../../widgets/sauvegardes.dart';
import '../commun/etat_config_equipes.dart';
import 'Page_Mise_game.dart';

class Page_Mise_setup extends StatefulWidget {
  const Page_Mise_setup({super.key});

  static Future<void> sauvegarderlaconfigauto({
    required String nompartie,
    required String objectif1,
    required String objectif2,
    required String nomequipe1,
    required String nomequipe2,
    required List<Map<String, String>> joueurequipe1,
    required List<Map<String, String>> joueurequipe2,
    bool atoutAntiHoraire = false,
  }) => ecrireSauvegardeAuto(ClesSauvegarde.config('mise'), {
    'nomSauvegarde': 'Dernière configurations jouée',
    'nompartie': nompartie,
    'objectif1': objectif1,
    'objectif2': objectif2,
    'nomequipe1': nomequipe1,
    'nomequipe2': nomequipe2,
    'joueurequipe1': joueurequipe1,
    'joueurequipe2': joueurequipe2,
    if (atoutAntiHoraire) 'atoutAntiHoraire': true,
    'dateModification': horodatage(),
  });

  @override
  State<Page_Mise_setup> createState() => _Page_Mise_setupState();
}

class _Page_Mise_setupState extends EtatConfigEquipes<Page_Mise_setup> {
  final TextEditingController _objectif1 = TextEditingController();
  final TextEditingController _objectif2 = TextEditingController();

  @override
  String get mode => 'mise';
  @override
  String get titre => context.l10n.mise;

  @override
  void dispose() {
    _objectif1.dispose();
    _objectif2.dispose();
    super.dispose();
  }

  @override
  Widget construireChampsObjectif() => Row(
    children: [
      Expanded(child: construireChampNombre(_objectif1, indiceObjectif(1))),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: construireChampNombre(_objectif2, indiceObjectif(2))),
    ],
  );

  @override
  List<TextEditingController> get champsObjectif => [_objectif1, _objectif2];

  @override
  Map<String, dynamic> donneesObjectif() => {
    'objectif1': _objectif1.text.trim(),
    'objectif2': _objectif2.text.trim(),
  };

  @override
  void appliquerObjectif(Map<String, dynamic> data) {
    _objectif1.text = data['objectif1'] ?? '';
    _objectif2.text = data['objectif2'] ?? '';
  }

  @override
  List<String> lignesObjectif(Map<String, dynamic> data) {
    final l = context.l10n;
    String ligne(int i, String equipe) {
      final o = (data['objectif$i'] ?? '').toString();
      return '${l.objectif} $equipe : ${o.isEmpty ? AffichageJeu.objectifBase(mode) : o} ${l.pts}';
    }

    return [ligne(1, l.equipe1), ligne(2, l.equipe2)];
  }

  @override
  Future<bool> peutChargerPartie() => Page_Mise_game.peutcharger();

  @override
  Future<void> sauvegarderConfigAuto() =>
      Page_Mise_setup.sauvegarderlaconfigauto(
        nompartie: nomPartie.text.trim(),
        objectif1: _objectif1.text.trim(),
        objectif2: _objectif2.text.trim(),
        nomequipe1: nomEquipe1.text.trim(),
        nomequipe2: nomEquipe2.text.trim(),
        joueurequipe1: equipe1,
        joueurequipe2: equipe2,
        atoutAntiHoraire: atoutAntiHoraire,
      );

  @override
  Widget construirePartie({required bool chargementAuto}) => Page_Mise_game(
    ouvrirchargementauto: chargementAuto,
    nompartie: nomPartie.text.trim(),
    objectif1: objectifPour(_objectif1),
    objectif2: objectifPour(_objectif2),
    nomequipe1: nomEquipe1.text.trim(),
    nomequipe2: nomEquipe2.text.trim(),
    joueurequipe1: equipe1,
    joueurequipe2: equipe2,
    atout: atout,
  );
}
