/// ============================================================================
/// Page_Pomme_game.dart — Partie de Pomme en cours.
///
/// Contenu principal :
///  Règles     : _ajouter(), _annulerDerniereAction(), _majClassement(),
///               _classementFinal(), _placeDe(), verifierVictoire().
///  Blind      : _blindCourant, _tourSuivant(), _ouvrirOrdre(),
///               _basculerBlind() ; prise : _choisirBlind(), _blindPrise.
///  Heures     : _chrono (début, actions, absences).
///  Couleur    : _choisirCouleur() (atout du tour).
///  Comptage   : _ouvrirComptage() (point, pommes et fin du tour),
///               _departager().
///  Historique : _buildPanneau(), _buildHistorique().
///  Sauvegarde : _genererDonneesPartie(), _autoSauvegarder(),
///               _dialogueSauvegarde(), _dialogueChargement(),
///               _appliquerDonneesPartie(), _statistique().
///  Affichage  : _buildBarre(), _buildObjectif(), _buildListeJoueurs(),
///               _buildCarte(), _buildBoutonTour(), _buildDisposition().
///  Fin        : _afficherDialogueVictoire(), _buildContenuFin(),
///               _buildActionsFin().
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../gestionnaire_comptes.dart';
import '../../l10n/l10n_ext.dart';
import '../../localisation.dart';
import '../../main.dart';
import '../../models/action_pomme.dart';
import '../../models/chronometre.dart';
import '../../models/comptage_cartes.dart';
import '../../models/couleur_carte.dart';
import '../../models/courbe_points.dart';
import '../../models/affichage_jeu.dart';
import '../../models/ordre_blind.dart';
import '../../models/variante.dart';
import '../../partie_enregistree.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../../widgets/barre_app.dart';
import '../Page_Graphique.dart';
import '../Page_Regles.dart';
import '../../widgets/choix_variante.dart';
import '../../widgets/confirmation.dart';
import '../../widgets/couleurs_cartes.dart';
import '../../widgets/jeu_equipes/ordre_atout.dart';
import '../../widgets/jeu_equipes/saisie.dart';
import '../../widgets/menu_partie.dart';
import '../../widgets/page_partie.dart';
import '../../widgets/messages.dart';
import '../../widgets/pomme/apercu_pomme.dart';
import '../../widgets/pins_joueur.dart';
import '../../widgets/pomme/carte_joueur.dart';
import '../../widgets/pomme/choix_blind.dart';
import '../../widgets/pomme/classement.dart';
import '../../widgets/pomme/historique_pomme.dart';
import '../../widgets/sauvegardes.dart';
import '../commun/Page_Comptage.dart';
import 'Page_Pomme_setup.dart';

class Page_Pomme_game extends StatefulWidget {
  final bool ouvrirchargementauto;
  final String nompartie;
  final String objectif;
  final List<Map<String, String>> joueurs;
  final bool suiviBlind;
  final String? blind; // id du premier joueur qui peut la prendre
  final bool blindAntiHoraire;

  const Page_Pomme_game({
    super.key,
    required this.nompartie,
    required this.objectif,
    required this.joueurs,
    this.ouvrirchargementauto = false,
    this.suiviBlind = false,
    this.blind,
    this.blindAntiHoraire = false,
  });

  static Future<bool> peutcharger() =>
      aDesSauvegardes(ClesSauvegarde.partiePomme);

  @override
  State<Page_Pomme_game> createState() => _Page_Pomme_gameState();
}

class _Page_Pomme_gameState extends State<Page_Pomme_game> {
  final _cleScaffold = GlobalKey<ScaffoldState>();
  late bool chargementauto;
  late String _nompartie;
  late String _objectif;
  late List<Map<String, dynamic>> listejoueurs;
  final List<Map<String, dynamic>> _historique = [];
  // Clés des joueurs ayant atteint l'objectif, dans l'ordre d'arrivée
  List<String> _classement = [];
  // true quand la fin est demandée depuis le menu
  bool _terminerManuellement = false;

  // Suivi de la blind, propre à la partie
  late bool _suiviBlind = widget.suiviBlind;
  late String? _blind = widget.blind; // clé du joueur désigné
  late bool _antiHoraire = widget.blindAntiHoraire;
  late Variante _variante = AffichageJeu.variante('pomme');
  CouleurCarte? _couleurAtout; // tour en cours, null : pas indiquée
  final Comptage _comptage = Comptage(); // cartes du tour en cours

  /// Clés de ceux qui ont pris la blind dans le tour en cours ; vide :
  /// personne ; null : pas indiqué.
  Set<String>? _blindPrise;
  Chronometre? _chrono = Chronometre.demarrer(); // null : ancienne partie
  String? _revancheDe; // id de la partie juste avant
  bool _enregistrement = false; // un double appui l'enregistrerait deux fois

