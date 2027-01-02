/// ============================================================================
/// etat_jeu_equipes.dart — Moteur commun des parties Jass et Mise.
///
/// Contenu principal :
///  Règles     : ajouterPli(), _ajouterAnnonce(), _ajouterSpecial(),
///               _verifierVictoire(), _confirmerTerminer(), _completer().
///  Atout      : _siegeAtout, _nomAtout(), _nomAtoutDuPli(),
///               _ouvrirTable(), _basculerAtout().
///  Qui ?       : _demanderJoueur() (annonce), _finirDansPanneau(),
///               _choisirDernierPli() (un bouton par équipe).
///  Graphique  : _ouvrirGraphique().
///  Chibre     : _chibrer(), _peutChibrer (l'atout passe au coéquipier).
///  Heures     : _chrono (début, actions, absences).
///  Couleur    : _choisirCouleur(), _changerCouleur() (atout du tour),
///               _atoutPret(), _buildCouleurs().
///  Variante   : _tourDouble, _recalculerTour() (tour compté double).
///  Comptage   : _ouvrirComptage() (cartes distribuées, points repris).
///  Noms       : _nomVisible(), _joueursVisibles() (cachés ou non).
///  Historique : _tours, _annulerDerniere(), _confirmerRetour().
///  Sauvegarde : _donneesPartie(), _autoSauvegarder(), _dialogueSauvegarde(),
///               _dialogueChargement(), _appliquerDonnees(),
///               _enregistrerStatistique().
///  Affichage  : _buildBarre(), _buildEquipes(), _buildPlaceEquipes(),
///               _buildScores(), _buildSaisie(),
///               _buildAnnonces(), _buildHistorique(), _buildDisposition().
///  Deux moitiés : _buildMoitie(), _buildCote(), _buildBande(),
///               _buildFaceAFace(), _buildMemeSens(),
///               _buildPanneauAnnonces(), _choisirDansPanneau(),
///               _validerConflit(),
///               _changerDisposition(), _changerBarres().
///  Fin        : _dialogueFin(), _buildContenuFin(), _buildActionsFin().
///
/// Pour réorganiser l'écran : changer l'ordre dans _buildDisposition()
/// (normal), _buildFaceAFace() ou _buildMemeSens().
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../gestionnaire_comptes.dart';
import '../../l10n/l10n_ext.dart';
import '../../localisation.dart';
import '../../main.dart';
import '../../models/annonces.dart';
import '../../models/chronometre.dart';
import '../../models/comptage_cartes.dart';
import '../../models/couleur_carte.dart';
import '../../models/courbe_points.dart';
import '../../models/entree_point.dart';
import '../../models/ordre_atout.dart';
import '../../models/variante.dart';
import '../../partie_enregistree.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../../widgets/barre_app.dart';
import '../../widgets/choix_variante.dart';
import '../../widgets/etiquette.dart';
import '../../widgets/confirmation.dart';
import '../../widgets/couleurs_cartes.dart';
import '../../widgets/jeu_equipes/annonces_dialogues.dart';
import '../../widgets/jeu_equipes/apercu_partie.dart';
import '../../widgets/jeu_equipes/choix_joueur.dart';
import '../../widgets/jeu_equipes/fin_partie.dart';
import '../../widgets/jeu_equipes/historique.dart';
import '../../widgets/jeu_equipes/ordre_atout.dart';
import '../../widgets/jeu_equipes/panneau_annonces.dart';
import '../../widgets/jeu_equipes/saisie.dart';
import '../../widgets/jeu_equipes/score.dart';
import '../../widgets/joueurs.dart';
import '../../widgets/menu_partie.dart';
import '../../widgets/messages.dart';
import '../../widgets/sauvegardes.dart';
import '../../models/affichage_jeu.dart';
import '../../widgets/jeu_equipes/face_a_face.dart';
import '../Page_Graphique.dart';
import '../Page_Regles.dart';
import 'Page_Comptage.dart';

/// Valeurs de départ transmises par la page de préparation.
class ConfigEquipes {
  final String nompartie;
  final String nomequipe1;
  final String nomequipe2;
  final List<Map<String, String>> joueurequipe1;
  final List<Map<String, String>> joueurequipe2;
  final bool chargementAuto;
  final OrdreAtout? atout;

  const ConfigEquipes({
    required this.nompartie,
    required this.nomequipe1,
    required this.nomequipe2,
    required this.joueurequipe1,
    required this.joueurequipe2,
    required this.chargementAuto,
    this.atout,
  });
}

abstract class EtatJeuEquipes<T extends StatefulWidget> extends State<T> {
  // ================= À FOURNIR PAR LA PAGE =================
  String get mode; // 'jass' | 'mise'
  String get titrePartie;
  ConfigEquipes get config;
  String get texteObjectif1;
  String get texteObjectif2;
  bool get objectifsSepares;
  Map<String, String> donneesObjectif();
  void appliquerObjectif(Map<String, dynamic> data);
  List<String> lignesObjectif(Map<String, dynamic> data);
  Future<void> sauvegarderConfig({
    required String nompartie,
    required String nomequipe1,
    required String nomequipe2,
    required List<Map<String, String>> joueurequipe1,
    required List<Map<String, String>> joueurequipe2,
  });
  Widget construirePageConfig();

  // ================= ÉTAT =================
  final _cleScaffold = GlobalKey<ScaffoldState>();
  final _saisie1 = TextEditingController();
  final _saisie2 = TextEditingController();
  final List<EntreePoint> _historique = [];
  bool _invalide1 = false;
  bool _invalide2 = false;
  bool _chargementAuto = false;
  bool _finManuelle = false; // partie terminée depuis le menu
  /// Deux moitiés : panneaux d'annonces ouverts (équipe -> annonce en attente
  /// de confirmation, ou null). Les deux peuvent être ouverts en même temps.
  final Map<int, String?> _panneaux = {};

  /// Panneau ouvert : équipe -> annonce dont on demande l'auteur.
  final Map<int, String> _sansAuteur = {};
  int? _dernierPli; // tour en cours : équipe, null : pas indiqué

  late String _nompartie;
  late String _nomequipe1;
  late String _nomequipe2;
  late List<Map<String, String>> _joueurs1;
  late List<Map<String, String>> _joueurs2;
  OrdreAtout? _atout; // null : la partie ne suit pas l'atout
  late Variante _variante = AffichageJeu.variante(mode); // de cette partie
  CouleurCarte? _couleurAtout; // tour en cours, null : pas indiquée
  final Comptage _comptage = Comptage(); // cartes du tour en cours

