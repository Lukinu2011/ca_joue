/// ============================================================================
/// Page_Rams_game.dart — Partie de Ram's.
///
/// Contenu principal :
///  Tour       : _choisir(), _validerTour(), _annulerDernierTour().
///  Blind      : _premierIndex, _donneur, _basculerBlind(), _ouvrirOrdre().
///  Fin        : _verifierVictoire(), _confirmerTerminer(), _dialogueFin(),
///               _buildContenuFin(), _buildActionsFin(), _revanche().
///  Heures     : _chrono (début, actions, absences).
///  Sauvegarde : _donneesPartie(), _autoSauvegarder(), _dialogueSauvegarde(),
///               _dialogueChargement(), _appliquerDonnees(), _statistique().
///  Affichage  : _buildBarre(), _buildRegles(), _buildJoueurs(),
///               _buildDisposition() (ORDRE des blocs).
///
/// Calcul des points : models/rams.dart.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../gestionnaire_comptes.dart';
import '../../l10n/l10n_ext.dart';
import '../../localisation.dart';
import '../../models/affichage_jeu.dart';
import '../../models/chronometre.dart';
import '../../models/courbe_points.dart';
import '../../models/rams.dart';
import '../../partie_enregistree.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../../widgets/barre_app.dart';
import '../../widgets/confirmation.dart';
import '../../widgets/icone_pomme.dart';
import '../../widgets/jeu_equipes/ordre_atout.dart';
import '../../widgets/jeu_equipes/saisie.dart';
import '../../widgets/menu_partie.dart';
import '../../widgets/page_partie.dart';
import '../../widgets/messages.dart';
import '../../widgets/pomme/classement.dart';
import '../../widgets/rams/carte_joueur_rams.dart';
import '../../widgets/rams/historique_rams.dart';
import '../../widgets/sauvegardes.dart';
import '../Page_Graphique.dart';
import '../Page_Regles.dart';
import 'Page_Rams_setup.dart';

class Page_Rams_game extends StatefulWidget {
  final bool ouvrirchargementauto;
  final String nompartie;
  final String objectif; // vide : ScoresRams.objectifInitial
  final String penalite; // vide : ScoresRams.penaliteInitiale
  final List<Map<String, String>> joueurs;
  final bool antiHoraire;
  final String? donneur; // id : a la carte du plot au premier tour

  const Page_Rams_game({
    super.key,
    required this.nompartie,
    required this.objectif,
    required this.penalite,
    required this.joueurs,
    this.antiHoraire = true,
    this.donneur,
    this.ouvrirchargementauto = false,
  });

  static Future<bool> peutcharger() =>
      aDesSauvegardes(ClesSauvegarde.partie('rams'));

  @override
  State<Page_Rams_game> createState() => _Page_Rams_gameState();
}

class _Page_Rams_gameState extends State<Page_Rams_game> {
  static final ClesSauvegarde _cles = ClesSauvegarde.partie('rams');

  final _cleScaffold = GlobalKey<ScaffoldState>();
  late bool _chargementAuto = widget.ouvrirchargementauto;
  late String _nompartie = widget.nompartie;
  late int _objectif = _lireObjectif(widget.objectif);
  late int _penalite = _lirePenalite(widget.penalite);
  late List<Map<String, String>> _joueurs = [...widget.joueurs];
  final List<TourRams> _tours = [];

  /// Tour en cours : joueur → plis (null : passe). Absent : pas indiqué.
  final Map<int, int?> _saisie = {};
  int? _blindPar; // tour en cours : qui a pris la blind

  /// Tour en cours : id de celui qui peut prendre la blind en premier.
  late String? _premier = _apresDonneur(widget.donneur);
  late bool _antiHoraire = widget.antiHoraire;
  Chronometre? _chrono = Chronometre.demarrer(); // null : ancienne partie
  String? _revancheDe; // id de la partie juste avant
  bool _enregistrement = false; // un double appui l'enregistrerait deux fois

  static int _lireObjectif(dynamic v) {
    final lu = int.tryParse('$v') ?? 0;
    return lu > 0 ? lu : ScoresRams.objectifInitial;
  }