  static const ClesSauvegarde _cles = ClesSauvegarde.partiePomme;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    Localisation.preparer();
    _objectif = widget.objectif.trim().isEmpty ? '7' : widget.objectif.trim();
    _nompartie = widget.nompartie;

    listejoueurs = widget.joueurs.map((j) {
      final nomJoueur = j['nom'] ?? '';
      final ptsInitiaux = double.tryParse(j['point'] ?? '0') ?? 0.0;
      final pommesInitiales = double.tryParse(j['pomme'] ?? '0') ?? 0.0;
      if (ptsInitiaux > 0) {
        _historique.add({
          'joueur': nomJoueur,
          'type': 'point',
          'valeur': ptsInitiaux,
        });
      }

      if (pommesInitiales > 0) {
        _historique.add({
          'joueur': nomJoueur,
          'type': 'pomme',
          'valeur': pommesInitiales,
        });
      }

      return Map<String, dynamic>.from({
        'id': j['id'] ?? '', // sans id, aucune statistique n'était enregistrée
        'nom': nomJoueur,
        'point': ptsInitiaux,
        'pomme': pommesInitiales,
      });
    }).toList();

    if (widget.ouvrirchargementauto) {
      chargementauto = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _dialogueChargement();
      });
    } else {
      chargementauto = false;
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable(); // l'écran ne reste plus allumé après la partie
    super.dispose();
  }

  void _annulerDerniereAction() {
    _terminerManuellement = false;
    if (_historique.isEmpty) return;
    Sons.jouer(Son.annulation);
    _chrono?.noter();
    if (_historique.last['type'] == typeTourPomme) {
      setState(() {
        final tour = _historique.removeLast();
        _blind = tour['avant'] as String?;
        _couleurAtout = CouleurCarte.depuis(tour['couleurAtout']);
        _blindPrise = _lireBlinds(tour['blinds']);
        _comptage.effacer();
      });
      // Tour terminé par le comptage : ses points et ses pommes partent aussi
      if (!_dernierDuComptage) {
        _autoSauvegarder();
        return;
      }
    }
    setState(() {
      do {
        _retirerDerniereAction();
      } while (_dernierDuComptage);
    });
    verifierVictoire(); // met à jour le classement
    _autoSauvegarder(); // après l'annulation (avant, l'ancien état était sauvé)
  }

  /// La dernière ligne a été ajoutée par le comptage avancé.
  bool get _dernierDuComptage =>
      _historique.isNotEmpty && _historique.last['comptage'] == true;

  void _retirerDerniereAction() {
    final action = _historique.removeLast();
    final String type = action['type'];
    for (final joueur in listejoueurs) {
      if (joueur['nom'] != action['joueur']) continue;
      joueur[type] = _nombre(joueur[type]) - _nombre(action['valeur']);
      return;
    }
  }

  // ================= BLIND =================
  String? _enJeu(String? cle, {required bool inclus}) => joueurEnJeu(
    listejoueurs.map(_cle).toList(),
    _classement,
    cle,
    antiHoraire: _antiHoraire,
    inclus: inclus,
  );

  /// Joueur qui peut prendre la blind, ou null si le suivi est inactif.
  /// Un joueur qui a fini passe son tour.
  String? get _blindCourant =>
      _suiviBlind ? _enJeu(_blind, inclus: true) : null;

  static Set<String>? _lireBlinds(dynamic brut) =>
      brut is List ? {for (final c in brut) '$c'} : null;

  /// Avec la variante sans blind, il n'y a rien à prendre.
  bool get _blindPossible => _suiviBlind && _variante != Variante.pommeQuatre;

  /// Une blind pour chaque joueur : plusieurs peuvent la prendre.
  bool get _blindMultiple => _variante == Variante.pommeDeux;

  /// Retourne false si la fenêtre est annulée.
  Future<bool> _choisirBlind() async {
    final choix = await dialogueBlindPrise(
      context,
      joueurs: [
        for (final j in listejoueurs)
          if (!_classement.contains(_cle(j)))
            (cle: _cle(j), nom: j['nom']?.toString() ?? ''),
      ],
      choisis: _blindPrise,
      multiple: _blindMultiple,
    );
    if (choix == null || !mounted) return false;
    setState(() => _blindPrise = choix);
    _autoSauvegarder();
    return true;
  }

  /// Réglage « blind obligatoire » : demande qui l'a prise, si ce n'est pas
  /// déjà indiqué. false : la fenêtre a été annulée.
  Future<bool> _blindPrete() async =>
      !_blindPossible ||
      _blindPrise != null ||
      !AffichageJeu.blindObligatoire ||
      await _choisirBlind();

  Future<void> _demanderTourSuivant() async {
    if (await _blindPrete() && mounted) _tourSuivant();
  }

  Map<String, dynamic> _finDeTour() => {
    'type': typeTourPomme,
    'avant': _blind,
    'heure': ?_chrono?.noter(),
    if (_blindPossible) 'blinds': ?_blindPrise?.toList(),
    'couleurAtout': ?_couleurAtout?.name,
  };

  /// [compte] : tour validé par le comptage, même sans toutes les cartes.
  void _tourSuivant({bool compte = false}) {
    Sons.jouer(compte ? Son.finComptage : Son.tourSuivant);
    setState(() {
      _historique.add({
        ..._finDeTour(),
        if (compte || _comptage.complet(_couleurAtout))
          'cartes': {
            for (final j in listejoueurs)
              if (_comptage.nombre(_cle(j)) > 0)
                _cle(j): _comptage.points(_cle(j), _couleurAtout),
          },
      });
      _couleurAtout = null; // à choisir pour le tour suivant
      _blindPrise = null;
      _comptage.effacer();
      _blind = _enJeu(_blindCourant, inclus: false);
    });
    _autoSauvegarder();
  }

  void _choisirCouleur(CouleurCarte? couleur) {
    setState(() => _couleurAtout = couleur);
    _autoSauvegarder();
  }

  /// Comptage terminé : le meilleur gagne un point, les joueurs sous
  /// [Comptage.seuilPomme] reçoivent une pomme, et le tour se termine.
  Future<void> _ouvrirComptage() async {
    final participants = [
      for (final j in listejoueurs)
        // Un joueur qui a fini ne reçoit plus de cartes
        if (!_classement.contains(_cle(j)) || _comptage.nombre(_cle(j)) > 0)
          (cle: _cle(j), nom: j['nom']?.toString() ?? ''),
    ];
    final reprendre = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => Page_Comptage(
          comptage: _comptage,
          participants: participants,
          atout: _couleurAtout,
          onAtout: (couleur) async {
            _choisirCouleur(couleur);
            return true;
          },
          nbJoueurs: _nbJoueursEnJeu,
          pomme: true,
        ),
      ),
    );
    if (reprendre != true || !mounted) return;
    final cles = [for (final p in participants) p.cle];
    final meilleurs = _comptage.meilleurs(cles, _couleurAtout);
    final gagnant = meilleurs.length == 1
        ? meilleurs.single
        : await _departager([
            for (final p in participants)
              if (meilleurs.contains(p.cle)) p,
          ]);
    if (gagnant == null || !mounted) return;
    if (!await _blindPrete() || !mounted) return;
    final pommes = [
      for (final c in cles)
        if (_comptage.aPomme(c, _couleurAtout)) c,
    ];
    void ajouter(String cle, String type) {
      final joueur = listejoueurs.firstWhere((j) => _cle(j) == cle);
      joueur[type] = _nombre(joueur[type]) + 1;
      _historique.add({
        'joueur': joueur['nom'],
        'type': type,
        'valeur': 1.0,
        'heure': ?_chrono?.noter(),
        'comptage': true, // annulé avec le tour
      });
    }

    setState(() {
      ajouter(gagnant, 'point');
      for (final c in pommes) {
        ajouter(c, 'pomme');
      }
    });
    _tourSuivant(compte: true);
    verifierVictoire();
    _autoSauvegarder();
  }

  /// Égalité au comptage ; null si la fenêtre est fermée (rien n'est ajouté).
  Future<String?> _departager(List<Participant> joueurs) => showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(ctx.l10n.egalitecomptage, style: AppTypography.title),
      children: [
        for (final p in joueurs)
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(p.cle),
            child: Text(p.nom, style: AppTypography.subtitle),
          ),
      ],
    ),
  );

  Future<void> _ouvrirOrdre({bool revanche = false}) async {
    final choix = await dialogueBlind(
      context,
      mode: 'pomme',
      joueurs: [
        for (final j in listejoueurs)
          {'id': _cle(j), 'nom': j['nom']?.toString() ?? ''},
      ],
      antiHoraire: _antiHoraire,
      idBlind: _blindCourant,
      seulementBlind: revanche,
      avecPins: true,
    );
    if (choix == null || !mounted) return;
    setState(() {
      listejoueurs = [
        for (final c in choix.joueurs)
          listejoueurs.firstWhere((j) => _cle(j) == c['id']),
      ];
      _antiHoraire = choix.antiHoraire;
      _blind = choix.idBlind;
      _suiviBlind = _blind != null; // personne de désigné : pas de suivi
    });
    _autoSauvegarder();
  }

  Future<void> _basculerBlind() async {
    setState(() => _suiviBlind = !_suiviBlind);
    if (_suiviBlind && _blindCourant == null) {
      // Activé en cours de partie : il faut savoir à qui c'est le tour
      await _ouvrirOrdre();
      if (!mounted) return;
      if (_blindCourant == null) setState(() => _suiviBlind = false);
    }
    _autoSauvegarder();
  }

  double get _objectifMax => double.tryParse(_objectif) ?? 7;

  // ================= SAUVEGARDE =================
  Map<String, dynamic> _genererDonneesPartie(String nomSauvegarde) => {
    'nomSauvegarde': nomSauvegarde,
    'nompartie': _nompartie,
    'objectif': _objectif,
    'historique': _historique,
    'listejoueur': listejoueurs,
    'classement': _classement,
    if (_suiviBlind) 'suiviBlind': true,
    'blind': ?_blind,
    'blindPrise': ?_blindPrise?.toList(),
    'chrono': ?_chrono?.toJson(),
    'revancheDe': ?_revancheDe,
    'couleurAtout': ?_couleurAtout?.name,
    if (_variante != Variante.classique) 'variante': _variante.name,
    if (_antiHoraire) 'blindAntiHoraire': true,
    'dateModification': horodatage(),
  };

  Future<void> _autoSauvegarder() => ecrireSauvegardeAuto(
    _cles,
    _genererDonneesPartie('Sauvegarde Automatique'),
  );

  Future<bool> _dialogueSauvegarde() {
    final l = context.l10n;
    return dialogueSauvegarde(
      context,
      cles: _cles,
      titre: l.sauvegarderlapartie,
      message: l.choisissezunnompourvotresauvegarde,
      nomInitial: widget.nompartie.isEmpty
          ? l.nouvellepartie
          : widget.nompartie,
      messageSucces: l.partiesauvegardee,
      donnees: _genererDonneesPartie,
    );
  }

  Future<void> _dialogueChargement() {
    final l = context.l10n;
    return dialogueChargement(
      context,
      cles: _cles,
      titre: l.chargerunepartie,
      bloquant: true,
      lignes: (data) {
        final nom = (data['nompartie'] ?? '').toString();
        final liste = (data['listejoueur'] as List?) ?? const [];
        return [
          '${l.nompartie} : ${nom.isEmpty ? l.nouvellepartie : nom}',
          '${l.joueurs} :${liste.isEmpty ? ' ${l.aucunjoueur}' : ''}',
          for (final j in liste)
            '• ${j['nom'] ?? ''} : ${(_nombre(j['point']) - _nombre(j['pomme'])).toInt()} ${l.pts} '
                '(${l.point} ${_nombre(j['point']).toInt()}, ${l.pomme} ${_nombre(j['pomme']).toInt()})',
        ];
      },
      encadre: (data) {
        final o = (data['objectif'] ?? '').toString();
        return '${l.objectif} : ${o.isEmpty ? '7' : o} ${l.pts}';
      },
      onApercu: dialogueApercuPomme,
      onCharger: _appliquerDonneesPartie,
      onAnnuler: () {
        if (!chargementauto || !mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Page_Pomme_setup()),
        );
      },
    );
  }

  Future<void> _appliquerDonneesPartie(Map<String, dynamic> gameData) async {
    List<Map<String, dynamic>> maps(dynamic brut) => [
      for (final item in (brut as List?) ?? const [])
        if (item is Map) Map<String, dynamic>.from(item),
    ];
    try {
      final historique = maps(gameData['historique']);
      final liste = maps(gameData['listejoueur']);
      setState(() {
        _historique
          ..clear()
          ..addAll(historique);
        listejoueurs
          ..clear()
          ..addAll(liste);
        _nompartie = gameData['nompartie']?.toString() ?? _nompartie;
        final charge = gameData['objectif']?.toString().trim() ?? '';
        _objectif = charge.isEmpty ? '7' : charge;
        _classement = ((gameData['classement'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList();
        _suiviBlind = gameData['suiviBlind'] == true;
        _blind = gameData['blind']?.toString();
        _blindPrise = _lireBlinds(gameData['blindPrise']);
        _chrono = Chronometre.fromJson(gameData['chrono'])?..reprendre();
        _revancheDe = gameData['revancheDe']?.toString();
        _couleurAtout = CouleurCarte.depuis(gameData['couleurAtout']);
        _variante = Variante.depuis('pomme', gameData['variante']);
        _comptage.effacer();
        _antiHoraire = gameData['blindAntiHoraire'] == true;
        _majClassement();
      });
      _autoSauvegarder();
      afficherSucces(context, context.l10n.partiechargeeavecsucces);
    } catch (e) {
      afficherErreur(context, '${context.l10n.erreurlorsdelapplication}$e');
      return;
    }
    chargementauto = false;
    await Page_Pomme_setup.sauvegarderlaconfigauto(
      nompartie: _nompartie,
      objectif: _objectif,
      joueur: [
        for (final j in listejoueurs)
          {
            'id': j['id']?.toString() ?? '',
            'nom': j['nom']?.toString() ?? '',
            'point': j['point']?.toString() ?? '0',
            'pomme': j['pomme']?.toString() ?? '0',
          },
      ],
      suiviBlind: _suiviBlind,
      blindAntiHoraire: _antiHoraire,
    );
  }

  /// Déroulement complet, avec le tour en cours s'il n'est pas terminé.
  List<ActionPomme> _actions(List<JoueurPommePartie> joueurs) {
    int? place(bool Function(Map<String, dynamic>) test) {
      final id = listejoueurs.where(test).firstOrNull?['id'];
      final i = joueurs.indexWhere((j) => j.id == id);
      return i == -1 ? null : i;
    }

    final enCours =
        _historique.isNotEmpty &&
        _historique.last['type'] != typeTourPomme &&
        (_couleurAtout != null || (_blindPossible && _blindPrise != null));
    return ActionPomme.depuisHistorique(
      [..._historique, if (enCours) _finDeTour()],
      parCle: (cle) => place((j) => _cle(j) == cle),
      parNom: (nom) => place((j) => j['nom']?.toString() == nom),
    );
  }

  /// Enregistre la partie complète pour les statistiques ; retourne son id.
  Future<String> _statistique() async {
    final int maintenant = DateTime.now().millisecondsSinceEpoch;

    final classementFinal = _classementFinal();
    final joueurs = <JoueurPommePartie>[];
    for (var joueur in listejoueurs) {
      final String id = joueur['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      joueurs.add(
        JoueurPommePartie(
          id: id,
          nom: joueur['nom']?.toString() ?? '',
          points: ((joueur['point'] as num?)?.toDouble() ?? 0.0).toInt(),
          pommes: ((joueur['pomme'] as num?)?.toDouble() ?? 0.0).toInt(),
          place: classementFinal.indexWhere((j) => _cle(j) == _cle(joueur)) + 1,
        ),
      );
    }

    await GestionComptes.enregistrerPartie(
      PartieEnregistree(
        mode: 'pomme',
        id: maintenant.toString(),
        dateInt: maintenant,
        nom: _nompartie,
        objectif: int.tryParse(_objectif) ?? 7,
        joueursPomme: joueurs,
        actionsPomme: _actions(joueurs),
        variante: _variante.name,
        finManuelle: _terminerManuellement,
        chrono: _chrono,
        revancheDe: _revancheDe,
        lieu: await Localisation.lire(),
        antiHoraire: _suiviBlind ? _antiHoraire : null,
        classementComplet: classementPomme.value,
      ),
    );
    return '$maintenant';
  }

  //======================
  //  Classement + victoire
  //======================
  // Clé d'un joueur : son id (ou son nom pour les anciennes sauvegardes)
  String _cle(Map<String, dynamic> joueur) {
    final String id = joueur['id']?.toString() ?? '';
    return id.isNotEmpty ? id : (joueur['nom']?.toString() ?? '');
  }

  double _nombre(dynamic valeur) => (valeur as num?)?.toDouble() ?? 0.0;

  double _scoreNet(Map<String, dynamic> joueur) =>
      _nombre(joueur['point']) - _nombre(joueur['pomme']);

  /// Met à jour le classement : retire les joueurs repassés sous l'objectif
  /// (annulation, pommes...) et ajoute, dans l'ordre d'arrivée, ceux qui
  /// viennent de l'atteindre. Retourne ces nouveaux arrivants.
  List<Map<String, dynamic>> _majClassement() {
    final double objectifMax = _objectifMax;

    _classement.removeWhere((cle) {
      final int index = listejoueurs.indexWhere((j) => _cle(j) == cle);
      return index == -1 || _scoreNet(listejoueurs[index]) < objectifMax;
    });

    final nouveaux = <Map<String, dynamic>>[];
    for (final joueur in listejoueurs) {
      if (_scoreNet(joueur) >= objectifMax &&
          !_classement.contains(_cle(joueur))) {
        _classement.add(_cle(joueur));
        nouveaux.add(joueur);
      }
    }
    return nouveaux;
  }

  /// Joueurs qui n'ont pas encore atteint l'objectif.
  int get _nbJoueursEnJeu => listejoueurs.length - _classement.length;

  /// La partie est finie quand il reste au plus un joueur en jeu.
  bool get _partieTerminee =>
      _terminerManuellement || (_classement.isNotEmpty && _nbJoueursEnJeu <= 1);

  /// Index de la dernière action d'un joueur dans l'historique (-1 = aucune).
  /// Sert à départager deux joueurs à égalité de points : celui qui a eu
  /// ses points en premier passe devant.
  int _derniereAction(Map<String, dynamic> joueur) =>
      _historique.lastIndexWhere((a) => a['joueur'] == joueur['nom']);

  /// Joueurs ayant atteint l'objectif, dans l'ordre d'arrivée.
  List<Map<String, dynamic>> _joueursArrives() {
    final liste = <Map<String, dynamic>>[];
    for (final cle in _classement) {
      final int i = listejoueurs.indexWhere((j) => _cle(j) == cle);
      if (i != -1) liste.add(listejoueurs[i]);
    }
    return liste;
  }

  /// Classement final : d'abord l'ordre d'arrivée, puis les joueurs qui n'ont
  /// pas atteint l'objectif, par points décroissants (égalité : celui qui a
  /// eu ses points le premier).
  List<Map<String, dynamic>> _classementFinal() {
    final autres = listejoueurs
        .where((j) => !_classement.contains(_cle(j)))
        .toList();
    autres.sort((a, b) {
      final int parPoints = _scoreNet(b).compareTo(_scoreNet(a));
      if (parPoints != 0) return parPoints;
      final int parAction = _derniereAction(a).compareTo(_derniereAction(b));
      if (parAction != 0) return parAction;
      return listejoueurs.indexOf(a).compareTo(listejoueurs.indexOf(b));
    });
    return [..._joueursArrives(), ...autres];
  }

  /// Place d'un joueur (1 = premier), null s'il est encore en jeu.
  /// Quand la partie est finie, tous les joueurs ont une place.
  int? _placeDe(Map<String, dynamic> joueur) {
    if (_partieTerminee) {
      final int index = _classementFinal().indexWhere(
        (j) => _cle(j) == _cle(joueur),
      );
      return index == -1 ? null : index + 1;
    }
    final int index = _classement.indexOf(_cle(joueur));
    return index == -1 ? null : index + 1;
  }

  void verifierVictoire() {
    final nouveaux = _majClassement();
    setState(() {}); // met à jour les pastilles de classement

    if (classementPomme.value) {
      // Mode classement : on joue jusqu'à ce qu'il ne reste qu'un joueur
      if (_partieTerminee) _afficherDialogueVictoire(peutContinuer: false);
    } else if (nouveaux.isNotEmpty) {
      // Mode normal : fenêtre de victoire à chaque nouvel arrivant, avec
      // "continuer" tant qu'il reste au moins deux joueurs en jeu
      _afficherDialogueVictoire(
        joueur: nouveaux.first,
        peutContinuer: !_partieTerminee,
      );
    }
  }

  // ================= ACTIONS =================
  /// Ajoute un point ou une pomme ('point' / 'pomme').
  void _ajouter(Map<String, dynamic> joueur, String type) {
    Sons.jouer(type == 'pomme' ? Son.pomme : Son.pointPomme);
    setState(() {
      joueur[type] = _nombre(joueur[type]) + 1;
      _historique.add({
        'joueur': joueur['nom'],
        'type': type,
        'valeur': 1.0,
        'heure': ?_chrono?.noter(),
      });
    });
    verifierVictoire();
    _autoSauvegarder();
  }

  Future<void> _confirmerTerminerPartie() async {
    final l = context.l10n;
    final ok = await confirmer(
      context,
      titre: l.terminerlapartie,
      message: l.terminerpommemessage,
      action: l.terminer,
    );
    if (!ok || !mounted) return;
    setState(() => _terminerManuellement = true);
    _afficherDialogueVictoire(peutContinuer: false, manuelle: true);
  }

  void _retourAccueil() =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  Future<void> _quitterEtSauver() async {
    final ok = await _dialogueSauvegarde();
    if (ok && mounted) _retourAccueil();
  }

  Future<void> _quitterSansSauver() async {
    final l = context.l10n;
    final ok = await confirmer(
      context,
      titre: l.quitterlapartiesanssauvegarder,
      message: l.etesvoussurdevouloirquitterlapartiesanslasauvegarder,
      action: l.quitter,
      destructif: true,
    );
    if (ok && mounted) _retourAccueil();
  }

  // ================= FIN DE PARTIE =================
  ResultatJoueur _resultat(Map<String, dynamic> j) => ResultatJoueur(
    j['nom']?.toString() ?? '',
    _nombre(j['point']).toInt(),
    _nombre(j['pomme']).toInt(),
  );

  void _afficherDialogueVictoire({
    Map<String, dynamic>? joueur,
    required bool peutContinuer,
    bool manuelle = false,
  }) {
    Sons.jouer(Son.victoire);
    final l = context.l10n;
    final classement = _classementFinal().map(_resultat).toList();
    // Premier du classement = vainqueur de la partie
    final premier = classement.isEmpty ? '' : classement.first.nom;
    final place = joueur == null ? 1 : (_placeDe(joueur) ?? 1);
    final String message;
    if (_partieTerminee && manuelle && _classement.isEmpty) {
      message = l.partietermineeentete(premier);
    } else if (_partieTerminee || place <= 1) {
      message = l.joueurgagne(premier);
    } else {
      message = l.objectifatteint('${joueur?['nom']}', place);
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        title: Text(l.findelapartie),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: _buildContenuFin(message, classement),
          ),
        ),
        actions: _buildActionsFin(ctx, peutContinuer, manuelle),
      ),
    );
  }

  Widget _buildContenuFin(
    String message,
    List<ResultatJoueur> classement,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(message, textAlign: TextAlign.center, style: AppTypography.subtitle),
      const SizedBox(height: AppSpacing.lg),
      Podium(classement: classement),
      if (classement.length > 3) const SizedBox(height: AppSpacing.md),
      for (var i = 3; i < classement.length; i++)
        LigneClassement(place: i + 1, joueur: classement[i]),
      const SizedBox(height: AppSpacing.lg),
      const Divider(),
      StatsPomme(
        classement: classement,
        objectif: _objectif,
        actions: _historique.where((a) => a['type'] != typeTourPomme).length,
      ),
    ],
  );

  List<Widget> _buildActionsFin(
    BuildContext ctx,
    bool peutContinuer,
    bool manuelle,
  ) {
    final l = context.l10n;
    return [
      if (peutContinuer)
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l.continuerlapartie),
        ),
      TextButton(
        onPressed: () async {
          if (_enregistrement) return;
          _enregistrement = true;
          await _statistique();
          await supprimerSauvegardeAuto(_cles);
          if (mounted) _retourAccueil();
        },
        child: Text(l.reveniralacceuil),
      ),
      TextButton(
        onPressed: () {
          Navigator.of(ctx).pop();
          manuelle
              ? setState(() => _terminerManuellement = false)
              : _annulerDerniereAction();
        },
        child: Text(manuelle ? l.reprendrelapartie : l.annulerladerniereaction),
      ),
      const Divider(),
      _buildBoutonRevanche(ctx),
    ];
  }

  Widget _buildBoutonRevanche(BuildContext ctx) => Center(
    child: ElevatedButton(
      onPressed: () async {
        if (_enregistrement) return;
        _enregistrement = true;
        final precedente = await _statistique();
        _enregistrement = false;
        // Revanche : les scores et le classement repartent à zéro
        setState(() {
          _revancheDe = precedente;
          _chrono = Chronometre.demarrer();
          _blindPrise = null;
          _historique.clear();
          _classement.clear();
          _couleurAtout = null;
          _comptage.effacer();
          _terminerManuellement = false;
          for (final j in listejoueurs) {
            j['point'] = 0.0;
            j['pomme'] = 0.0;
          }
        });
        await _autoSauvegarder();
        if (ctx.mounted) Navigator.of(ctx).pop();
        if (_suiviBlind && mounted) await _ouvrirOrdre(revanche: true);
      },
      child: Text(context.l10n.revanche, style: AppTypography.button),
    ),
  );

  /// Points moins pommes ; les tours ne changent pas les scores.
  void _ouvrirGraphique() => Page_Graphique.ouvrir(
    context,
    CourbePoints(
      noms: [for (final j in listejoueurs) j['nom']?.toString() ?? ''],
      pauses: _chrono?.pauses ?? const [],
      objectifs: [(nom: null, valeur: _objectifMax)],
      evenements: CourbePoints.evenementsPomme(
        ActionPomme.depuisHistorique(
          _historique,
          parCle: (_) => null,
          parNom: (nom) {
            final i = listejoueurs.indexWhere((j) => j['nom'] == nom);
            return i == -1 ? null : i;
          },
        ),
      ),
    ),
  );

  // ================= ÉLÉMENTS DE L'ÉCRAN =================
  PreferredSizeWidget _buildBarre() => BarreApp(
    '${context.l10n.partiedepomme} - ${_nompartie.isEmpty ? context.l10n.nouvellepartie : _nompartie}',
    retourAuto: false,
    actions: [
      MenuPartie(
        peutAnnuler: _historique.isNotEmpty,
        onAnnuler: _annulerDerniereAction,
        onSauvegarder: _dialogueSauvegarde,
        onCharger: _dialogueChargement,
        onRegles: () => Page_Regles.ouvrir(context, 'pomme'),
        onTerminer: _confirmerTerminerPartie,
        onQuitterEtSauver: _quitterEtSauver,
        onQuitter: _quitterSansSauver,
        blind: true,
        atout: _suiviBlind,
        onAtout: _basculerBlind,
        onTable: _ouvrirOrdre,
        barres: AffichageJeu.barres('pomme'),
        onBarres: (v) => setState(() {
          AffichageJeu.definirBarres('pomme', v);
        }),
        progression: AffichageJeu.progression('pomme'),
        onProgression: (v) => setState(() {
          AffichageJeu.definirProgression('pomme', v);
        }),
        onSkinPomme: (v) => setState(() {
          AffichageJeu.definirSkinPomme(v);
        }),
      ),
    ],
  );

  Widget _buildObjectif() => Text(
    '${context.l10n.objectif} : $_objectif ${context.l10n.pts}',
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.title,
  );

  Widget _buildCarte(Map<String, dynamic> joueur) {
    final resultat = _resultat(joueur);
    return CarteJoueurPomme(
      id: joueur['id']?.toString(),
      nom: resultat.nom,
      barres: AffichageJeu.barres('pomme'),
      modeProgression: AffichageJeu.progression('pomme'),
      points: resultat.points,
      pommes: resultat.pommes,
      progression: (_scoreNet(joueur) / _objectifMax).clamp(0.0, 1.0),
      place: _placeDe(joueur),
      bloque: _classement.contains(_cle(joueur)),
      blind: _blindCourant == _cle(joueur),
      onPoint: () => _ajouter(joueur, 'point'),
      onPomme: () => _ajouter(joueur, 'pomme'),
    );
  }

  Widget _buildListeJoueurs() => ListView.builder(
    itemCount: listejoueurs.length,
    itemExtent: AffichageJeu.barres('pomme')
        ? null
        : PinsJoueur.presents(
            listejoueurs.map((j) => j['id']?.toString()),
            mode: 'pomme',
          )
        ? 100 + AppIconSize.md
        : 100,
    itemBuilder: (context, i) => _buildCarte(listejoueurs[i]),
  );

  Widget _buildBoutonTour() => ElevatedButton.icon(
    onPressed: _nbJoueursEnJeu >= 2 ? _demanderTourSuivant : null,
    icon: Icon(Icons.skip_next, size: AppIconSize.md),
    label: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(context.l10n.toursuivant, style: AppTypography.button),
    ),
  );

  Widget _buildBlindPrise() => BoutonBlindPrise(
    noms: _blindPrise == null
        ? null
        : [
            for (final j in listejoueurs)
              if (_blindPrise!.contains(_cle(j))) j['nom']?.toString() ?? '',
          ],
    onPressed: _nbJoueursEnJeu >= 2 ? _choisirBlind : null,
  );

  Widget _buildActionsTour() => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_blindPossible) ...[
          Expanded(child: _buildBlindPrise()),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _buildBoutonTour()),
        ] else
          _buildBoutonTour(),
      ],
    ),
  );

  Widget _buildHistorique() => BoutonHistorique(
    onPressed: () => _cleScaffold.currentState?.openDrawer(),
    onGraphique: _ouvrirGraphique,
  );

  Widget _buildPanneau() => PanneauHistoriquePomme(
    historique: ToursPomme.depuis(
      _historique,
      nom: (cle) => listejoueurs
          .where((j) => _cle(j) == cle)
          .firstOrNull?['nom']
          ?.toString(),
      blind: _blindCourant,
      couleur: _couleurAtout,
      blindPrise: _blindPrise?.toList(),
    ),
  );

  /// ORDRE des blocs de l'écran : déplacer une ligne pour réorganiser.
  Widget _buildDisposition() => Padding(
    padding: const EdgeInsets.all(AppSpacing.xs),
    child: Column(
      children: [
        _buildObjectif(),
        RappelVariante(_variante),
        const Divider(height: AppSpacing.md),
        ChoixCouleur(
          choisie: _couleurAtout,
          onChoix: _choisirCouleur,
          onComptage: _nbJoueursEnJeu >= 2 ? _ouvrirComptage : null,
        ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(child: _buildListeJoueurs()),
        if (_suiviBlind) _buildActionsTour(),
        const SizedBox(height: AppSpacing.xs),
        _buildHistorique(),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => PagePartie(
    cleScaffold: _cleScaffold,
    child: Scaffold(
      key: _cleScaffold,
      drawer: _buildPanneau(),
      appBar: _buildBarre(),
      body: SafeArea(child: _buildDisposition()),
    ),
  );
}