  /// Chibres du tour en cours : longueur de l'historique à chaque fois, pour
  /// les annuler dans l'ordre.
  List<int> _chibres = [];
  Chronometre? _chrono = Chronometre.demarrer(); // null : ancienne partie
  String? _revancheDe; // id de la partie juste avant
  bool _enregistrement = false; // un double appui l'enregistrerait deux fois

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    Localisation.preparer();
    final c = config;
    _nompartie = c.nompartie;
    _nomequipe1 = c.nomequipe1;
    _nomequipe2 = c.nomequipe2;
    _joueurs1 = List.from(c.joueurequipe1);
    _joueurs2 = List.from(c.joueurequipe2);
    _atout = c.atout;
    _chargementAuto = c.chargementAuto;
    if (_chargementAuto) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _dialogueChargement(),
      );
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable(); // l'écran ne reste plus allumé après la partie
    _saisie1.dispose();
    _saisie2.dispose();
    super.dispose();
  }

  // ================= VALEURS CALCULÉES =================
  double get _objectif1 => double.tryParse(texteObjectif1) ?? 1000.0;
  double get _objectif2 => double.tryParse(texteObjectif2) ?? 1000.0;
  double get _total1 => _historique.fold(0.0, (s, e) => s + e.ptsEquipe1);
  double get _total2 => _historique.fold(0.0, (s, e) => s + e.ptsEquipe2);

  String _nomEquipe(int equipe) {
    final nom = equipe == 1 ? _nomequipe1 : _nomequipe2;
    if (nom.isNotEmpty) return nom;
    return equipe == 1 ? context.l10n.equipe1 : context.l10n.equipe2;
  }

  List<Tour> get _tours => Tour.depuis(_historique);

  List<EntreePoint> get _tourCourant => _historique.sublist(
    _historique.lastIndexWhere((e) => e.type == TypeGain.plie) + 1,
  );

  /// Annonce comparée aux autres (ni Stöck, ni points spéciaux).
  bool _comparable(EntreePoint e) =>
      e.type == TypeGain.annonce && e.description != Annonces.stock;

  double _pointsDe(EntreePoint e, int equipe) =>
      equipe == 1 ? e.ptsEquipe1 : e.ptsEquipe2;

  /// Avant doublement : comparée aux points d'une annonce à ajouter.
  double _plusGrosseAnnonce(int equipe) => _tourCourant
      .where(_comparable)
      .fold(0.0, (m, e) => max(m, e.brut(equipe)));

  bool get _pointsValides =>
      !_invalide1 &&
      !_invalide2 &&
      _saisie1.text.trim().isNotEmpty &&
      _saisie2.text.trim().isNotEmpty;

  bool get _atoutManquant =>
      (_variante.comptee || AffichageJeu.atoutObligatoire) &&
      _couleurAtout == null;

  bool get _demandeDernierPli => AffichageJeu.demandeNoms != DemandeNoms.jamais;

  /// Match : l'équipe a fait tous les plis, donc le dernier.
  int? get _dernierPliEffectif => _saisie1.text == '257'
      ? 1
      : _saisie2.text == '257'
      ? 2
      : _dernierPli;

  bool get _dernierPliManquant =>
      AffichageJeu.demandeNoms == DemandeNoms.obligatoire &&
      _dernierPliEffectif == null;

  /// Toucher l'équipe choisie l'enlève.
  void _choisirDernierPli(int equipe) => _modifier(() {
    _dernierPli = _dernierPli == equipe ? null : equipe;
  });

  bool get _saisieValide =>
      _pointsValides && !_atoutManquant && !_dernierPliManquant;

  /// Pourquoi des points corrects ne peuvent pas être validés.
  String? get _raisonBlocage => !_pointsValides
      ? null
      : _atoutManquant
      ? context.l10n.choisiratout
      : _dernierPliManquant
      ? context.l10n.choisirdernierpli
      : null;

  Disposition get _disposition => AffichageJeu.disposition(mode);

  /// Une moitié d'écran par équipe (face à face ou même sens).
  bool get _deuxMoities => _disposition != Disposition.normal;
  bool get _barres => AffichageJeu.barres(mode);

  // ================= ATOUT =================
  bool get atoutAntiHoraire => _atout?.antiHoraire ?? false;

  /// Une partie déjà suivie le reste, même si la règle du nombre de joueurs a
  /// changé depuis (anciennes sauvegardes).
  bool get _atoutPossible =>
      _atout != null ||
      OrdreAtout.possible(mode, _joueurs1.length, _joueurs2.length);

  /// Seul un pli fait passer l'atout au joueur suivant.
  int get _nbPlis => _historique.where((e) => e.type == TypeGain.plie).length;

  /// Joueur à qui c'est le tour, avant de chibrer ; null : suivi inactif.
  Siege? get _siegeInitial => AffichageJeu.atout(mode) && _atoutPossible
      ? _atout?.courant(
          mode,
          _joueurs1.length,
          _joueurs2.length,
          _nbPlis,
        )
      : null;

  int _taille(int equipe) => equipe == 1 ? _joueurs1.length : _joueurs2.length;

  Siege? _siegeApres(int chibres) {
    final s = _siegeInitial;
    return s == null
        ? null
        : _atout!.apresChibre(s, _taille(s.equipe), chibres);
  }

  /// Joueur qui doit faire atout, ou null si le suivi est inactif.
  Siege? get _siegeAtout => _siegeApres(_chibres.length);

  Map<String, String>? _joueurDe(Siege? s) =>
      s == null ? null : (s.equipe == 1 ? _joueurs1 : _joueurs2)[s.index];

  Map<String, String>? get _joueurAtout => _joueurDe(_siegeAtout);

  /// L'atout ne revient pas au premier joueur.
  bool get _peutChibrer {
    final s = _siegeInitial;
    return s != null && _chibres.length < _taille(s.equipe) - 1;
  }

  void _chibrer() {
    Sons.jouer(Son.tour);
    _modifier(() => _chibres.add(_historique.length));
  }

  /// Ids de ceux qui ont chibré pendant le tour, dans l'ordre.
  List<String> get _idsChibres => [
    for (var i = 0; i < _chibres.length; i++) ?_joueurDe(_siegeApres(i))?['id'],
  ];

  /// Nom à mettre en évidence dans une équipe, si c'est son tour.
  String? _nomAtout(int equipe) =>
      _siegeAtout?.equipe == equipe ? _joueurAtout!['nom'] : null;

  /// Nom du joueur qui a fait atout à un pli (null : non suivi).
  String? _nomAtoutDuPli(EntreePoint pli) =>
      nomParId(pli.atoutPar, [..._joueurs1, ..._joueurs2]);

  String? _nomJoueur(String? id) =>
      nomParId(id, [..._joueurs1, ..._joueurs2]);

  String? _nomsChibresDuPli(EntreePoint pli) =>
      nomsParIds(pli.chibres, [..._joueurs1, ..._joueurs2]);

  /// Table des joueurs ; [seulementAtout] : choisir seulement qui commence.
  Future<void> _ouvrirTable({bool seulementAtout = false}) async {
    final suivi = AffichageJeu.atout(mode) && _atoutPossible;
    final choix = await dialogueTable(
      context,
      mode: mode,
      equipe1: _joueurs1,
      equipe2: _joueurs2,
      nom1: _nomEquipe(1),
      nom2: _nomEquipe(2),
      antiHoraire: atoutAntiHoraire,
      avecAtout: suivi,
      seulementAtout: seulementAtout,
      idAtout: _joueurDe(_siegeInitial)?['id'],
      avecPins: true,
    );
    if (choix == null || !mounted) return;
    final joueur = choix.joueur;
    _modifier(() {
      _chibres = [];
      _joueurs1 = choix.equipe1;
      _joueurs2 = choix.equipe2;
      // Suivi coupé, ou personne de désigné : on demandera le joueur quand il
      // sera réactivé
      _atout = !suivi || joueur == null
          ? null
          : OrdreAtout.pour(
              joueur,
              mode: mode,
              nb1: _joueurs1.length,
              nb2: _joueurs2.length,
              tours: _nbPlis,
              antiHoraire: choix.antiHoraire,
            );
    });
  }

  /// Coché dans le menu : pas si personne n'a été désigné.
  bool get _suiviAtout =>
      AffichageJeu.atout(mode) && (_atout != null || !_atoutPossible);

  void _basculerAtout() {
    final actif = !_suiviAtout;
    setState(() {
      AffichageJeu.definirAtout(mode, actif);
    });
    // Activé en cours de partie : il faut savoir à qui c'est le tour
    if (actif && _atout == null && _atoutPossible) _ouvrirTable();
  }

  Future<void> _choisirCouleur(CouleurCarte? couleur) async {
    // Des annonces recalculées peuvent faire gagner
    if (await _changerCouleur(couleur) && _tourAnnonce) _verifierVictoire();
  }

  bool get _tourAnnonce => _tourCourant.any((e) => e.type == TypeGain.annonce);

  /// Retourne false si le joueur renonce. Avec une variante qui dépend de
  /// l'atout, le changer après une annonce demande confirmation, recalcule le
  /// tour et peut s'annuler.
  Future<bool> _changerCouleur(CouleurCarte? couleur) async {
    final recalcul = _variante.comptee && _tourAnnonce;
    // Atout retiré : en choisir un n'est pas un changement
    if (recalcul && _couleurAtout != null) {
      final l = context.l10n;
      final ok = await confirmer(
        context,
        titre: l.tournontermine,
        message: l.tournonterminemessage,
        action: l.continuerquandmeme,
      );
      if (!ok || !mounted) return false;
    }
    _modifier(() {
      if (recalcul) _historique.last.atoutsRemplaces.add(_couleurAtout);
      _couleurAtout = couleur;
      _recalculerTour();
    });
    return true;
  }

  /// La variante a besoin de l'atout pour noter une annonce.
  bool _atoutPret() {
    if (!_variante.comptee || _couleurAtout != null) return true;
    afficherErreur(context, context.l10n.choisiratout);
    return false;
  }

  /// Cartes par pli. Sans joueurs dans les deux équipes : 4 au Jass, inconnu
  /// à la Mise (3, 5 ou 7).
  int? get _joueursParPli {
    if (_joueurs1.isNotEmpty && _joueurs2.isNotEmpty) {
      return _joueurs1.length + _joueurs2.length;
    }
    return mode == 'mise' ? null : OrdreAtout.minimum(mode);
  }

  /// Les points comptés vont dans la saisie ; il reste à les valider.
  Future<void> _ouvrirComptage() async {
    final avant = _couleurAtout;
    final reprendre = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => Page_Comptage(
          comptage: _comptage,
          participants: [
            for (final e in [1, 2]) (cle: '$e', nom: _nomEquipe(e)),
          ],
          atout: _couleurAtout,
          onAtout: _changerCouleur,
          nbJoueurs: _joueursParPli,
        ),
      ),
    );
    if (!mounted) return;
    if (reprendre == true) {
      setState(() {
        _viderSaisie();
        _saisie1.text = '${_comptage.pointsEquipe('1', '2', _couleurAtout)}';
        _saisie2.text = '${_comptage.pointsEquipe('2', '1', _couleurAtout)}';
        _dernierPli = int.tryParse(_comptage.dernierPli ?? '');
      });
    }
    if (_couleurAtout != avant && _tourAnnonce) _verifierVictoire();
  }

  // ================= NOMS AFFICHÉS =================
  static bool _visible(AffichageNom reglage, bool defini) => switch (reglage) {
    AffichageNom.actif => true,
    AffichageNom.desactive => false,
    AffichageNom.auto => defini,
  };

  /// Nom de l'équipe à l'écran, ou null s'il est caché.
  String? _nomVisible(int equipe) {
    final defini = (equipe == 1 ? _nomequipe1 : _nomequipe2).isNotEmpty;
    return _visible(AffichageJeu.nomsEquipes, defini)
        ? _nomEquipe(equipe)
        : null;
  }

  /// Joueurs de l'équipe à l'écran, ou null s'ils sont cachés.
  List<Map<String, String>>? _joueursVisibles(int equipe) {
    final joueurs = [
      for (final j in equipe == 1 ? _joueurs1 : _joueurs2)
        if ((j['nom'] ?? '').trim().isNotEmpty) j,
    ];
    return _visible(AffichageJeu.nomsJoueurs, joueurs.isNotEmpty)
        ? joueurs
        : null;
  }

  bool get _equipesVisibles =>
      _siegeAtout != null ||
      [1, 2].any((e) => _nomVisible(e) != null || _joueursVisibles(e) != null);

  // ================= AFFICHAGE =================
  // Corps en bloc : setState refuse une fonction qui retourne un Future.
  void _changerDisposition(Disposition valeur) => setState(() {
    _panneaux.clear();
    AffichageJeu.definirDisposition(mode, valeur);
  });

  void _changerBarres(bool valeur) => setState(() {
    AffichageJeu.definirBarres(mode, valeur);
  });

  // ================= RÈGLES =================
  /// Modifie l'historique puis sauvegarde.
  void _modifier(VoidCallback changement) {
    _chrono?.noter();
    setState(changement);
    _autoSauvegarder();
  }

  /// Selon la variante, l'atout du tour compte double.
  bool get _tourDouble => _variante.doubles.contains(_couleurAtout);

  /// Double ou non les annonces du tour en cours, selon l'atout actuel.
  void _recalculerTour() {
    final debut = _historique.length - _tourCourant.length;
    for (var i = debut; i < _historique.length; i++) {
      _historique[i] = _historique[i].avecDouble(_tourDouble);
    }
  }

  /// Joueurs à proposer ; vide : rien à demander.
  List<Map<String, String>> _joueursAChoisir(int equipe) => [
    for (final j in equipe == 1 ? _joueurs1 : _joueurs2)
      if ((j['id'] ?? '').isNotEmpty && (j['nom'] ?? '').trim().isNotEmpty) j,
  ];

  /// Réponse connue sans poser la question ; null : il faut demander.
  ReponseJoueur? _reponseDirecte(List<Map<String, String>> joueurs) =>
      switch (joueurs) {
        [final seul] => (id: seul['id']),
        [] => (id: null),
        _ when AffichageJeu.demandeNoms == DemandeNoms.jamais => (id: null),
        _ => null,
      };

  /// null : le joueur renonce. Fermer la fenêtre passe la question, sauf si
  /// la réponse est obligatoire.
  Future<ReponseJoueur?> _demanderJoueur(
    String titre,
    List<Map<String, String>> joueurs,
  ) async {
    if (_reponseDirecte(joueurs) case final connue?) return connue;
    final obligatoire = AffichageJeu.demandeNoms == DemandeNoms.obligatoire;
    final reponse = await dialogueChoixJoueur(
      context,
      titre: titre,
      joueurs: joueurs,
      obligatoire: obligatoire,
    );
    return reponse ?? (obligatoire ? null : (id: null));
  }

  void ajouterPli() {
    final p1 = double.tryParse(_saisie1.text) ?? 0.0;
    final p2 = double.tryParse(_saisie2.text) ?? 0.0;
    Sons.jouer(p1 == 257 || p2 == 257 ? Son.match : Son.points);
    _modifier(() {
      _historique.add(
        EntreePoint(
          ptsEquipe1: p1,
          ptsEquipe2: p2,
          type: TypeGain.plie,
          description: (p1 == 257 || p2 == 257) ? Annonces.match : null,
          atoutPar: _joueurAtout?['id'],
          atoutEquipe: _siegeAtout?.equipe,
          chibres: _idsChibres,
          dernierPli: _dernierPliEffectif,
          heure: _chrono?.noter(),
          couleurAtout: _couleurAtout,
        ).avecDouble(_tourDouble),
      );
      _couleurAtout = null; // à choisir pour le tour suivant
      _chibres = [];
      _comptage.effacer();
      _viderSaisie();
    });
    _verifierVictoire();
  }

  void _viderSaisie() {
    _saisie1.clear();
    _saisie2.clear();
    _dernierPli = null;
    _invalide1 = false;
    _invalide2 = false;
  }

  /// Saisie d'une équipe : l'autre champ reçoit le complément à 157.
  void _completer(int equipe, String valeur) {
    final autre = equipe == 1 ? _saisie2 : _saisie1;
    setState(() {
      _invalide1 = false;
      _invalide2 = false;
      if (valeur.isEmpty) {
        autre.clear();
        return;
      }
      final v = int.tryParse(valeur) ?? 0;
      if (v < 0 || (v > 157 && v != 257)) {
        equipe == 1 ? _invalide1 = true : _invalide2 = true;
        autre.clear();
      } else {
        autre.text = v == 257 ? '0' : '${157 - v}';
      }
    });
  }

  Future<void> _ajouterAnnonce(
    int equipe,
    String cle,
    double points, {
    bool forcer = false,
    BuildContext? dialogue, // fenêtre à fermer après l'ajout
    ReponseJoueur? auteur, // déjà demandé (panneau)
  }) async {
    // Si l'autre équipe a déjà une annonce dans ce tour, une annonce de valeur
    // égale ou supérieure demande confirmation (le Stöck est exempté).
    final autre = equipe == 1 ? 2 : 1;
    final adverse = _plusGrosseAnnonce(autre);
    var retirer = false;
    if (!forcer && cle != Annonces.stock && adverse > 0) {
      if (points < adverse) return;
      final choix = await dialogueConflitAnnonce(
        context,
        nomAdverse: _nomEquipe(autre),
        cle: cle,
        adverse: adverse,
      );
      if (!mounted || choix == null) return;
      retirer = choix == 'retirer';
    }
    final qui =
        auteur ??
        await _demanderJoueur(
          context.l10n.quiannonce,
          _joueursAChoisir(equipe),
        );
    if (qui == null || !mounted) return;
    if (retirer) _retirerAnnonces(autre);
    Sons.jouer(Son.annonce);
    _modifier(
      () => _historique.add(
        EntreePoint(
          ptsEquipe1: equipe == 1 ? points : 0,
          ptsEquipe2: equipe == 2 ? points : 0,
          type: TypeGain.annonce,
          description: cle,
          annoncePar: qui.id,
          heure: _chrono?.noter(),
        ).avecDouble(_tourDouble),
      ),
    );
    if (dialogue != null && dialogue.mounted) Navigator.of(dialogue).pop();
    _verifierVictoire();
  }

  void _retirerAnnonces(int equipe) {
    final aRetirer = _tourCourant
        .where((e) => _comparable(e) && _pointsDe(e, equipe) > 0)
        .toList();
    setState(() => _historique.removeWhere(aRetirer.contains));
  }

  void _ajouterSpecial(int equipe, double points) {
    Sons.jouer(Son.annonce);
    _modifier(
      () => _historique.add(
        EntreePoint(
          ptsEquipe1: equipe == 1 ? points : 0,
          ptsEquipe2: equipe == 2 ? points : 0,
          type: TypeGain.special,
          description: Annonces.special,
          heure: _chrono?.noter(),
        ),
      ),
    );
    _verifierVictoire();
  }

  /// Le vainqueur est celui qui dépasse le plus son objectif.
  void _verifierVictoire() {
    final d1 = _total1 - _objectif1;
    final d2 = _total2 - _objectif2;
    if (d1 < 0 && d2 < 0) return;
    _finManuelle = false;
    final int? gagnant;
    if (d1 >= 0 && d2 >= 0) {
      gagnant = (egaliteraobjectif || d1 == d2) ? null : (d1 > d2 ? 1 : 2);
    } else {
      gagnant = d1 >= 0 ? 1 : 2;
    }
    _dialogueFin(gagnant);
  }

  /// Fin demandée depuis le menu : le plus de points gagne.
  Future<void> _confirmerTerminer() async {
    final l = context.l10n;
    final ok = await confirmer(
      context,
      titre: l.terminerlapartie,
      message: l.terminerequipesmessage,
      action: l.terminer,
    );
    if (!ok || !mounted) return;
    _chrono?.noter();
    final t1 = _total1, t2 = _total2;
    _finManuelle = true;
    _dialogueFin(t1 == t2 ? null : (t1 > t2 ? 1 : 2));
  }

  // ================= HISTORIQUE =================
  bool get _annulable => _historique.isNotEmpty || _chibres.isNotEmpty;

  void _annulerDerniere() {
    if (!_annulable) return;
    Sons.jouer(Son.annulation);
    _modifier(() {
      if (_chibres.isNotEmpty && _chibres.last >= _historique.length) {
        _chibres.removeLast();
        return;
      }
      final remplaces = _historique.last.atoutsRemplaces;
      if (remplaces.isNotEmpty) {
        // La dernière action est un changement d'atout
        _couleurAtout = remplaces.removeLast();
        _recalculerTour();
        return;
      }
      final annulee = _historique.removeLast();
      // Le tour annulé redevient le tour en cours
      if (annulee.type == TypeGain.plie) {
        _couleurAtout = annulee.couleurAtout;
        _dernierPli = annulee.dernierPli;
        // Anciennes parties : le doublement était une entrée à part
        if (_historique.lastOrNull?.description == Annonces.atoutDouble) {
          _historique.removeLast();
        }
        _chibres = List.filled(
          annulee.chibres.length,
          _historique.length,
          growable: true,
        );
        _recalculerTour();
        _comptage.effacer();
      }
    });
  }

  Future<void> _confirmerRetour(int index) async {
    final tours = _tours;
    if (index < 0 || index >= tours.length) return;
    final tour = tours[index];
    final dernier = _historique.indexOf(tour.actions.last);
    final l = context.l10n;
    final ok = await confirmer(
      context,
      titre: l.revenirautourtitre(tour.numero),
      message: l.revenirautourmessage(tour.numero),
      action: l.revenir,
      destructif: true,
    );
    if (!ok || !mounted) return;
    if (dernier + 1 == _historique.length) return;
    Sons.jouer(Son.annulation);
    _modifier(() {
      _historique.removeRange(dernier + 1, _historique.length);
      _chibres = [];
      _couleurAtout = null;
      _dernierPli = null;
      _comptage.effacer();
    });
  }

  // ================= SAUVEGARDE =================
  ClesSauvegarde get _cles => ClesSauvegarde.partie(mode);

  Map<String, dynamic> _donneesPartie(String nomSauvegarde) => {
    'nomSauvegarde': nomSauvegarde,
    'nompartie': _nompartie,
    ...donneesObjectif(),
    'nomequipe1': _nomequipe1,
    'nomequipe2': _nomequipe2,
    'joueurequipe1': _joueurs1,
    'joueurequipe2': _joueurs2,
    if (_atout != null) 'atout': _atout!.toJson(),
    'couleurAtout': ?_couleurAtout?.name,
    if (_chibres.isNotEmpty) 'chibres': _chibres,
    'dernierPli': ?_dernierPli,
    'chrono': ?_chrono?.toJson(),
    'revancheDe': ?_revancheDe,
    if (_variante != Variante.classique) 'variante': _variante.name,
    'scoreEquipe1': _total1,
    'scoreEquipe2': _total2,
    'historique': _historique.map((e) => e.toJson()).toList(),
    'dateModification': horodatage(),
  };

  Future<void> _autoSauvegarder() =>
      ecrireSauvegardeAuto(_cles, _donneesPartie('Sauvegarde Automatique'));

  Future<bool> _dialogueSauvegarde() {
    final l = context.l10n;
    return dialogueSauvegarde(
      context,
      cles: _cles,
      titre: l.sauvegarderlapartie,
      message: l.choisissezunnompourvotresauvegarde,
      nomInitial: config.nompartie.isEmpty
          ? l.nouvellepartie
          : config.nompartie,
      messageSucces: l.partiesauvegardee,
      donnees: _donneesPartie,
    );
  }

  Future<void> _dialogueChargement() {
    final l = context.l10n;
    return dialogueChargement(
      context,
      cles: _cles,
      titre: l.chargerunepartie,
      bloquant: true,
      lignes: (data) => resumeEquipes(l, data),
      encadre: (data) {
        final s1 = (data['scoreEquipe1'] as num?)?.toInt() ?? 0;
        final s2 = (data['scoreEquipe2'] as num?)?.toInt() ?? 0;
        return ['${l.score} : $s1 - $s2', ...lignesObjectif(data)].join('\n');
      },
      onApercu: (context, data) =>
          dialogueApercuPartie(context, data, mode: mode),
      onCharger: _appliquerDonnees,
      onAnnuler: () {
        if (!_chargementAuto || !mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => construirePageConfig()),
        );
      },
    );
  }

  Future<void> _appliquerDonnees(Map<String, dynamic> data) async {
    List<Map<String, String>> joueurs(dynamic brut) =>
        (brut as List).map((j) => Map<String, String>.from(j)).toList();
    try {
      final brut = (data['historique'] as List?) ?? const [];
      final entrees = [
        for (final e in brut) EntreePoint.fromJson(e as Map<String, dynamic>),
      ];
      setState(() {
        _historique
          ..clear()
          ..addAll(entrees);
        _panneaux.clear();
        _atout = OrdreAtout.fromJson(data['atout']);
        _couleurAtout = CouleurCarte.depuis(data['couleurAtout']);
        _chibres = List<int>.from(data['chibres'] ?? const []);
        _dernierPli = (data['dernierPli'] as num?)?.toInt();
        _chrono = Chronometre.fromJson(data['chrono'])?..reprendre();
        _revancheDe = data['revancheDe']?.toString();
        _variante = Variante.depuis(mode, data['variante']);
        _recalculerTour(); // anciennes sauvegardes : annonces non doublées
        _comptage.effacer();
        _nompartie = data['nompartie'] ?? _nompartie;
        appliquerObjectif(data);
        _nomequipe1 = data['nomequipe1'] ?? _nomequipe1;
        _nomequipe2 = data['nomequipe2'] ?? _nomequipe2;
        if (data['joueurequipe1'] != null) {
          _joueurs1 = joueurs(data['joueurequipe1']);
        }
        if (data['joueurequipe2'] != null) {
          _joueurs2 = joueurs(data['joueurequipe2']);
        }
      });
      _autoSauvegarder();
      afficherSucces(context, context.l10n.partiechargeeavecsucces);
    } catch (e) {
      afficherErreur(context, '${context.l10n.erreurlorsdelapplication}$e');
      return;
    }
    _chargementAuto = false;
    await sauvegarderConfig(
      nompartie: _nompartie,
      nomequipe1: _nomequipe1,
      nomequipe2: _nomequipe2,
      joueurequipe1: _joueurs1,
      joueurequipe2: _joueurs2,
    );
  }

  /// Enregistre la partie complète pour les statistiques ; retourne son id.
  Future<String> _enregistrerStatistique() async {
    final maintenant = DateTime.now().millisecondsSinceEpoch;
    List<JoueurPartie> joueurs(List<Map<String, String>> liste) => liste
        .where((j) => (j['id'] ?? '').isNotEmpty)
        .map((j) => JoueurPartie(id: j['id']!, nom: j['nom'] ?? ''))
        .toList();
    await GestionComptes.enregistrerPartie(
      PartieEnregistree(
        mode: mode,
        id: '$maintenant',
        dateInt: maintenant,
        nom: _nompartie,
        objectif: int.tryParse(texteObjectif1) ?? 1000,
        objectif2: objectifsSepares ? int.tryParse(texteObjectif2) ?? 1000 : 0,
        objectifBase: objectifsSepares
            ? AffichageJeu.objectifBase(mode)
            : AffichageJeu.objectifBaseInitial,
        finManuelle: _finManuelle,
        chrono: _chrono,
        revancheDe: _revancheDe,
        lieu: await Localisation.lire(),
        antiHoraire: _atout?.antiHoraire,
        atoutDepart: _atout?.depart,
        egaliteObjectif: egaliteraobjectif,
        variante: _variante.name,
        equipe1: joueurs(_joueurs1),
        equipe2: joueurs(_joueurs2),
        historique: [
          for (final e in _historique)
            EntreeHistorique(
              ptsEquipe1: e.ptsEquipe1,
              ptsEquipe2: e.ptsEquipe2,
              estAnnonce: e.type == TypeGain.annonce,
              estSpecial: e.type == TypeGain.special,
              description: e.description,
              atoutPar: e.atoutPar,
              atoutEquipe: e.atoutEquipe,
              chibres: e.chibres,
              annoncePar: e.annoncePar,
              dernierPli: e.dernierPli,
              heure: e.heure,
              couleurAtout: e.couleurAtout,
              compteDouble: e.compteDouble,
            ),
        ],
      ),
    );
    return '$maintenant';
  }

  // ================= FENÊTRES =================
  void _ouvrirGraphique() => Page_Graphique.ouvrir(
    context,
    CourbePoints(
      noms: [_nomEquipe(1), _nomEquipe(2)],
      pauses: _chrono?.pauses ?? const [],
      objectifs: [
        (nom: objectifsSepares ? _nomEquipe(1) : null, valeur: _objectif1),
        if (objectifsSepares) (nom: _nomEquipe(2), valeur: _objectif2),
      ],
      evenements: [
        for (final e in _historique)
          (gains: {0: e.ptsEquipe1, 1: e.ptsEquipe2}, heure: e.heure),
      ],
    ),
  );

  Set<String> get _annoncesDuTour => {
    for (final e in _tourCourant)
      if (e.type == TypeGain.annonce && e.description != null) e.description!,
  };

  /// Deux moitiés : panneau dans celle de l'équipe. Sinon : dialogue.
  void _ouvrirAnnonces(int equipe) {
    if (!_atoutPret()) return;
    if (_deuxMoities) {
      setState(() {
        _sansAuteur.remove(equipe);
        _panneaux[equipe] = null;
      });
      return;
    }
    dialogueAnnonces(
      context,
      nomEquipe: _nomEquipe(equipe),
      dejaFaites: _annoncesDuTour,
      annonceAdverse: _plusGrosseAnnonce(equipe == 1 ? 2 : 1),
      onChoix: (ctx, cle, points) =>
          _ajouterAnnonce(equipe, cle, points, dialogue: ctx),
    );
  }

  double _valeurAnnonce(String cle) =>
      Annonces.valeurs[cle] ?? Annonces.pointsStock;

  /// Annonce touchée dans un panneau.
  void _choisirDansPanneau(int equipe, String cle) {
    if (!_atoutPret()) return; // retiré depuis l'ouverture du panneau
    final points = _valeurAnnonce(cle);
    final adverse = _plusGrosseAnnonce(equipe == 1 ? 2 : 1);
    if (cle != Annonces.stock && adverse > 0) {
      // La confirmation reste dans le panneau (aucune fenêtre bloquante)
      if (points >= adverse) setState(() => _panneaux[equipe] = cle);
      return;
    }
    _finirDansPanneau(equipe, cle);
  }

  /// Demande l'auteur dans le panneau, ou ajoute l'annonce s'il est connu.
  void _finirDansPanneau(int equipe, String cle) {
    if (_reponseDirecte(_joueursAChoisir(equipe)) case final connue?) {
      _validerAuteur(equipe, cle, connue);
      return;
    }
    setState(() {
      _panneaux[equipe] = null;
      _sansAuteur[equipe] = cle;
    });
  }

  void _validerAuteur(int equipe, String cle, ReponseJoueur auteur) {
    if (!_atoutPret()) return;
    _panneaux.remove(equipe);
    _sansAuteur.remove(equipe);
    _ajouterAnnonce(
      equipe,
      cle,
      _valeurAnnonce(cle),
      forcer: true,
      auteur: auteur,
    );
  }

  void _validerConflit(int equipe, {required bool retirerAdverse}) {
    if (!_atoutPret()) return;
    final cle = _panneaux[equipe];
    if (cle == null) return;
    if (retirerAdverse) _retirerAnnonces(equipe == 1 ? 2 : 1);
    _finirDansPanneau(equipe, cle);
  }

  void _ouvrirSpecial() => dialogueMenuSpecial(
    context,
    onAnnonce: () {
      if (!_atoutPret()) return;
      dialogueAnnonceForcee(
        context,
        nom1: _nomEquipe(1),
        nom2: _nomEquipe(2),
        onChoix: (equipe, cle, points) =>
            _ajouterAnnonce(equipe, cle, points, forcer: true),
      );
    },
    onPoints: () => dialoguePointsSpeciaux(
      context,
      nom1: _nomEquipe(1),
      nom2: _nomEquipe(2),
      onValider: _ajouterSpecial,
    ),
  );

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

  void _retourAccueil() =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  // ================= FIN DE PARTIE =================
  void _dialogueFin(int? gagnant) {
    Sons.jouer(Son.victoire);
    setState(_panneaux.clear);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        title: Text(context.l10n.findelapartie),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(child: _buildContenuFin(gagnant)),
        ),
        actions: _buildActionsFin(ctx),
      ),
    );
  }

  Widget _buildContenuFin(int? gagnant) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        gagnant == null
            ? context.l10n.egalite
            : context.l10n.equipegagne(_nomEquipe(gagnant)),
        textAlign: TextAlign.center,
        style: AppTypography.subtitle,
      ),
      const SizedBox(height: AppSpacing.sm),
      _buildCartesFin(gagnant),
      const SizedBox(height: AppSpacing.lg),
      const Divider(),
      StatsPartie(
        historique: _historique,
        objectif1: _objectif1,
        objectif2: _objectif2,
        nbTours: _tours.length,
      ),
    ],
  );

  Widget _buildCartesFin(int? gagnant) {
    Widget carte(int equipe) => Expanded(
      child: CarteEquipeFin(
        nom: _nomEquipe(equipe),
        joueurs: nomsDe(equipe == 1 ? _joueurs1 : _joueurs2),
        score: (equipe == 1 ? _total1 : _total2).toInt(),
        gagnante: gagnant == equipe,
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        carte(1),
        const SizedBox(width: AppSpacing.md),
        carte(2),
      ],
    );
  }

  List<Widget> _buildActionsFin(BuildContext ctx) {
    final l = context.l10n;
    final manuelle = _finManuelle;
    return [
      TextButton(
        onPressed: () async {
          if (_enregistrement) return;
          _enregistrement = true;
          await _enregistrerStatistique();
          await supprimerSauvegardeAuto(_cles);
          if (mounted) _retourAccueil();
        },
        child: Text(l.reveniralacceuil),
      ),
      TextButton(
        onPressed: () {
          Navigator.of(ctx).pop();
          manuelle ? setState(() => _finManuelle = false) : _annulerDerniere();
        },
        child: Text(manuelle ? l.reprendrelapartie : l.annulerladerniereaction),
      ),
      TextButton(
        onPressed: () {
          Navigator.of(ctx).pop();
          _cleScaffold.currentState?.openDrawer();
        },
        child: Text(l.voirleresumer),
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
        final precedente = await _enregistrerStatistique();
        _enregistrement = false;
        _modifier(() {
          _revancheDe = precedente;
          _chrono = Chronometre.demarrer();
          _chibres = [];
          _historique.clear();
          _viderSaisie();
          _couleurAtout = null;
          _comptage.effacer();
          _finManuelle = false;
        });
        if (ctx.mounted) Navigator.of(ctx).pop();
        if (mounted && _siegeAtout != null) {
          _ouvrirTable(seulementAtout: true);
        }
      },
      child: Text(context.l10n.revanche, style: AppTypography.button),
    ),
  );

  // ================= ÉLÉMENTS DE L'ÉCRAN =================
  PreferredSizeWidget _buildBarre() => BarreApp(
    '$titrePartie - ${_nompartie.isEmpty ? context.l10n.nouvellepartie : _nompartie}',
    retourAuto: false,
    actions: [_buildMenu()],
  );

  Widget _buildMenu() => MenuPartie(
    peutAnnuler: _annulable,
    onAnnuler: _annulerDerniere,
    onSauvegarder: _dialogueSauvegarde,
    onCharger: _dialogueChargement,
    onSpecial: _ouvrirSpecial,
    onRegles: () => Page_Regles.ouvrir(context, mode),
    onTerminer: _confirmerTerminer,
    onQuitterEtSauver: _quitterEtSauver,
    onQuitter: _quitterSansSauver,
    disposition: _disposition,
    onDisposition: _changerDisposition,
    barres: _barres,
    onBarres: _changerBarres,
    atout: _suiviAtout,
    onAtout: _basculerAtout,
    onTable: _joueurs1.isEmpty && _joueurs2.isEmpty ? null : _ouvrirTable,
  );

  Widget _buildPanneau() => PanneauHistorique(
    nom1: _nomEquipe(1),
    nom2: _nomEquipe(2),
    historique: _historique,
    tours: _tours,
    nomAtout: _nomAtoutDuPli,
    nomsChibres: _nomsChibresDuPli,
    nomJoueur: _nomJoueur,
    onRevenir: _confirmerRetour,
  );

  Widget _buildCarteEquipe(int equipe) => Expanded(
    child: CarteEquipe(
      equipe: equipe,
      nom: _nomVisible(equipe),
      joueurs: _joueursVisibles(equipe),
      mode: mode,
      suiviAtout: _siegeAtout != null,
      joueurAtout: _nomAtout(equipe),
    ),
  );

  Widget _buildEquipes() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.sm,
      AppSpacing.xs,
      AppSpacing.sm,
      0,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCarteEquipe(1),
        const SizedBox(width: AppSpacing.md),
        _buildCarteEquipe(2),
      ],
    ),
  );

  /// Garde la place des cartes fermées : ouvertes, elles passent par-dessus
  /// la suite de la page sans la déplacer.
  Widget _buildPlaceEquipes() => Visibility.maintain(
    visible: false,
    child: ExcludeFocus(child: _buildEquipes()),
  );

  Widget _buildObjectif() => LigneObjectif(
    objectif1: _objectif1,
    objectif2: _objectif2,
    separes: objectifsSepares,
    onChangerVue: () => _changerBarres(!_barres),
  );

  Widget _buildScores() => !_barres
      ? CerclesScore(
          total1: _total1,
          total2: _total2,
          objectif1: _objectif1,
          objectif2: _objectif2,
        )
      : VueBatons(equipe1: _batons(1), equipe2: _batons(2));

  Batons _batons(int equipe) =>
      Batons.depuis(_historique.map((e) => _pointsDe(e, equipe)));

  /// Bouton de l'équipe, sous sa saisie ; null : réglage désactivé.
  Widget? _buildDernierPli(int equipe) => _demandeDernierPli
      ? BoutonDernierPli(
          choisi: _dernierPliEffectif == equipe,
          onPressed: () => _choisirDernierPli(equipe),
        )
      : null;

  Widget _buildSaisie() {
    Widget colonne(int equipe) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChampPoints(
            controleur: equipe == 1 ? _saisie1 : _saisie2,
            invalide: equipe == 1 ? _invalide1 : _invalide2,
            onChanged: (v) => _completer(equipe, v),
          ),
          if (_buildDernierPli(equipe) case final bouton?) ...[
            const SizedBox(height: AppSpacing.xs),
            bouton,
          ],
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        colonne(1),
        const SizedBox(width: AppSpacing.md),
        colonne(2),
      ],
    );
  }

  Widget _buildBoutonValider() => BoutonValider(
    actif: _saisieValide,
    raison: _raisonBlocage,
    onPressed: ajouterPli,
  );

  Widget _buildCouleurs() => ChoixCouleur(
    choisie: _couleurAtout,
    onChoix: _choisirCouleur,
    onComptage: _ouvrirComptage,
    action: _siegeInitial == null ? null : _buildChibre(),
  );

  Widget _buildChibre() =>
      BoutonChibre(onPressed: _peutChibrer ? _chibrer : null);

  Widget _buildTourDouble() => Etiquette(context.l10n.tourdouble);

  Widget _buildAnnonces() => ZoneAnnonces(onAnnonce: _ouvrirAnnonces);

  Widget _buildHistorique() => BoutonHistorique(
    onPressed: () => _cleScaffold.currentState?.openDrawer(),
    onGraphique: _ouvrirGraphique,
  );

  /// ORDRE des blocs de l'écran : déplacer une ligne pour réorganiser.
  Widget _buildDisposition() {
    const petit = SizedBox(height: AppSpacing.sm);
    const separateur = Divider();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Stack(
              children: [
                Column(
                  children: [
                    if (_equipesVisibles) _buildPlaceEquipes(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Column(
                        children: [
                          petit,
                          RappelVariante(_variante),
                          _buildObjectif(),
                          _buildScores(),
                          petit,
                          separateur,
                          _buildCouleurs(),
                          if (_tourDouble) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _buildTourDouble(),
                          ],
                          petit,
                          _buildSaisie(),
                          petit,
                          _buildBoutonValider(),
                          separateur,
                          _buildAnnonces(),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_equipesVisibles)
                  Positioned(top: 0, left: 0, right: 0, child: _buildEquipes()),
              ],
            ),
          ),
        ),
        _buildHistorique(),
      ],
    );
  }

  // ================= UNE MOITIÉ PAR ÉQUIPE =================
  Widget _buildMoitie(int equipe) {
    final un = equipe == 1;
    return MoitieEquipe(
      nom: _nomVisible(equipe),
      joueurs: _joueursVisibles(equipe),
      mode: mode,
      suiviAtout: _siegeAtout != null,
      joueurAtout: _nomAtout(equipe),
      total: un ? _total1 : _total2,
      totalAdverse: un ? _total2 : _total1,
      objectif: un ? _objectif1 : _objectif2,
      objectifAdverse: un ? _objectif2 : _objectif1,
      batons: _batons(equipe),
      barres: _barres,
      saisie: un ? _saisie1 : _saisie2,
      invalide: un ? _invalide1 : _invalide2,
      onSaisie: (v) => _completer(equipe, v),
      dernierPli: _buildDernierPli(equipe),
      onAnnonces: () => _ouvrirAnnonces(equipe),
    );
  }

  Widget _buildPanneauAnnonces(int equipe) {
    final autre = equipe == 1 ? 2 : 1;
    final adverse = _plusGrosseAnnonce(autre);
    final attente = _panneaux[equipe];
    // La confirmation disparaît si l'annonce adverse a changé entre-temps
    final conflit =
        attente != null && adverse > 0 && _valeurAnnonce(attente) >= adverse
        ? attente
        : null;
    final sansAuteur = _sansAuteur[equipe];
    return PanneauAnnoncesEquipe(
      question: sansAuteur == null
          ? null
          : ListeJoueursAChoisir(
              titre: context.l10n.quiannonce,
              joueurs: _joueursAChoisir(equipe),
              obligatoire: AffichageJeu.demandeNoms == DemandeNoms.obligatoire,
              onChoix: (r) => _validerAuteur(equipe, sansAuteur, r),
            ),
      nomEquipe: _nomEquipe(equipe),
      nomAdverse: _nomEquipe(autre),
      adverse: adverse,
      dejaFaites: _annoncesDuTour,
      conflit: conflit,
      onChoix: (cle) => _choisirDansPanneau(equipe, cle),
      onRetirerAdverse: () => _validerConflit(equipe, retirerAdverse: true),
      onContinuer: () => _validerConflit(equipe, retirerAdverse: false),
      onAnnulerConflit: () => setState(() => _panneaux[equipe] = null),
      onFermer: () => setState(() {
        _panneaux.remove(equipe);
      }),
    );
  }

  /// Moitié d'une équipe, avec son panneau d'annonces par-dessus.
  Widget _buildCote(int equipe) => Stack(
    fit: StackFit.expand,
    children: [
      _buildMoitie(equipe),
      if (_panneaux.containsKey(equipe)) _buildPanneauAnnonces(equipe),
    ],
  );

  Widget _buildBande() => BandeCentrale(
    menu: _buildMenu(),
    variante: _variante == Variante.classique
        ? null
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: RappelVariante(_variante)),
              if (_tourDouble) ...[
                const SizedBox(width: AppSpacing.sm),
                _buildTourDouble(),
              ],
            ],
          ),
    couleurs: _buildCouleurs(),
    valider: _buildBoutonValider(),
    onHistorique: () => _cleScaffold.currentState?.openDrawer(),
    onGraphique: _ouvrirGraphique,
  );

  /// Équipe 2 en haut (retournée), bande au milieu, équipe 1 en bas.
  Widget _buildFaceAFace() => Padding(
    padding: EdgeInsets.symmetric(vertical: margeSymetrique(context)),
    child: Column(
      children: [
        Expanded(child: RotatedBox(quarterTurns: 2, child: _buildCote(2))),
        _buildBande(),
        Expanded(child: _buildCote(1)),
      ],
    ),
  );

  /// Même disposition, sans moitié retournée : tout se lit du même côté.
  /// Équipe 1 en haut, équipe 2 en bas.
  Widget _buildMemeSens() => SafeArea(
    child: Column(
      children: [
        Expanded(child: _buildCote(1)),
        _buildBande(),
        Expanded(child: _buildCote(2)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Le bouton retour ferme d'abord les panneaux d'annonces
    return PopScope(
      canPop: _panneaux.isEmpty,
      onPopInvokedWithResult: (parti, _) {
        if (!parti) setState(_panneaux.clear);
      },
      child: Scaffold(
        key: _cleScaffold,
        onDrawerChanged: (ouvert) {
          if (!ouvert) _verifierVictoire();
        },
        drawer: _buildPanneau(),
        appBar: _deuxMoities ? null : _buildBarre(),
        resizeToAvoidBottomInset: true,
        body: switch (_disposition) {
          Disposition.normal => SafeArea(child: _buildDisposition()),
          Disposition.faceAFace => _buildFaceAFace(),
          Disposition.memeSens => _buildMemeSens(),
        },
      ),
    );
  }
}
