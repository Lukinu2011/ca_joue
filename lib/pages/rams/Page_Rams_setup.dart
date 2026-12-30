/// ============================================================================
/// Page_Rams_setup.dart — Préparation d'une partie de Ram's.
///
/// Contenu principal :
///  - sauvegarderlaconfigauto() : dernière configuration jouée.
///  - avantDeCommencer() : ordre des joueurs et première blind.
///  - construireElements() : ORDRE des blocs à l'écran.
///  - construirePartie() : ouvre Page_Rams_game.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/rams.dart';
import '../../widgets/jeu_equipes/ordre_atout.dart';
import '../../widgets/joueurs.dart';
import '../../widgets/sauvegardes.dart';
import '../commun/etat_config_partie.dart';
import 'Page_Rams_game.dart';

class Page_Rams_setup extends StatefulWidget {
  const Page_Rams_setup({super.key});

  static Future<void> sauvegarderlaconfigauto({
    required String nompartie,
    required String objectif,
    required String penalite,
    required List<Map<String, String>> joueur,
    required bool antiHoraire,
  }) => ecrireSauvegardeAuto(ClesSauvegarde.config('rams'), {
    'nomSauvegarde': 'Dernière configurations jouée',
    'nompartie': nompartie,
    'objectif': objectif,
    'penalite': penalite,
    'joueur': joueur,
    'antiHoraire': antiHoraire,
    'dateModification': horodatage(),
  });

  @override
  State<Page_Rams_setup> createState() => _Page_Rams_setupState();
}

class _Page_Rams_setupState extends EtatConfigPartie<Page_Rams_setup> {
  List<Map<String, String>> joueurs = [];
  final _objectif = TextEditingController();
  final _penalite = TextEditingController();
  bool _antiHoraire = true; // le donneur est suivi par son voisin de droite
  String? _idBlind; // joueur désigné au lancement

  @override
  String get mode => 'rams';
  @override
  String get titre => context.l10n.rams;
  @override
  List<List<Map<String, String>>> get listesJoueurs => [joueurs];
  @override
  bool get peutCommencer => joueurs.length >= 2;

  @override
  void dispose() {
    _objectif.dispose();
    _penalite.dispose();
    super.dispose();
  }

  @override
  Map<String, dynamic> donneesSpecifiques() => {
    'objectif': _objectif.text.trim(),
    'penalite': _penalite.text.trim(),
    'joueur': joueurs,
    'antiHoraire': _antiHoraire,
  };

  @override
  void appliquerSpecifiques(Map<String, dynamic> data) {
    _objectif.text = data['objectif'] ?? '';
    _penalite.text = data['penalite'] ?? '';
    joueurs = traiterJoueurs(data['joueur']);
    _antiHoraire = data['antiHoraire'] != false;
  }

  @override
  Future<bool> avantDeCommencer() async {
    final choix = await dialogueBlind(
      context,
      joueurs: joueurs,
      antiHoraire: _antiHoraire,
      idBlind: _idBlind,
    );
    if (choix == null || !mounted) return false;
    setState(() {
      joueurs = choix.joueurs;
      _antiHoraire = choix.antiHoraire;
      _idBlind = choix.idBlind;
    });
    return true;
  }

  @override
  List<String> lignesResume(Map<String, dynamic> data) {
    final l = context.l10n;
    final nom = (data['nompartie'] ?? '').toString();
    final noms = nomsDe(data['joueur']);
    return [
      '${l.nompartie} : ${nom.isEmpty ? l.nouvellepartie : nom}',
      '• ${l.joueurs} : ${noms.isEmpty ? l.aucunjoueur : '\n     ${noms.join(',\n     ')}'}',
    ];
  }

  @override
  String encadreResume(Map<String, dynamic> data) {
    final l = context.l10n;
    String valeur(String cle, int defaut) {
      final texte = (data[cle] ?? '').toString();
      return texte.isEmpty ? '$defaut' : texte;
    }

    return '${l.objectif}: ${valeur('objectif', ScoresRams.objectifInitial)} ${l.pts}\n'
        '${l.penalitesanspli}: ${valeur('penalite', ScoresRams.penaliteInitiale)} ${l.pts}';
  }

  @override
  Future<bool> peutChargerPartie() => Page_Rams_game.peutcharger();

  @override
  Future<void> sauvegarderConfigAuto() =>
      Page_Rams_setup.sauvegarderlaconfigauto(
        nompartie: nomPartie.text.trim(),
        objectif: _objectif.text.trim(),
        penalite: _penalite.text.trim(),
        joueur: joueurs,
        antiHoraire: _antiHoraire,
      );

  @override
  Widget construirePartie({required bool chargementAuto}) => Page_Rams_game(
    ouvrirchargementauto: chargementAuto,
    nompartie: nomPartie.text.trim(),
    objectif: _objectif.text.trim(),
    penalite: _penalite.text.trim(),
    joueurs: joueurs,
    antiHoraire: _antiHoraire,
    premier: _idBlind,
  );

  Widget construireBoiteJoueurs() => BoiteJoueurs(
    titre: context.l10n.joueurs,
    joueurs: joueurs,
    onRetirer: (i) => setState(() => joueurs.removeAt(i)),
    onAjouter: () => ajouterJoueur(joueurs),
  );

  Widget construireChampPenalite() => construireChampNombre(
    _penalite,
    '${ScoresRams.penaliteInitiale}',
    label: context.l10n.penalitesanspli,
    icone: Icons.remove_circle_outline,
  );

  /// ORDRE des blocs : déplacer une ligne pour réorganiser la page.
  @override
  List<Widget> construireElements(BuildContext context) => [
    construireChampNom(),
    espace,
    construireChampNombre(_objectif, '${ScoresRams.objectifInitial}'),
    espace,
    construireChampPenalite(),
    espace,
    construireBoiteJoueurs(),
    espace,
    construireActionsPartie(),
    espace,
    construireActionsConfig(),
  ];
}
