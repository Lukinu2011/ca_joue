/// ============================================================================
/// Page_Pomme_setup.dart — Préparation d'une partie de Pomme.
///
/// Contenu principal :
///  - Page_Pomme_setup.sauvegarderlaconfigauto() : mémorise la dernière config.
///  - construireBoiteJoueurs() : liste des joueurs.
///  - avantDeCommencer() : ordre des joueurs et première blind.
///  - construireElements() : ORDRE des blocs à l'écran.
///  - construirePartie() : ouvre Page_Pomme_game.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../models/variante.dart';
import '../../widgets/jeu_equipes/ordre_atout.dart';
import '../../widgets/joueurs.dart';
import '../../widgets/sauvegardes.dart';
import '../commun/etat_config_partie.dart';
import 'Page_Pomme_game.dart';

class Page_Pomme_setup extends StatefulWidget {
  const Page_Pomme_setup({super.key});

  static Future<void> sauvegarderlaconfigauto({
    required String nompartie,
    required String objectif,
    required List<Map<String, String>> joueur,
    bool? suiviBlind,
    bool blindAntiHoraire = false,
  }) => ecrireSauvegardeAuto(ClesSauvegarde.config('pomme'), {
    'nomSauvegarde': 'Dernière configurations jouée',
    'nompartie': nompartie,
    'objectif': objectif,
    'joueur': joueur,
    'suiviBlind': ?suiviBlind,
    if (blindAntiHoraire) 'blindAntiHoraire': true,
    'dateModification': horodatage(),
  });

  @override
  State<Page_Pomme_setup> createState() => _Page_Pomme_setupState();
}

class _Page_Pomme_setupState extends EtatConfigPartie<Page_Pomme_setup> {
  List<Map<String, String>> joueurs = [];
  final TextEditingController _objectif = TextEditingController();

  bool _antiHoraire = false;
  String? _idBlind; // joueur désigné au lancement

  bool get _suiviBlind => AffichageJeu.variante(mode).suitBlind;

  @override
  String get mode => 'pomme';
  @override
  String get titre => context.l10n.pomme;
  @override
  List<List<Map<String, String>>> get listesJoueurs => [joueurs];
  @override
  bool get peutCommencer => joueurs.length >= 2;

  @override
  void dispose() {
    _objectif.dispose();
    super.dispose();
  }

  @override
  Map<String, dynamic> donneesSpecifiques() => {
    'objectif': _objectif.text.trim(),
    'joueur': joueurs,
    if (_antiHoraire) 'blindAntiHoraire': true,
  };

  @override
  void appliquerSpecifiques(Map<String, dynamic> data) {
    _objectif.text = data['objectif'] ?? '';
    joueurs = traiterJoueurs(data['joueur']);
    _antiHoraire = data['blindAntiHoraire'] == true;
  }

  /// La blind était un réglage à part : elle ouvre maintenant sa variante.
  @override
  void appliquerConfiguration(Map<String, dynamic> data) {
    final sansVariante =
        Variante.depuis(mode, data['variante']) == Variante.classique;
    super.appliquerConfiguration({
      ...data,
      if (data['suiviBlind'] == true && sansVariante)
        'variante': Variante.pommeBlind.name,
    });
  }

  @override
  Future<bool> avantDeCommencer() async {
    if (!_suiviBlind) return true;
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
    final o = (data['objectif'] ?? '').toString();
    return '${context.l10n.objectif}: ${o.isEmpty ? 7 : o} ${context.l10n.pts}';
  }

  @override
  Future<bool> peutChargerPartie() => Page_Pomme_game.peutcharger();

  @override
  Future<void> sauvegarderConfigAuto() =>
      Page_Pomme_setup.sauvegarderlaconfigauto(
        nompartie: nomPartie.text.trim(),
        objectif: _objectif.text.trim(),
        joueur: joueurs,
        suiviBlind: _suiviBlind,
        blindAntiHoraire: _antiHoraire,
      );

  @override
  Widget construirePartie({required bool chargementAuto}) => Page_Pomme_game(
    ouvrirchargementauto: chargementAuto,
    nompartie: nomPartie.text.trim(),
    objectif: _objectif.text.trim(),
    joueurs: joueurs,
    suiviBlind: _suiviBlind,
    blind: _idBlind,
    blindAntiHoraire: _antiHoraire,
  );

  Widget construireBoiteJoueurs() => BoiteJoueurs(
    titre: context.l10n.joueurs,
    joueurs: joueurs,
    onRetirer: (i) => setState(() => joueurs.removeAt(i)),
    onAjouter: () => ajouterJoueur(joueurs),
  );

  /// ORDRE des blocs : déplacer une ligne pour réorganiser la page.
  @override
  List<Widget> construireElements(BuildContext context) => [
    construireChampNom(),
    espace,
    construireChampNombre(_objectif, '7'),
    espace,
    construireBoiteJoueurs(),
    espace,
    construireActionsPartie(),
    espace,
    construireActionsConfig(),
    espace,
    construireChoixVariante(),
  ];
}