  static int _lirePenalite(dynamic v) =>
      int.tryParse('$v') ?? ScoresRams.penaliteInitiale;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    Localisation.preparer();
    if (_chargementAuto) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _dialogueChargement(),
      );
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable(); // l'écran ne reste plus allumé après la partie
    super.dispose();
  }

  // ================= VALEURS CALCULÉES =================
  ScoresRams get _scores => ScoresRams(
    tours: _tours,
    nbJoueurs: _joueurs.length,
    penalite: _penalite,
  );

  List<String> get _noms => [for (final j in _joueurs) j['nom'] ?? ''];

  int get _plisRestants =>
      ScoresRams.plisParTour - _saisie.values.fold(0, (s, p) => s + (p ?? 0));

  /// Si tout le monde passe, le tour compte pour rien mais la donne tourne.
  bool get _tourComplet =>
      _saisie.length == _joueurs.length &&
      (_plisRestants == 0 || _saisie.values.every((p) => p == null));

  /// Pourquoi le tour ne peut pas encore être validé.
  String get _raisonBlocage => _plisRestants > 0
      ? context.l10n.plisarepartir(_plisRestants)
      : context.l10n.joueursacompleter;

  // ================= BLIND =================
  bool get _avecBlind => _joueurs.length < ScoresRams.joueursSansBlind;

  /// Peut prendre la blind en premier ; null : pas désigné.
  int? get _premierIndex {
    final i = _joueurs.indexWhere((j) => j['id'] == _premier);
    return _premier == null || i == -1 ? null : i;
  }

  /// Le joueur d'avant : il peut prendre la carte retournée sur le plot.
  int? get _donneur => switch (_premierIndex) {
    null => null,
    final i => joueurSuivant(
      i,
      _joueurs.length,
      antiHoraire: _antiHoraire,
      pas: -1,
    ),
  };

  /// Id du joueur suivant : il peut prendre la blind en premier.
  String? _apresDonneur(String? donneur) {
    final i = _joueurs.indexWhere((j) => j['id'] == donneur);
    if (donneur == null || i == -1) return null;
    final suivant = joueurSuivant(
      i,
      _joueurs.length,
      antiHoraire: _antiHoraire,
    );
    return _joueurs[suivant]['id'];
  }

  /// Un seul joueur la prend ; il ne peut plus passer.
  void _basculerBlind(int joueur) => setState(() {
    if (_blindPar == joueur) {
      _blindPar = null;
      return;
    }
    _blindPar = joueur;
    if (_saisie[joueur] == null) _saisie.remove(joueur);
  });

  Future<void> _ouvrirOrdre({bool revanche = false}) async {
    final donneur = _donneur;
    final choix = await dialogueBlind(
      context,
      mode: 'rams',
      joueurs: _joueurs,
      antiHoraire: _antiHoraire,
      idBlind: donneur == null ? null : _joueurs[donneur]['id'],
      plot: true,
      seulementBlind: revanche,
      avecPins: true,
    );
    if (choix == null || !mounted) return;
    final ordre = [
      for (final c in choix.joueurs)
        _joueurs.indexWhere((j) => j['id'] == c['id']),
    ];
    setState(() {
      final tours = [for (final t in _tours) t.reordonner(ordre)];
      final saisie = {
        for (final (nouveau, ancien) in ordre.indexed)
          if (_saisie.containsKey(ancien)) nouveau: _saisie[ancien],
      };
      _joueurs = [for (final i in ordre) _joueurs[i]];
      _tours.setAll(0, tours);
      _saisie
        ..clear()
        ..addAll(saisie);
      if (_blindPar case final i?) _blindPar = ordre.indexOf(i);
      _antiHoraire = choix.antiHoraire;
      _premier = _apresDonneur(choix.idBlind);
    });
    _autoSauvegarder();
  }

  // ================= TOUR =================
  /// Toucher le choix actuel l'enlève.
  void _choisir(int joueur, int? plis) => setState(() {
    if (_saisie.containsKey(joueur) && _saisie[joueur] == plis) {
      _saisie.remove(joueur);
    } else {
      _saisie[joueur] = plis;
    }
  });

  void _validerTour() {
    Sons.jouer(Son.tourRams);
    setState(() {
      final premier = _premierIndex;
      _tours.add(
        TourRams(
          [for (var j = 0; j < _joueurs.length; j++) _saisie[j]],
          plot: _donneur,
          premier: premier,
          blind: _blindPar,
          heure: _chrono?.noter(),
        ),
      );
      _saisie.clear();
      _blindPar = null;
      if (premier != null) {
        final suivant = joueurSuivant(
          premier,
          _joueurs.length,
          antiHoraire: _antiHoraire,
        );
        _premier = _joueurs[suivant]['id'];
      }
    });
    _autoSauvegarder();
    _verifierVictoire();
  }

  /// Le tour annulé revient dans la saisie, pour le corriger.
  void _annulerDernierTour() {
    if (_tours.isEmpty) return;
    Sons.jouer(Son.annulation);
    _chrono?.noter();
    setState(() {
      final tour = _tours.removeLast();
      _saisie
        ..clear()
        ..addAll(tour.plis.asMap());
      _blindPar = tour.blind;
      if (tour.premier case final i?) _premier = _joueurs[i]['id'];
    });
    _autoSauvegarder();
  }

  // ================= SAUVEGARDE =================
  Map<String, dynamic> _donneesPartie(String nomSauvegarde) => {
    'nomSauvegarde': nomSauvegarde,
    'nompartie': _nompartie,
    'objectif': _objectif,
    'penalite': _penalite,
    'joueurs': _joueurs,
    'tours': [for (final t in _tours) t.toJson()],
    'antiHoraire': _antiHoraire,
    'premier': ?_premier,
    'chrono': ?_chrono?.toJson(),
    'revancheDe': ?_revancheDe,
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
      nomInitial: _nompartie.isEmpty ? l.nouvellepartie : _nompartie,
      messageSucces: l.partiesauvegardee,
      donnees: _donneesPartie,
    );
  }

  static List<Map<String, String>> _lireJoueurs(dynamic brut) => [
    for (final j in (brut as List?) ?? const []) Map<String, String>.from(j),
  ];

  Future<void> _dialogueChargement() {
    final l = context.l10n;
    return dialogueChargement(
      context,
      cles: _cles,
      titre: l.chargerunepartie,
      bloquant: true,
      lignes: (data) {
        final nom = (data['nompartie'] ?? '').toString();
        final joueurs = _lireJoueurs(data['joueurs']);
        final scores = ScoresRams(
          tours: ScoresRams.lireTours(data['tours']),
          nbJoueurs: joueurs.length,
          penalite: _lirePenalite(data['penalite']),
        );
        return [
          '${l.nompartie} : ${nom.isEmpty ? l.nouvellepartie : nom}',
          for (final (i, j) in joueurs.indexed)
            '• ${j['nom'] ?? ''} : ${scores.score(i)} ${l.pts}',
        ];
      },
      encadre: (data) =>
          '${l.objectif} : ${_lireObjectif(data['objectif'])} ${l.pts}',
      onCharger: _appliquerDonnees,
      onAnnuler: () {
        if (!_chargementAuto || !mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Page_Rams_setup()),
        );
      },
    );
  }

  Future<void> _appliquerDonnees(Map<String, dynamic> data) async {
    try {
      final joueurs = _lireJoueurs(data['joueurs']);
      final tours = ScoresRams.lireTours(data['tours']);
      setState(() {
        _joueurs = joueurs;
        _tours
          ..clear()
          ..addAll(tours);
        _saisie.clear();
        _blindPar = null;
        _antiHoraire = data['antiHoraire'] != false;
        _premier = data['premier']?.toString();
        _chrono = Chronometre.fromJson(data['chrono'])?..reprendre();
        _revancheDe = data['revancheDe']?.toString();
        _nompartie = data['nompartie']?.toString() ?? _nompartie;
        _objectif = _lireObjectif(data['objectif']);
        _penalite = _lirePenalite(data['penalite']);
      });
      _autoSauvegarder();
      afficherSucces(context, context.l10n.partiechargeeavecsucces);
    } catch (e) {
      afficherErreur(context, '${context.l10n.erreurlorsdelapplication}$e');
      return;
    }
    _chargementAuto = false;
    await Page_Rams_setup.sauvegarderlaconfigauto(
      nompartie: _nompartie,
      objectif: '$_objectif',
      penalite: '$_penalite',
      joueur: _joueurs,
      antiHoraire: _antiHoraire,
    );
    if (mounted) _verifierVictoire(); // sauvegardée juste après la fin
  }

  /// Enregistre la partie complète pour les statistiques ; retourne son id.
  Future<String> _statistique({required bool manuelle}) async {
    final maintenant = DateTime.now().millisecondsSinceEpoch;
    await GestionComptes.enregistrerPartie(
      PartieEnregistree(
        mode: 'rams',
        id: '$maintenant',
        dateInt: maintenant,
        nom: _nompartie,
        objectif: _objectif,
        joueursRams: [
          for (final j in _joueurs)
            JoueurPartie(id: j['id'] ?? '', nom: j['nom'] ?? ''),
        ],
        toursRams: [..._tours],
        penaliteRams: _penalite,
        finManuelle: manuelle,
        chrono: _chrono,
        revancheDe: _revancheDe,
        lieu: await Localisation.lire(),
        antiHoraire: _antiHoraire,
      ),
    );
    return '$maintenant';
  }

  // ================= FIN DE PARTIE =================
  /// Tout le monde finit le tour ; le plus haut score gagne.
  void _verifierVictoire() {
    if (_scores.atteint(_objectif)) _dialogueFin(manuelle: false);
  }

  Future<void> _confirmerTerminer() async {
    final l = context.l10n;
    final ok = await confirmer(
      context,
      titre: l.terminerlapartie,
      message: l.terminerramsmessage,
      action: l.terminer,
    );
    if (ok && mounted) _dialogueFin(manuelle: true);
  }

  void _dialogueFin({required bool manuelle}) {
    Sons.jouer(Son.victoire);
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
          child: SingleChildScrollView(child: _buildContenuFin()),
        ),
        actions: _buildActionsFin(ctx, manuelle),
      ),
    );
  }

  Widget _buildContenuFin() {
    final l = context.l10n;
    final scores = _scores;
    final premiers = scores.premiers;
    final classement = [
      for (final j in scores.classement)
        ResultatJoueur(_noms[j], scores.score(j), 0),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          premiers.length == 1
              ? l.joueurgagne(_noms[premiers.single])
              : '${l.egalite}${premiers.map((j) => _noms[j]).join(', ')}',
          textAlign: TextAlign.center,
          style: AppTypography.subtitle,
        ),
        const SizedBox(height: AppSpacing.lg),
        // Le podium donnerait des places différentes aux premiers à égalité
        if (premiers.length == 1) Podium(classement: classement),
        for (final (i, j) in scores.classement.indexed)
          if (premiers.length > 1 || i >= 3)
            LigneClassement(place: scores.place(j), joueur: classement[i]),
        const SizedBox(height: AppSpacing.lg),
        const Divider(),
        StatsRams(noms: _noms, scores: scores, objectif: _objectif),
      ],
    );
  }

  List<Widget> _buildActionsFin(BuildContext ctx, bool manuelle) {
    final l = context.l10n;
    return [
      TextButton(
        onPressed: () async {
          if (_enregistrement) return;
          _enregistrement = true;
          await _statistique(manuelle: manuelle);
          await supprimerSauvegardeAuto(_cles);
          if (mounted) _retourAccueil();
        },
        child: Text(l.reveniralacceuil),
      ),
      TextButton(
        onPressed: () {
          Navigator.of(ctx).pop();
          if (!manuelle) _annulerDernierTour();
        },
        child: Text(manuelle ? l.reprendrelapartie : l.annulerladerniereaction),
      ),
      const Divider(),
      Center(
        child: ElevatedButton(
          onPressed: () => _revanche(ctx, manuelle),
          child: Text(l.revanche, style: AppTypography.button),
        ),
      ),
    ];
  }

  Future<void> _revanche(BuildContext ctx, bool manuelle) async {
    if (_enregistrement) return;
    _enregistrement = true;
    final precedente = await _statistique(manuelle: manuelle);
    _enregistrement = false;
    if (!mounted) return;
    setState(() {
      _revancheDe = precedente;
      _chrono = Chronometre.demarrer();
      _tours.clear();
      _saisie.clear();
      _blindPar = null;
    });
    await _autoSauvegarder();
    if (ctx.mounted) Navigator.of(ctx).pop();
    if (_premierIndex != null && mounted) await _ouvrirOrdre(revanche: true);
  }

  // ================= QUITTER =================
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

  void _ouvrirGraphique() => Page_Graphique.ouvrir(
    context,
    CourbePoints(
      noms: _noms,
      pauses: _chrono?.pauses ?? const [],
      objectifs: [(nom: null, valeur: _objectif.toDouble())],
      evenements: [
        for (final t in _tours)
          CourbePoints.evenementRams(t.plis, _penalite, t.heure),
      ],
    ),
  );

  // ================= ÉLÉMENTS DE L'ÉCRAN =================
  PreferredSizeWidget _buildBarre() => BarreApp(
    '${context.l10n.partiederams} - ${_nompartie.isEmpty ? context.l10n.nouvellepartie : _nompartie}',
    retourAuto: false,
    actions: [
      MenuPartie(
        peutAnnuler: _tours.isNotEmpty,
        onAnnuler: _annulerDernierTour,
        onSauvegarder: _dialogueSauvegarde,
        onCharger: _dialogueChargement,
        onRegles: () => Page_Regles.ouvrir(context, 'rams'),
        onTerminer: _confirmerTerminer,
        onQuitterEtSauver: _quitterEtSauver,
        onQuitter: _quitterSansSauver,
        blind: true,
        plot: true,
        onTable: _ouvrirOrdre,
        barres: AffichageJeu.barres('rams'),
        onBarres: (v) => setState(() {
          AffichageJeu.definirBarres('rams', v);
        }),
        progression: AffichageJeu.progression('rams'),
        onProgression: (v) => setState(() {
          AffichageJeu.definirProgression('rams', v);
        }),
        onSkinPomme: (v) => setState(() {
          AffichageJeu.definirSkinPomme(v);
        }),
      ),
    ],
  );

  Widget _buildRegles() {
    final l = context.l10n;
    return Column(
      children: [
        Text(
          '${l.objectif} : $_objectif ${l.pts}',
          style: AppTypography.title,
        ),
        TextePomme(
          l.pommevaut(-_penalite),
          style: AppTypography.caption,
        ),
      ],
    );
  }

  Widget _buildJoueur(BuildContext context, int j) {
    final scores = _scores;
    return CarteJoueurRams(
      id: _joueurs[j]['id'],
      nom: _noms[j],
      score: scores.score(j),
      plis: scores.plis(j),
      pommes: scores.pommes(j),
      oiseaux: scores.oiseaux(j),
      barres: AffichageJeu.barres('rams'),
      modeProgression: AffichageJeu.progression('rams'),
      progression: (scores.score(j) / _objectif).clamp(0.0, 1.0),
      place: _tours.isEmpty ? null : scores.place(j),
      cartePlot: _donneur == j,
      blindPremier: _avecBlind && _premierIndex == j,
      blindPrise: _blindPar == j,
      onBlind: _avecBlind ? () => _basculerBlind(j) : null,
      saisie: ChoixPlis(
        peutPasser: _blindPar != j,
        choisi: _saisie.containsKey(j),
        plis: _saisie[j],
        maximum: _plisRestants + (_saisie[j] ?? 0),
        onChoix: (plis) => _choisir(j, plis),
      ),
    );
  }

  Widget _buildJoueurs() => ListView.builder(
    itemCount: _joueurs.length,
    itemBuilder: _buildJoueur,
  );

  Widget _buildBoutonValider() => BoutonValider(
    actif: _tourComplet,
    raison: _raisonBlocage,
    onPressed: _validerTour,
  );

  Widget _buildHistorique() => BoutonHistorique(
    onPressed: () => _cleScaffold.currentState?.openDrawer(),
    onGraphique: _ouvrirGraphique,
  );

  /// ORDRE des blocs de l'écran : déplacer une ligne pour réorganiser.
  Widget _buildDisposition() => Padding(
    padding: const EdgeInsets.all(AppSpacing.xs),
    child: Column(
      children: [
        _buildRegles(),
        const Divider(height: AppSpacing.md),
        Expanded(child: _buildJoueurs()),
        const SizedBox(height: AppSpacing.xs),
        _buildBoutonValider(),
        const SizedBox(height: AppSpacing.sm),
        _buildHistorique(),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => PagePartie(
    cleScaffold: _cleScaffold,
    child: Scaffold(
      key: _cleScaffold,
      drawer: PanneauHistoriqueRams(
        noms: _noms,
        tours: _tours,
        penalite: _penalite,
      ),
      appBar: _buildBarre(),
      body: SafeArea(child: _buildDisposition()),
    ),
  );
}
