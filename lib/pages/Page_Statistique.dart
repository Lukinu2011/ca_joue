/// ============================================================================
/// Page_Statistique.dart — Statistiques des joueurs et des parties.
///
/// Contenu principal :
///  - _chargerEtTrierDonnees() / _trierListe() : lecture et tri des joueurs.
///  - _partiesAffichees() : parties du mode, filtrées et triées.
///  - _ouvrirFiltresParties() / _ouvrirFiltresJoueurs() / _supprimerPartie().
///  - _VueJoueurs / _VueParties : les deux vues de la page.
///  - _garder() / _changerPeriode() : période et lieu, pour les deux vues.
///  - _OutilsStats / _MenuTri / _BarreRechercheFiltre : menus et recherche
///    (widgets/statistiques/outils_stats.dart).
///  - _CarteJoueur / _CartePartieEnregistree / _CartePartieStat : cartes.
///  - _StatsGlobales* / _TableauDetails / _BlocEquipe : détails.
///  - _ToursAtout : qui a fait atout à chaque tour, et la couleur.
///  - _DialogueFiltres* / _DialogueSuppressionPartie : fenêtres.
///
/// Chaque élément visuel est un widget dédié : pour réorganiser la page,
/// déplacer les widgets dans Page_Statistiques.build().
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../compte_joueur.dart';
import '../partie_stat.dart';
import '../partie_enregistree.dart';
import '../gestionnaire_comptes.dart';
import '../l10n/l10n_ext.dart';
import '../models/annonces.dart';
import '../models/courbe_points.dart';
import '../models/lieu.dart';
import '../models/periode.dart';
import '../models/variante.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import '../theme/retour_haptique.dart';
import '../widgets/choix_variante.dart';
import 'Page_Calendrier.dart';
import 'Page_Carte.dart';
import 'Page_Graphique.dart';
import '../widgets/couleurs_cartes.dart';
import '../widgets/etiquette.dart';
import '../widgets/graphique_points.dart';
import '../widgets/icone_pomme.dart';
import '../widgets/statistiques/outils_stats.dart';

// ============================================================================
//  CONVENTION DE CE FICHIER
//  Chaque élément visuel de la page est un widget (StatelessWidget ou
//  StatefulWidget) construit toujours de la même façon :
//    1. un commentaire de description en haut (Rôle + Entrées)
//    2. les champs `final`
//    3. le constructeur `const`
//    4. le `build`
//  La page (Page_Statistiques) garde l'état et la logique ; les widgets
//  ne font qu'afficher ce qu'on leur donne et renvoyer les actions.
// ============================================================================

// ============================================================================
//  ÉNUMÉRATIONS
// ============================================================================

enum ModeJeu { jass, mise, pomme, rams }

/// Filtre des invités (joueurs sans compte) dans la vue « Joueurs ».
enum FiltreInvites { tous, masquer, seulement }

/// Par défaut, les invités sont cachés dans la vue « Joueurs ».
const FiltreInvites _filtreInvitesParDefaut = FiltreInvites.masquer;

/// Les joueurs cochés sont-ils les seuls affichés, ou sont-ils cachés ?
enum ModeSelectionJoueurs { voir, cacher }

/// Ce que montre la page : les parties ou les joueurs (comptes + invités).
enum VueStats { parties, joueurs }

/// Critères de tri de la vue « Parties ».
enum CritereTriPartie {
  date,
  lieu,
  points,
  objectif,
  ratioPlis, // Jass / Mise
  ratioAnnonces, // Jass / Mise
  ratioPommes, // Pomme
}

enum CritereTri {
  // Communs / Jass / Mise
  victoires,
  defaites,
  nuls,
  parties,
  ratioVictoires,

  // Jass & Mise uniquement
  points,
  plies,
  annonces,
  ratioplie,
  ratioannonce,

  // Pomme uniquement
  totalPointsPomme,
  totalPommes,
  totalNet,
  ratioPommes,

  // Ram's uniquement
  totalPointsRams,
  totalPommesRams,
}

// ============================================================================
//  TYPES ET FONCTIONS UTILITAIRES (pas de widgets ici)
// ============================================================================

/// Donne le nom à afficher pour un joueur d'une partie.
typedef _NomJoueurPartie = String Function(JoueurPartie joueur);

/// Résultat de la fenêtre « Filtrer les parties ».
class _FiltresPartiesChoisis {
  final Set<String> joueurs;
  final Set<String> parties;
  final Set<Variante> variantes;
  final ModeSelectionJoueurs mode;

  const _FiltresPartiesChoisis({
    required this.joueurs,
    required this.parties,
    required this.variantes,
    required this.mode,
  });
}

/// Résultat de la fenêtre « Filtrer les joueurs ».
class _FiltresJoueursChoisis {
  final FiltreInvites invites;
  final ModeSelectionJoueurs mode;
  final Set<String> choisis;

  const _FiltresJoueursChoisis({
    required this.invites,
    required this.mode,
    required this.choisis,
  });
}

/// Une ligne d'un tableau de détails (plis ou annonces) : nom, quantité, points.
class _LigneDetail {
  final String nom;
  final int quantite;
  final int points;

  const _LigneDetail({
    required this.nom,
    required this.quantite,
    required this.points,
  });
}

String _nomAffiche(CompteJoueur j) => "${j.prenom} ${j.nom}".trim();

/// Titre d'une partie enregistrée : son nom, ou « Partie » s'il est vide.
String _titrePartie(AppLocalizations l, PartieEnregistree p) =>
    p.nom.trim().isEmpty ? l.partie : p.nom.trim();

/// _InfosPartie
/// Rôle   : « Revanche de … » (la partie d'avant) et durée, si connues.
/// Entrées: [partie] partie enregistrée ; [precedente] partie dont c'est la
///          revanche, null si elle a été supprimée ; [lieu] son nom.
class _InfosPartie extends StatelessWidget {
  final PartieEnregistree partie;
  final PartieEnregistree? precedente;
  final String? lieu;

  const _InfosPartie({
    required this.partie,
    required this.precedente,
    required this.lieu,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final avant = precedente;
    final duree = partie.duree;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (partie.revancheDe != null) ...[
          Etiquette(l.revanche),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            avant == null
                ? l.revanchesupprimee
                : l.revanchede(_titrePartie(l, avant), _formatDate(avant.date)),
            style: AppTypography.caption,
          ),
        ],
        if (lieu case final nom?)
          Text('${l.lieu} : $nom', style: AppTypography.caption),
        if (duree != null)
          Text(
            l.dureepartie(
              duree.inHours > 0
                  ? '${duree.inHours} h ${duree.inMinutes.remainder(60)} min'
                  : '${duree.inMinutes} min',
            ),
            style: AppTypography.caption,
          ),
      ],
    );
  }
}

String _formatDate(DateTime d) {
  String deux(int n) => n.toString().padLeft(2, '0');
  return "${deux(d.day)}/${deux(d.month)}/${d.year} ${deux(d.hour)}:${deux(d.minute)}";
}

/// Pourcentage de [valeur] sur [total], avec une décimale.
String _pourcentage(num valeur, num total) =>
    total > 0 ? (valeur / total * 100).toStringAsFixed(1) : '0.0';

Color _couleurPlace(int place) => place == 1
    ? AppColors.podiumOr
    : (place == 2
          ? AppColors.podiumArgent
          : (place == 3 ? AppColors.podiumBronze : AppColors.podiumAutre));

// --- Statistiques d'un joueur selon le mode de jeu -------------------------

int _getParties(CompteJoueur j, ModeJeu mode) => switch (mode) {
  ModeJeu.jass => j.nbPartiesJass,
  ModeJeu.mise => j.nbPartiesMise,
  ModeJeu.pomme => j.nbPartiesPomme,
  ModeJeu.rams => j.nbPartiesRams,
};

int _getVictoires(CompteJoueur j, ModeJeu mode) => switch (mode) {
  ModeJeu.jass => j.nbVictoiresJass,
  ModeJeu.mise => j.nbVictoiresMise,
  ModeJeu.pomme => j.nbVictoiresPomme,
  ModeJeu.rams => j.nbVictoiresRams,
};

int _getDefaites(CompteJoueur j, ModeJeu mode) => switch (mode) {
  ModeJeu.jass => j.nbDefaitesJass,
  ModeJeu.mise => j.nbDefaitesMise,
  ModeJeu.pomme => j.nbDefaitesPomme,
  ModeJeu.rams => j.nbDefaitesRams,
};

int _getNuls(CompteJoueur j, ModeJeu mode) => switch (mode) {
  ModeJeu.jass => j.nbNulsJass,
  ModeJeu.mise => j.nbNulsMise,
  ModeJeu.pomme => 0,
  ModeJeu.rams => j.nbNulsRams,
};

double _getRatioVictoires(CompteJoueur j, ModeJeu mode) => switch (mode) {
  ModeJeu.jass => j.ratioVictoiresJass,
  ModeJeu.mise => j.ratioVictoiresMise,
  ModeJeu.pomme => j.ratioVictoiresPomme,
  ModeJeu.rams => j.ratioVictoiresRams,
};

List<PartieStat> _getPartiesList(CompteJoueur j, ModeJeu mode) =>
    switch (mode) {
      ModeJeu.jass => j.partiesJass,
      ModeJeu.mise => j.partiesMise,
      ModeJeu.pomme => j.partiesPomme,
      ModeJeu.rams => j.partiesRams,
    };

// ============================================================================
//  PAGE
// ============================================================================

/// Page_Statistiques
/// Rôle   : page des statistiques. Elle garde tout l'état (mode, vue, tris,
///          filtres, données) et toute la logique (chargement, tri, filtrage,
///          ouverture des fenêtres, suppression) ; l'affichage est délégué
///          aux widgets de ce fichier.
/// Entrées: aucune.
class Page_Statistiques extends StatefulWidget {
  const Page_Statistiques({super.key});

  @override
  State<Page_Statistiques> createState() => _Page_StatistiquesState();
}

class _Page_StatistiquesState extends State<Page_Statistiques> {
  List<CompteJoueur> _joueurs = [];
  bool _chargement = true;
  CritereTri _critereActuel = CritereTri.victoires;
  ModeJeu _modeActuel = ModeJeu.jass;

  // Période et lieu : pour les deux vues et tous les jeux
  Periode _periode = Periode.tout;
  int? _lieuChoisi; // position dans _lieux
  List<LieuJoue> _lieux = [];
  Map<String, int> _lieuDesParties = {}; // id de la partie → position
  bool _joueursCroissant = false;

  // Vue « Parties »
  VueStats _vue = VueStats.joueurs;
  List<PartieEnregistree> _parties = [];
  Map<String, CompteJoueur> _comptesParId = {};
  CritereTriPartie _critereParties = CritereTriPartie.date;
  bool _ordreCroissant = false; // date : la plus récente d'abord
  final Set<String> _filtreJoueurs = {};
  final Set<Variante> _filtreVariantes = {}; // vide : toutes

  // Filtres de la vue « Joueurs »
  FiltreInvites _filtreInvites = _filtreInvitesParDefaut;
  String _rechercheJoueur = ''; // recherche par nom dans la vue « Joueurs »
  ModeSelectionJoueurs _modeSelection = ModeSelectionJoueurs.voir;
  final Set<String> _selectionJoueurs = {}; // id du compte ou 'invite:nom'
  String _recherche = '';

  // Filtre des parties choisies (vue « Parties »)
  final Set<String> _selectionParties = {};
  ModeSelectionJoueurs _modeSelectionParties = ModeSelectionJoueurs.voir;

  @override
  void initState() {
    super.initState();
    _chargerEtTrierDonnees();
  }

  // --------------------------------------------------------------------------
  //  CHARGEMENT ET TRI
  // --------------------------------------------------------------------------

  void _chargerEtTrierDonnees() {
    _parties = GestionComptes.recupererToutesLesParties();
    _lieux = LieuJoue.regrouper(_parties);
    _lieuDesParties = {
      for (final (i, l) in _lieux.indexed)
        for (final p in l.parties) p.id: i,
    };
    // Le lieu choisi peut avoir perdu sa dernière partie
    if ((_lieuChoisi ?? 0) >= _lieux.length) _lieuChoisi = null;
    if (_lieux.isEmpty && _critereParties == CritereTriPartie.lieu) {
      _critereParties = CritereTriPartie.date;
      _ordreCroissant = false;
    }
    _filtrerJoueurs();
  }

  bool get _tout => _periode.estTout && _lieuChoisi == null;

  /// Période et lieu choisis.
  bool _garder(PartieEnregistree p) =>
      _periode.contient(p.dateInt) &&
      (_lieuChoisi == null || _lieuDesParties[p.id] == _lieuChoisi);

  /// Comptes + invités (joueurs sans compte), avec leurs statistiques.
  void _filtrerJoueurs() {
    final liste = GestionComptes.recupererTousLesJoueursAvecStats(
      parties: _tout ? _parties : _parties.where(_garder).toList(),
      // Les plus anciennes n'ont pas de lieu
      garderAncienne: _tout
          ? null
          : (s) => _lieuChoisi == null && _periode.contient(s.dateInt),
    );
    setState(() {
      _joueurs = _trierListe(liste, _critereActuel);
      _comptesParId = {
        for (final c in liste)
          if (!c.estInvite) c.id: c,
      };
      _chargement = false;
    });
  }

  // --------------------------------------------------------------------------
  //  PÉRIODE ET LIEU
  // --------------------------------------------------------------------------

  void _afficherPeriode(Periode periode) {
    _periode = periode;
    _filtrerJoueurs();
  }

  /// Aujourd'hui, ou la dernière partie si rien n'a été joué récemment.
  void _changerPeriode(TypePeriode type) {
    if (type == TypePeriode.tout) return _afficherPeriode(Periode.tout);
    final depart = _periode.estTout ? DateTime.now() : _periode.debut;
    final actuelle = Periode.contenant(type, depart);
    final jouees = _parties.where(_partieDuMode).map((p) => p.dateInt);
    _afficherPeriode(
      jouees.isEmpty || jouees.any(actuelle.contient)
          ? actuelle
          : Periode.contenant(
              type,
              DateTime.fromMillisecondsSinceEpoch(jouees.reduce(max)),
            ),
    );
  }

  Future<void> _choisirDate() async {
    final maintenant = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _periode.debut,
      firstDate: DateTime(2000),
      lastDate: maintenant.isAfter(_periode.debut)
          ? maintenant
          : _periode.debut,
    );
    if (date == null || !mounted) return;
    _afficherPeriode(Periode.contenant(_periode.type, date));
  }

  void _changerLieu(int? lieu) {
    _lieuChoisi = lieu;
    _filtrerJoueurs();
  }

  void _effacerPeriodeEtLieu() {
    _periode = Periode.tout;
    _lieuChoisi = null;
    _filtrerJoueurs();
  }

  String? _nomLieu(PartieEnregistree p) => switch (_lieuDesParties[p.id]) {
    final i? => nomDuLieu(context.l10n, _lieux, i),
    null => null,
  };

  List<CompteJoueur> _trierListe(List<CompteJoueur> liste, CritereTri critere) {
    final ModeJeu mode = _modeActuel;
    switch (critere) {
      case CritereTri.victoires:
        liste.sort(
          (a, b) => _getVictoires(b, mode).compareTo(_getVictoires(a, mode)),
        );
        break;
      case CritereTri.defaites:
        liste.sort(
          (a, b) => _getDefaites(b, mode).compareTo(_getDefaites(a, mode)),
        );
        break;
      case CritereTri.nuls:
        liste.sort((a, b) => _getNuls(b, mode).compareTo(_getNuls(a, mode)));
        break;
      case CritereTri.parties:
        liste.sort(
          (a, b) => _getParties(b, mode).compareTo(_getParties(a, mode)),
        );
        break;
      case CritereTri.ratioVictoires:
        liste.sort(
          (a, b) => _getRatioVictoires(
            b,
            mode,
          ).compareTo(_getRatioVictoires(a, mode)),
        );
        break;
      case CritereTri.points:
        liste.sort(
          (a, b) => mode == ModeJeu.jass
              ? b.totalPointsJass.compareTo(a.totalPointsJass)
              : b.totalPointsMise.compareTo(a.totalPointsMise),
        );
        break;
      case CritereTri.plies:
        liste.sort(
          (a, b) => mode == ModeJeu.jass
              ? b.totalPointplieJass.compareTo(a.totalPointplieJass)
              : b.totalPointplieMise.compareTo(a.totalPointplieMise),
        );
        break;
      case CritereTri.annonces:
        liste.sort(
          (a, b) => mode == ModeJeu.jass
              ? b.totalPointAnnonceJass.compareTo(a.totalPointAnnonceJass)
              : b.totalPointAnnonceMise.compareTo(a.totalPointAnnonceMise),
        );
        break;
      case CritereTri.ratioplie:
        liste.sort(
          (a, b) => mode == ModeJeu.jass
              ? b.ratioplieJass.compareTo(a.ratioplieJass)
              : b.ratioplieMise.compareTo(a.ratioplieMise),
        );
        break;
      case CritereTri.ratioannonce:
        liste.sort(
          (a, b) => mode == ModeJeu.jass
              ? b.ratioAnnonceJass.compareTo(a.ratioAnnonceJass)
              : b.ratioAnnonceMise.compareTo(a.ratioAnnonceMise),
        );
        break;
      case CritereTri.totalPointsPomme:
        liste.sort((a, b) => b.totalPointsPomme.compareTo(a.totalPointsPomme));
        break;
      case CritereTri.totalPommes:
        liste.sort((a, b) => b.totalPommesPomme.compareTo(a.totalPommesPomme));
        break;
      case CritereTri.totalNet:
        liste.sort(
          (a, b) => b.totalPointnetPomme.compareTo(a.totalPointnetPomme),
        );
        break;
      case CritereTri.ratioPommes:
        liste.sort((a, b) => b.ratioPommesPomme.compareTo(a.ratioPommesPomme));
        break;
      case CritereTri.totalPointsRams:
        liste.sort((a, b) => b.totalPointsRams.compareTo(a.totalPointsRams));
        break;
      case CritereTri.totalPommesRams:
        liste.sort((a, b) => b.totalPommesRams.compareTo(a.totalPommesRams));
        break;
    }
    return _joueursCroissant ? liste.reversed.toList() : liste;
  }

  void _changerCritereTri(CritereTri nouveauCritere) {
    setState(() {
      _critereActuel = nouveauCritere;
      _joueurs = _trierListe(_joueurs, _critereActuel);
    });
  }

  void _changerSensJoueurs(bool croissant) {
    setState(() {
      _joueursCroissant = croissant;
      _joueurs = _trierListe(_joueurs, _critereActuel);
    });
  }

  /// Les lieux de A à Z, le reste du plus grand au plus petit.
  void _changerCritereParties(CritereTriPartie critere) {
    setState(() {
      _critereParties = critere;
      _ordreCroissant = critere == CritereTriPartie.lieu;
    });
  }

  void _changerModeJeu(ModeJeu nouveauMode) {
    if (_modeActuel == nouveauMode) return;
    setState(() {
      _modeActuel = nouveauMode;
      _critereActuel = CritereTri.victoires;
      _joueursCroissant = false;
      // Les critères et filtres de la vue « Parties » dépendent du mode
      _critereParties = CritereTriPartie.date;
      _ordreCroissant = false;
      _filtreJoueurs.clear();
      _filtreVariantes.clear();
      _selectionParties.clear();
      _modeSelectionParties = ModeSelectionJoueurs.voir;
      _chargement = true;
    });
    _chargerEtTrierDonnees();
  }

  // --------------------------------------------------------------------------
  //  VUE « PARTIES » : noms, filtrage, fenêtre de filtres, suppression
  // --------------------------------------------------------------------------

  /// Null pour une statistique d'avant les parties complètes.
  _CourbeJoueur? _courbeDe(CompteJoueur joueur, PartieStat stat) {
    bool estLui(JoueurPartie j) => joueur.estInvite
        ? j.estInvite && 'invite:${j.nom.trim().toLowerCase()}' == joueur.id
        : j.id == joueur.id;
    final partie = _parties
        .where(
          (p) =>
              p.dateInt == stat.dateInt &&
              _partieDuMode(p) &&
              p.tousLesJoueurs.any(estLui),
        )
        .firstOrNull;
    if (partie == null) return null;
    final position = partie.mode == 'pomme' || partie.mode == 'rams'
        ? partie.tousLesJoueurs.indexWhere(estLui)
        : stat.equipe == '2'
        ? 1
        : 0;
    final courbe = CourbePoints.dePartie(
      partie,
      nomEquipe: context.l10n.equipenumero,
      nomJoueur: _nomJoueurPartie,
    );
    return (
      courbe: courbe.seule(position, nom: _nomAffiche(joueur)),
      position: position,
    );
  }

  bool _partieDuMode(PartieEnregistree p) => _modeActuel == ModeJeu.jass
      ? !const ['mise', 'pomme', 'rams'].contains(p.mode)
      : p.mode == _modeActuel.name;

  /// Nom d'un joueur : compte actuel, sinon nom enregistré dans la partie.
  String _nomJoueurPartie(JoueurPartie j) {
    final compte = _comptesParId[j.id];
    if (compte != null) return "${compte.prenom} ${compte.nom}".trim();
    if (j.nom.trim().isNotEmpty) return j.nom.trim();
    return j.estInvite ? context.l10n.invite : context.l10n.joueursupprime;
  }

  /// Clé de filtre : id du compte, ou nom pour les invités (leur id change
  /// à chaque partie).
  String _cleJoueur(JoueurPartie j) =>
      j.estInvite ? 'invite:${_nomJoueurPartie(j).toLowerCase()}' : j.id;

  String _nomPourCle(String cle) {
    for (final p in _parties) {
      for (final j in p.tousLesJoueurs) {
        if (_cleJoueur(j) == cle) return _nomJoueurPartie(j);
      }
    }
    return cle;
  }

  /// Parties du mode, filtrées (joueurs présents, nom) puis triées.
  List<PartieEnregistree> _partiesAffichees() {
    final String recherche = _recherche.trim().toLowerCase();
    final liste = _parties.where((p) {
      if (!_partieDuMode(p) || !_garder(p)) return false;
      if (recherche.isNotEmpty && !p.nom.toLowerCase().contains(recherche)) {
        return false;
      }
      if (_selectionParties.isNotEmpty) {
        final bool choisie = _selectionParties.contains(p.id);
        if (_modeSelectionParties == ModeSelectionJoueurs.voir && !choisie) {
          return false;
        }
        if (_modeSelectionParties == ModeSelectionJoueurs.cacher && choisie) {
          return false;
        }
      }
      if (_filtreVariantes.isNotEmpty &&
          !_filtreVariantes.contains(Variante.parNom(p.variante))) {
        return false;
      }
      if (_filtreJoueurs.isNotEmpty) {
        final presents = p.tousLesJoueurs.map(_cleJoueur).toSet();
        // Tous les joueurs choisis doivent être présents dans la partie
        if (!_filtreJoueurs.every(presents.contains)) return false;
      }
      return true;
    }).toList();

    double valeur(PartieEnregistree p) => switch (_critereParties) {
      CritereTriPartie.date => p.dateInt.toDouble(),
      CritereTriPartie.lieu => 0, // par nom, plus bas
      CritereTriPartie.points => p.pointsTotaux.toDouble(),
      CritereTriPartie.objectif => p.objectifMax.toDouble(),
      CritereTriPartie.ratioPlis => p.ratioPlis,
      CritereTriPartie.ratioAnnonces => p.ratioAnnonces,
      CritereTriPartie.ratioPommes => p.ratioPommes,
    };

    /// Sans lieu : toujours à la fin.
    int parLieu(PartieEnregistree a, PartieEnregistree b) {
      final na = _nomLieu(a)?.toLowerCase(), nb = _nomLieu(b)?.toLowerCase();
      if (na == null || nb == null) {
        return (na == null ? 1 : 0) - (nb == null ? 1 : 0);
      }
      return _ordreCroissant ? na.compareTo(nb) : nb.compareTo(na);
    }

    liste.sort((a, b) {
      if (_critereParties == CritereTriPartie.lieu) {
        final c = parLieu(a, b);
        return c != 0 ? c : b.dateInt.compareTo(a.dateInt);
      }
      final int c = valeur(a).compareTo(valeur(b));
      final int resultat = _ordreCroissant ? c : -c;
      // À égalité : la plus récente d'abord
      return resultat != 0 ? resultat : b.dateInt.compareTo(a.dateInt);
    });
    return liste;
  }

  /// Ouvre la fenêtre « Filtrer les parties » et applique son résultat.
  Future<void> _ouvrirFiltresParties() async {
    final partiesMode = _parties.where(_partieDuMode).toList()
      ..sort((a, b) => b.dateInt.compareTo(a.dateInt));

    // Joueurs présents dans les parties du mode (comptes + invités)
    final Map<String, String> options = {};
    for (final p in partiesMode) {
      for (final j in p.tousLesJoueurs) {
        options.putIfAbsent(_cleJoueur(j), () => _nomJoueurPartie(j));
      }
    }
    final joueursOrdre = options.entries.toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));

    final resultat = await _DialogueFiltresParties.ouvrir(
      context,
      joueurs: joueursOrdre,
      parties: partiesMode,
      joueursChoisis: _filtreJoueurs,
      partiesChoisies: _selectionParties,
      variantesChoisies: _filtreVariantes,
      mode: _modeSelectionParties,
    );

    if (resultat == null || !mounted) return;
    setState(() {
      _filtreJoueurs
        ..clear()
        ..addAll(resultat.joueurs);
      _filtreVariantes
        ..clear()
        ..addAll(resultat.variantes);
      _selectionParties
        ..clear()
        ..addAll(resultat.parties);
      _modeSelectionParties = resultat.mode;
    });
  }

  /// Pop-up de confirmation, puis suppression de la partie enregistrée.
  Future<void> _supprimerPartie(PartieEnregistree p) async {
    final bool? confirme = await _DialogueSuppressionPartie.ouvrir(
      context,
      partie: p,
    );
    if (confirme != true) return;

    await GestionComptes.supprimerPartie(p.id);
    if (!mounted) return;
    _chargerEtTrierDonnees(); // recharge les parties et les statistiques
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.partiesupprimee)));
  }

  // --------------------------------------------------------------------------
  //  VUE « JOUEURS » : filtrage et fenêtre de filtres
  // --------------------------------------------------------------------------

  /// Nom d'un joueur retrouvé par son id (sinon l'id lui-même).
  String _nomJoueurPourCle(String cle) =>
      _joueurs.where((j) => j.id == cle).map(_nomAffiche).firstOrNull ?? cle;

  /// Joueurs affichés : invités cachés / seuls, joueurs choisis vus / cachés.
  List<CompteJoueur> get _joueursAffiches {
    final String recherche = _rechercheJoueur.trim().toLowerCase();
    return _joueurs.where((j) {
      if (recherche.isNotEmpty &&
          !_nomAffiche(j).toLowerCase().contains(recherche)) {
        return false;
      }
      // Pas joué pendant cette période ou dans ce lieu
      if (!_tout && _getParties(j, _modeActuel) == 0) return false;
      if (_filtreInvites == FiltreInvites.masquer && j.estInvite) return false;
      if (_filtreInvites == FiltreInvites.seulement && !j.estInvite) {
        return false;
      }
      if (_selectionJoueurs.isNotEmpty) {
        final bool choisi = _selectionJoueurs.contains(j.id);
        if (_modeSelection == ModeSelectionJoueurs.voir && !choisi) {
          return false;
        }
        if (_modeSelection == ModeSelectionJoueurs.cacher && choisi) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  int get _nbFiltresJoueurs =>
      (_filtreInvites != _filtreInvitesParDefaut ? 1 : 0) +
      (_selectionJoueurs.isNotEmpty ? 1 : 0);

  void _reinitialiserFiltresJoueurs() {
    setState(() {
      _filtreInvites = _filtreInvitesParDefaut;
      _modeSelection = ModeSelectionJoueurs.voir;
      _selectionJoueurs.clear();
    });
  }

  /// Ouvre la fenêtre « Filtrer les joueurs » et applique son résultat.
  Future<void> _ouvrirFiltresJoueurs() async {
    final joueurs = [..._joueurs]
      ..sort(
        (a, b) => _nomAffiche(
          a,
        ).toLowerCase().compareTo(_nomAffiche(b).toLowerCase()),
      );

    final resultat = await _DialogueFiltresJoueurs.ouvrir(
      context,
      joueurs: joueurs,
      invites: _filtreInvites,
      mode: _modeSelection,
      choisis: _selectionJoueurs,
    );

    if (resultat == null || !mounted) return;
    setState(() {
      _filtreInvites = resultat.invites;
      _modeSelection = resultat.mode;
      _selectionJoueurs
        ..clear()
        ..addAll(resultat.choisis);
    });
  }

  // --------------------------------------------------------------------------
  //  BUILD : assemble les widgets de la page
  // --------------------------------------------------------------------------

  Widget _buildOutils(Widget tri) {
    final jouees = _parties.where(_partieDuMode);
    return _OutilsStats(
      tri: tri,
      periode: _periode,
      onTypePeriode: _changerPeriode,
      onPrecedente:
          jouees.any((p) => p.dateInt < _periode.debut.millisecondsSinceEpoch)
          ? () => _afficherPeriode(_periode.decalee(-1))
          : null,
      onSuivante: _periode.fin.isBefore(DateTime.now())
          ? () => _afficherPeriode(_periode.decalee(1))
          : null,
      onChoisirDate: _choisirDate,
      lieux: [
        for (final (i, l) in _lieux.indexed)
          (nom: nomDuLieu(context.l10n, _lieux, i), parties: l.parties.length),
      ],
      lieuChoisi: _lieuChoisi,
      onLieu: _changerLieu,
    );
  }

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;
    final bool vueParties = _vue == VueStats.parties;
    final joueursAffiches = vueParties
        ? const <CompteJoueur>[]
        : _joueursAffiches;
    final partiesAffichees = vueParties
        ? _partiesAffichees()
        : const <PartieEnregistree>[];

    return Scaffold(
      appBar: _BarreTitre(titre: langue.statistiques),
      body: SafeArea(
        top: false,
        child: _chargement
            ? const _Chargement()
            : Column(
                children: [
                  _SelecteurMode(mode: _modeActuel, onChange: _changerModeJeu),
                  _SelecteurVue(
                    vue: _vue,
                    onChange: (v) => setState(() => _vue = v),
                  ),
                  if (vueParties)
                    _VueParties(
                      parties: partiesAffichees,
                      nomJoueur: _nomJoueurPartie,
                      partieParId: (id) => id == null
                          ? null
                          : _parties.where((p) => p.id == id).firstOrNull,
                      onSupprimer: _supprimerPartie,
                      nomLieu: _nomLieu,
                      onEffacer: _tout ? null : _effacerPeriodeEtLieu,
                      outils: _buildOutils(
                        _MenuTri(
                          criteres: _criteresParties(
                            langue,
                            _modeActuel,
                            avecLieu: _lieux.isNotEmpty,
                          ),
                          actuel: _critereParties,
                          croissant: _ordreCroissant,
                          onCritere: _changerCritereParties,
                          onSens: (v) => setState(() => _ordreCroissant = v),
                        ),
                      ),
                      filtres: _FiltresParties(
                        nbFiltres:
                            _filtreJoueurs.length +
                            _filtreVariantes.length +
                            _selectionParties.length,
                        filtreJoueurs: _filtreJoueurs,
                        filtreVariantes: _filtreVariantes,
                        onSupprimerVariante: (v) =>
                            setState(() => _filtreVariantes.remove(v)),
                        selectionParties: _selectionParties,
                        modeSelection: _modeSelectionParties,
                        nomPourCle: _nomPourCle,
                        onOuvrir: _ouvrirFiltresParties,
                        onRecherche: (v) => setState(() => _recherche = v),
                        onSupprimerJoueur: (cle) =>
                            setState(() => _filtreJoueurs.remove(cle)),
                        onSupprimerSelection: () => setState(() {
                          _selectionParties.clear();
                          _modeSelectionParties = ModeSelectionJoueurs.voir;
                        }),
                      ),
                      statsGlobales: _StatsGlobalesParties(
                        parties: partiesAffichees,
                        mode: _modeActuel,
                      ),
                    )
                  else
                    _VueJoueurs(
                      courbeDe: _courbeDe,
                      joueurs: joueursAffiches,
                      mode: _modeActuel,
                      onEffacer: _tout ? null : _effacerPeriodeEtLieu,
                      outils: _buildOutils(
                        _MenuTri(
                          criteres: _criteresJoueurs(langue, _modeActuel),
                          actuel: _critereActuel,
                          croissant: _joueursCroissant,
                          onCritere: _changerCritereTri,
                          onSens: _changerSensJoueurs,
                        ),
                      ),
                      filtres: _FiltresJoueurs(
                        nbFiltres: _nbFiltresJoueurs,
                        filtreInvites: _filtreInvites,
                        modeSelection: _modeSelection,
                        selectionJoueurs: _selectionJoueurs,
                        nomPourCle: _nomJoueurPourCle,
                        onOuvrir: _ouvrirFiltresJoueurs,
                        onReinitialiser: _reinitialiserFiltresJoueurs,
                        onRecherche: (v) =>
                            setState(() => _rechercheJoueur = v),
                        onSupprimerInvites: () => setState(
                          () => _filtreInvites = _filtreInvitesParDefaut,
                        ),
                        onSupprimerJoueur: (cle) =>
                            setState(() => _selectionJoueurs.remove(cle)),
                      ),
                      // Les statistiques globales suivent les filtres de joueurs
                      statsGlobales: _StatsGlobalesJoueurs(
                        mode: _modeActuel,
                        parties: [
                          for (final j in joueursAffiches)
                            ..._getPartiesList(j, _modeActuel),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

// ============================================================================
//  WIDGETS : STRUCTURE DE LA PAGE
// ============================================================================

/// _BarreTitre
/// Rôle   : barre d'application compacte (40 px) avec le titre de la page.
/// Entrées: [titre] texte affiché dans la barre.
class _BarreTitre extends StatelessWidget implements PreferredSizeWidget {
  final String titre;

  const _BarreTitre({required this.titre});

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.appBar);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(titre, style: AppTypography.headline),
      toolbarHeight: AppSizes.appBar,
      actions: [
        IconButton(
          tooltip: context.l10n.partiesparjour,
          icon: Icon(Icons.calendar_month, size: AppIconSize.lg),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const Page_Calendrier())),
        ),
        IconButton(
          tooltip: context.l10n.cartedesparties,
          icon: Icon(Icons.map, size: AppIconSize.lg),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const Page_Carte())),
        ),
      ],
    );
  }
}

/// _Chargement
/// Rôle   : indicateur de chargement centré, affiché pendant la lecture
///          des données.
/// Entrées: aucune.
class _Chargement extends StatelessWidget {
  const _Chargement();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// _SelecteurMode
/// Rôle   : boutons de sélection du mode de jeu (Jass / Mise / Pomme / Ram's).
/// Entrées: [mode] mode sélectionné ; [onChange] appelé avec le nouveau mode.
class _SelecteurMode extends StatelessWidget {
  final ModeJeu mode;
  final ValueChanged<ModeJeu> onChange;

  const _SelecteurMode({required this.mode, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: SegmentedButton<ModeJeu>(
        segments: [
          for (final (valeur, nom) in [
            (ModeJeu.jass, langue.jass),
            (ModeJeu.mise, langue.mise),
            (ModeJeu.pomme, langue.pomme),
            (ModeJeu.rams, langue.rams),
          ])
            ButtonSegment<ModeJeu>(
              value: valeur,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(nom, maxLines: 1),
              ),
            ),
        ],
        expandedInsets: EdgeInsets.zero,
        showSelectedIcon: false, // quatre jeux : la place est comptée
        selected: {mode},
        onSelectionChanged: (Set<ModeJeu> selection) =>
            onChange(selection.first),
      ),
    );
  }
}

/// _SelecteurVue
/// Rôle   : boutons de choix de la vue affichée (Parties / Joueurs).
/// Entrées: [vue] vue sélectionnée ; [onChange] appelé avec la nouvelle vue.
class _SelecteurVue extends StatelessWidget {
  final VueStats vue;
  final ValueChanged<VueStats> onChange;

  const _SelecteurVue({required this.vue, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: SegmentedButton<VueStats>(
        expandedInsets: EdgeInsets.zero,
        showSelectedIcon: false,
        segments: [
          ButtonSegment<VueStats>(
            value: VueStats.parties,
            label: Text(context.l10n.parties),
            icon: Icon(Icons.history),
          ),
          ButtonSegment<VueStats>(
            value: VueStats.joueurs,
            label: Text(context.l10n.joueurs),
            icon: Icon(Icons.people),
          ),
        ],
        selected: {vue},
        onSelectionChanged: (s) => onChange(s.first),
      ),
    );
  }
}

/// _ListeDefilante
/// Rôle   : zone défilante commune aux deux vues : un en-tête (tri, filtres,
///          stats) qui défile avec la liste, puis la liste des éléments, ou
///          un message si elle est vide.
/// Entrées: [entete] widgets de l'en-tête ; [nbElements] taille de la liste ;
///          [constructeurElement] construit l'élément n ;
///          [messageVide] texte affiché si la liste est vide ;
///          [onEffacer] enlève la période et le lieu, null s'il n'y en a pas.
class _ListeDefilante extends StatelessWidget {
  final List<Widget> entete;
  final int nbElements;
  final IndexedWidgetBuilder constructeurElement;
  final String messageVide;
  final VoidCallback? onEffacer;

  const _ListeDefilante({
    required this.entete,
    required this.nbElements,
    required this.constructeurElement,
    required this.messageVide,
    this.onEffacer,
  });

  Widget _buildVide(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            onEffacer == null ? messageVide : context.l10n.aucuneaveccesfiltres,
            textAlign: TextAlign.center,
            style: AppTypography.body,
          ),
          if (onEffacer != null)
            TextButton(
              onPressed: onEffacer,
              child: Text(context.l10n.toutafficher),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: CustomScrollView(
        slivers: [
          // En-tête : il défile avec la liste pour ne pas écraser sa place
          SliverToBoxAdapter(child: Column(children: entete)),
          if (nbElements == 0)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildVide(context),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverList.builder(
                itemCount: nbElements,
                itemBuilder: constructeurElement,
              ),
            ),
        ],
      ),
    );
  }
}

/// _VueJoueurs
/// Rôle   : vue « Joueurs » : recherche, menus, statistiques globales,
///          puis la liste des joueurs classés.
/// Entrées: [joueurs] joueurs à afficher ; [mode] mode de jeu ;
///          [outils], [filtres], [statsGlobales] widgets de l'en-tête ;
///          [onEffacer] enlève la période et le lieu.
class _VueJoueurs extends StatelessWidget {
  final List<CompteJoueur> joueurs;
  final ModeJeu mode;
  final Widget outils;
  final VoidCallback? onEffacer;
  final Widget filtres;
  final Widget statsGlobales;
  final _CourbeDe courbeDe;

  const _VueJoueurs({
    required this.courbeDe,
    required this.joueurs,
    required this.mode,
    required this.outils,
    required this.onEffacer,
    required this.filtres,
    required this.statsGlobales,
  });

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;

    return _ListeDefilante(
      entete: [filtres, outils, statsGlobales],
      onEffacer: onEffacer,
      nbElements: joueurs.length,
      messageVide: langue.aucunjoueurenregistre,
      constructeurElement: (context, index) => _CarteJoueur(
        joueur: joueurs[index],
        rang: index,
        mode: mode,
        courbeDe: courbeDe,
      ),
    );
  }
}

/// _VueParties
/// Rôle   : vue « Parties » : recherche, menus, statistiques globales,
///          puis la liste des parties enregistrées.
/// Entrées: [parties] parties à afficher ; [nomJoueur] nom d'un joueur ;
///          [partieParId] retrouve la partie d'avant une revanche ;
///          [onSupprimer] appelé pour supprimer une partie ;
///          [outils], [filtres], [statsGlobales] widgets de l'en-tête ;
///          [onEffacer] enlève la période et le lieu.
class _VueParties extends StatelessWidget {
  final List<PartieEnregistree> parties;
  final _NomJoueurPartie nomJoueur;
  final PartieEnregistree? Function(String? id) partieParId;
  final String? Function(PartieEnregistree partie) nomLieu;
  final ValueChanged<PartieEnregistree> onSupprimer;
  final Widget outils;
  final VoidCallback? onEffacer;
  final Widget filtres;
  final Widget statsGlobales;

  const _VueParties({
    required this.parties,
    required this.nomJoueur,
    required this.partieParId,
    required this.nomLieu,
    required this.onSupprimer,
    required this.outils,
    required this.onEffacer,
    required this.filtres,
    required this.statsGlobales,
  });

  @override
  Widget build(BuildContext context) {
    return _ListeDefilante(
      entete: [filtres, outils, statsGlobales],
      onEffacer: onEffacer,
      nbElements: parties.length,
      messageVide: context.l10n.aucunepartie,
      constructeurElement: (context, index) => _CartePartieEnregistree(
        partie: parties[index],
        precedente: partieParId(parties[index].revancheDe),
        lieu: nomLieu(parties[index]),
        nomJoueur: nomJoueur,
        onSupprimer: () => onSupprimer(parties[index]),
      ),
    );
  }
}

// ============================================================================
//  WIDGETS : BARRES DE TRI
// ============================================================================

/// Un critère de tri proposé dans un menu : texte et icône.
typedef _Critere<T> = ({T valeur, String texte, IconData icone});

/// _MenuTri
/// Rôle   : menu déroulant « Trier par » : les critères, puis le sens.
/// Entrées: [criteres] choix proposés ; [actuel] critère choisi ;
///          [croissant] sens du tri ; [onCritere] et [onSens] appelés avec le
///          nouveau choix.
class _MenuTri<T> extends StatelessWidget {
  final List<_Critere<T>> criteres;
  final T actuel;
  final bool croissant;
  final ValueChanged<T> onCritere;
  final ValueChanged<bool> onSens;

  const _MenuTri({
    required this.criteres,
    required this.actuel,
    required this.croissant,
    required this.onCritere,
    required this.onSens,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return MenuStats<({T? critere, bool? sens})>(
      nom: l.trierpar,
      choix: criteres.firstWhere((c) => c.valeur == actuel).texte,
      icone: croissant ? Icons.arrow_upward : Icons.arrow_downward,
      lignes: [
        for (final c in criteres)
          (
            valeur: (critere: c.valeur, sens: null),
            texte: c.texte,
            icone: c.icone,
            separe: false,
          ),
        for (final sens in [false, true])
          (
            valeur: (critere: null, sens: sens),
            texte: sens ? l.croissant : l.decroissant,
            icone: sens ? Icons.arrow_upward : Icons.arrow_downward,
            separe: !sens,
          ),
      ],
      coche: (v) => v.sens == null ? v.critere == actuel : v.sens == croissant,
      onChoix: (v) {
        if (v.sens case final sens?) return onSens(sens);
        if (v.critere case final critere?) onCritere(critere);
      },
    );
  }
}

/// Critères de la vue « Joueurs », selon le mode.
List<_Critere<CritereTri>> _criteresJoueurs(
  AppLocalizations l,
  ModeJeu mode,
) => [
  (valeur: CritereTri.victoires, texte: l.victoires, icone: Icons.emoji_events),
  (valeur: CritereTri.defaites, texte: l.defaites, icone: Icons.close),
  if (mode != ModeJeu.pomme)
    (valeur: CritereTri.nuls, texte: l.nuls, icone: Icons.remove),
  (valeur: CritereTri.parties, texte: l.parties, icone: Icons.sports_esports),
  (
    valeur: CritereTri.ratioVictoires,
    texte: l.ratiodevictoire,
    icone: Icons.percent,
  ),
  ...switch (mode) {
    ModeJeu.rams => [
      (
        valeur: CritereTri.totalPointsRams,
        texte: l.pointstotal,
        icone: Icons.stars,
      ),
      (
        valeur: CritereTri.totalPommesRams,
        texte: nomPommes(l),
        icone: Icons.tag,
      ),
    ],
    ModeJeu.pomme => [
      (
        valeur: CritereTri.totalPointsPomme,
        texte: l.pointstotal,
        icone: Icons.stars,
      ),
      (valeur: CritereTri.totalPommes, texte: nomPommes(l), icone: Icons.tag),
      (valeur: CritereTri.totalNet, texte: l.pointsnet, icone: Icons.calculate),
      (
        valeur: CritereTri.ratioPommes,
        texte: l.ratiode(nomPommes(l)),
        icone: Icons.percent,
      ),
    ],
    _ => [
      (valeur: CritereTri.points, texte: l.pointstotal, icone: Icons.stars),
      (
        valeur: CritereTri.plies,
        texte: '${l.pts} ${l.plies}',
        icone: Icons.style,
      ),
      (
        valeur: CritereTri.annonces,
        texte: '${l.pts} ${l.annonces}',
        icone: Icons.campaign,
      ),
      (valeur: CritereTri.ratioplie, texte: l.ratioplie, icone: Icons.percent),
      (
        valeur: CritereTri.ratioannonce,
        texte: l.ratioannonce,
        icone: Icons.percent,
      ),
    ],
  },
];

/// Critères de la vue « Parties » ; [avecLieu] : des lieux sont enregistrés.
List<_Critere<CritereTriPartie>> _criteresParties(
  AppLocalizations l,
  ModeJeu mode, {
  required bool avecLieu,
}) => [
  (valeur: CritereTriPartie.date, texte: l.date, icone: Icons.event),
  if (avecLieu)
    (valeur: CritereTriPartie.lieu, texte: l.lieu, icone: Icons.location_on),
  (valeur: CritereTriPartie.points, texte: l.pointstotal, icone: Icons.stars),
  (valeur: CritereTriPartie.objectif, texte: l.objectif, icone: Icons.flag),
  if (mode == ModeJeu.pomme)
    (
      valeur: CritereTriPartie.ratioPommes,
      texte: l.ratiode(nomPommes(l)),
      icone: Icons.percent,
    )
  else if (mode != ModeJeu.rams) ...[
    (
      valeur: CritereTriPartie.ratioPlis,
      texte: l.ratioplie,
      icone: Icons.percent,
    ),
    (
      valeur: CritereTriPartie.ratioAnnonces,
      texte: l.ratioannonce,
      icone: Icons.percent,
    ),
  ],
];

/// _OutilsStats
/// Rôle   : menus (tri, période, lieu) et, si une période est choisie, sa
///          barre de navigation.
/// Entrées: [tri] menu de tri ; [periode] période affichée ; [lieux] noms des
///          lieux et nombre de parties, vide sans lieu enregistré ;
///          [lieuChoisi] position dans [lieux], null pour tous ; callbacks.
class _OutilsStats extends StatelessWidget {
  final Widget tri;
  final Periode periode;
  final ValueChanged<TypePeriode> onTypePeriode;
  final VoidCallback? onPrecedente;
  final VoidCallback? onSuivante;
  final VoidCallback onChoisirDate;
  final List<({String nom, int parties})> lieux;
  final int? lieuChoisi;
  final ValueChanged<int?> onLieu;

  const _OutilsStats({
    required this.tri,
    required this.periode,
    required this.onTypePeriode,
    required this.onPrecedente,
    required this.onSuivante,
    required this.onChoisirDate,
    required this.lieux,
    required this.lieuChoisi,
    required this.onLieu,
  });

  static String _nomPeriode(AppLocalizations l, TypePeriode type) =>
      switch (type) {
        TypePeriode.tout => l.toutesdates,
        TypePeriode.jour => l.jour,
        TypePeriode.semaine => l.semaine,
        TypePeriode.mois => l.mois,
        TypePeriode.annee => l.annee,
      };

  Widget _buildMenuPeriode(AppLocalizations l) => MenuStats<TypePeriode>(
    nom: l.periode,
    choix: _nomPeriode(l, periode.type),
    icone: Icons.calendar_today,
    actif: !periode.estTout,
    lignes: [
      for (final t in TypePeriode.values)
        (
          valeur: t,
          texte: _nomPeriode(l, t),
          icone: null,
          separe: t == TypePeriode.jour,
        ),
    ],
    coche: (t) => t == periode.type,
    onChoix: onTypePeriode,
  );

  /// -1 : tous les lieux (un menu n'accepte pas null comme choix).
  Widget _buildMenuLieu(AppLocalizations l) => MenuStats<int>(
    nom: l.lieu,
    choix: lieuChoisi == null ? l.touslieux : lieux[lieuChoisi!].nom,
    icone: Icons.location_on,
    actif: lieuChoisi != null,
    lignes: [
      (valeur: -1, texte: l.touslieux, icone: null, separe: false),
      for (final (i, lieu) in lieux.indexed)
        (
          valeur: i,
          texte: '${lieu.nom} (${lieu.parties})',
          icone: null,
          separe: i == 0,
        ),
    ],
    coche: (i) => i == (lieuChoisi ?? -1),
    onChoix: (i) => onLieu(i < 0 ? null : i),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final duree = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: tri),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _buildMenuPeriode(l)),
              if (lieux.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: _buildMenuLieu(l)),
              ],
            ],
          ),
          AnimatedSize(
            duration: duree,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: periode.estTout
                ? const SizedBox(width: double.infinity)
                : BarrePeriode(
                    periode: periode,
                    onPrecedente: onPrecedente,
                    onSuivante: onSuivante,
                    onChoisir: onChoisirDate,
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  WIDGETS : FILTRES
// ============================================================================

/// _PuceFiltre
/// Rôle   : puce d'un filtre actif, avec une croix pour le retirer.
/// Entrées: [label] texte du filtre ; [onSupprimer] appelé sur la croix.
class _PuceFiltre extends StatelessWidget {
  final String label;
  final VoidCallback onSupprimer;

  const _PuceFiltre({required this.label, required this.onSupprimer});

  @override
  Widget build(BuildContext context) {
    return InputChip(label: Text(label), onDeleted: onSupprimer);
  }
}

/// _BarreRechercheFiltre
/// Rôle   : champ de recherche et bouton des filtres, suivis des puces des
///          filtres actifs (s'il y en a).
/// Entrées: [aideFiltres] nom du bouton ; [nbFiltres] nombre affiché dessus ;
///          [onFiltrer] clic sur le bouton ; [indiceRecherche] texte d'aide du
///          champ ; [onRecherche] appelé à chaque saisie ; [puces].
class _BarreRechercheFiltre extends StatelessWidget {
  final String aideFiltres;
  final int nbFiltres;
  final VoidCallback onFiltrer;
  final String indiceRecherche;
  final ValueChanged<String> onRecherche;
  final List<Widget> puces;

  const _BarreRechercheFiltre({
    required this.aideFiltres,
    required this.nbFiltres,
    required this.onFiltrer,
    required this.indiceRecherche,
    required this.onRecherche,
    required this.puces,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.xs,
      AppSpacing.md,
      0,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RechercheStats(
          indice: indiceRecherche,
          onRecherche: onRecherche,
          aideFiltres: aideFiltres,
          nbFiltres: nbFiltres,
          onFiltrer: onFiltrer,
        ),
        if (puces.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Wrap(spacing: AppSpacing.sm, children: puces),
          ),
      ],
    ),
  );
}

/// _FiltresJoueurs
/// Rôle   : ligne de filtres affichée au-dessus de la liste des joueurs
///          (bouton, recherche par nom, puces « Réinitialiser », invités,
///          joueurs choisis).
/// Entrées: [nbFiltres] nombre de filtres actifs ; [filtreInvites],
///          [modeSelection], [selectionJoueurs] état des filtres ;
///          [nomPourCle] nom d'un joueur d'après son id ; callbacks
///          [onOuvrir], [onReinitialiser], [onRecherche],
///          [onSupprimerInvites], [onSupprimerJoueur].
class _FiltresJoueurs extends StatelessWidget {
  final int nbFiltres;
  final FiltreInvites filtreInvites;
  final ModeSelectionJoueurs modeSelection;
  final Set<String> selectionJoueurs;
  final String Function(String cle) nomPourCle;
  final VoidCallback onOuvrir;
  final VoidCallback onReinitialiser;
  final ValueChanged<String> onRecherche;
  final VoidCallback onSupprimerInvites;
  final ValueChanged<String> onSupprimerJoueur;

  const _FiltresJoueurs({
    required this.nbFiltres,
    required this.filtreInvites,
    required this.modeSelection,
    required this.selectionJoueurs,
    required this.nomPourCle,
    required this.onOuvrir,
    required this.onReinitialiser,
    required this.onRecherche,
    required this.onSupprimerInvites,
    required this.onSupprimerJoueur,
  });

  @override
  Widget build(BuildContext context) {
    final bool actif = nbFiltres > 0;

    return _BarreRechercheFiltre(
      aideFiltres: context.l10n.filtrerjoueurs,
      nbFiltres: nbFiltres,
      indiceRecherche: context.l10n.rechercherjoueur,
      onFiltrer: onOuvrir,
      onRecherche: onRecherche,
      puces: actif
          ? [
              ActionChip(
                avatar: const Icon(Icons.clear, size: 14),
                label: Text(context.l10n.reinitialiser),
                onPressed: onReinitialiser,
              ),
              if (filtreInvites != _filtreInvitesParDefaut)
                _PuceFiltre(
                  label: filtreInvites == FiltreInvites.masquer
                      ? context.l10n.invitescaches
                      : (filtreInvites == FiltreInvites.seulement
                            ? context.l10n.invitesseulement
                            : context.l10n.invitesaffiches),
                  onSupprimer: onSupprimerInvites,
                ),
              for (final cle in selectionJoueurs)
                _PuceFiltre(
                  label:
                      '${modeSelection == ModeSelectionJoueurs.voir ? 'Voir' : 'Cacher'} : '
                      '${nomPourCle(cle)}',
                  onSupprimer: () => onSupprimerJoueur(cle),
                ),
            ]
          : const [],
    );
  }
}

/// _FiltresParties
/// Rôle   : ligne de filtres affichée au-dessus de la liste des parties
///          (bouton, recherche par nom, puces des joueurs présents et des
///          parties choisies).
/// Entrées: [nbFiltres] nombre de filtres actifs ; [filtreJoueurs],
///          [selectionParties], [modeSelection] état des filtres ;
///          [nomPourCle] nom d'un joueur d'après sa clé ; callbacks
///          [onOuvrir], [onRecherche], [onSupprimerJoueur],
///          [onSupprimerSelection].
class _FiltresParties extends StatelessWidget {
  final int nbFiltres;
  final Set<String> filtreJoueurs;
  final Set<Variante> filtreVariantes;
  final ValueChanged<Variante> onSupprimerVariante;
  final Set<String> selectionParties;
  final ModeSelectionJoueurs modeSelection;
  final String Function(String cle) nomPourCle;
  final VoidCallback onOuvrir;
  final ValueChanged<String> onRecherche;
  final ValueChanged<String> onSupprimerJoueur;
  final VoidCallback onSupprimerSelection;

  const _FiltresParties({
    required this.nbFiltres,
    required this.filtreJoueurs,
    required this.filtreVariantes,
    required this.onSupprimerVariante,
    required this.selectionParties,
    required this.modeSelection,
    required this.nomPourCle,
    required this.onOuvrir,
    required this.onRecherche,
    required this.onSupprimerJoueur,
    required this.onSupprimerSelection,
  });

  @override
  Widget build(BuildContext context) {
    return _BarreRechercheFiltre(
      aideFiltres: context.l10n.filtrerparties,
      nbFiltres: nbFiltres,
      indiceRecherche: context.l10n.rechercherpartie,
      onFiltrer: onOuvrir,
      onRecherche: onRecherche,
      puces: [
        for (final cle in filtreJoueurs)
          _PuceFiltre(
            label: nomPourCle(cle),
            onSupprimer: () => onSupprimerJoueur(cle),
          ),
        for (final v in filtreVariantes)
          _PuceFiltre(
            label: v.titre(context.l10n),
            onSupprimer: () => onSupprimerVariante(v),
          ),
        if (selectionParties.isNotEmpty)
          _PuceFiltre(
            label:
                '${modeSelection == ModeSelectionJoueurs.voir ? context.l10n.voirseulement : context.l10n.cacher} : '
                '${context.l10n.nombreparties(selectionParties.length)}',
            onSupprimer: onSupprimerSelection,
          ),
      ],
    );
  }
}

// ============================================================================
//  WIDGETS : STATISTIQUES GLOBALES
// ============================================================================

/// _ElementStat
/// Rôle   : petite case de statistique : la valeur, son titre, puis sa part.
///          À mettre dans une rangée : toutes ont la même largeur.
/// Entrées: [titre] libellé ; [valeur] texte de la valeur ; [couleur] de la
///          valeur ; [detail] pourcentage, optionnel.
class _ElementStat extends StatelessWidget {
  final String titre;
  final String valeur;
  final String? detail;
  final Color couleur;

  const _ElementStat({
    required this.titre,
    required this.valeur,
    this.detail,
    required this.couleur,
  });

  Widget _ligne(String texte, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(texte, maxLines: 1, style: style),
  );

  @override
  Widget build(BuildContext context) {
    final discret = AppTypography.caption.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        child: Column(
          children: [
            _ligne(valeur, AppTypography.score.copyWith(color: couleur)),
            _ligne(titre, discret),
            if (detail != null) _ligne(detail!, discret),
          ],
        ),
      ),
    );
  }
}

/// _PanneauStats
/// Rôle   : cadre des totaux : son titre, puis une rangée de cases.
/// Entrées: [elements] les cases à afficher.
class _PanneauStats extends StatelessWidget {
  final List<Widget> elements;

  const _PanneauStats({required this.elements});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: couleurs.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.l10n.statistiquesglobales,
              style: AppTypography.bodyStrong,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: elements),
        ],
      ),
    );
  }
}

/// Ram's : points et nombre de pommes.
List<Widget> _elementsRams(BuildContext context, int points, int pommes) => [
  _ElementStat(
    titre: context.l10n.points,
    valeur: '$points',
    couleur: AppColors.statPoints,
  ),
  _ElementStat(
    titre: nomPommes(context.l10n),
    valeur: '$pommes',
    couleur: couleurPommes(context),
  ),
];

/// _StatsGlobalesJoueurs
/// Rôle   : statistiques globales des joueurs affichés (vue « Joueurs »).
///          Une partie n'est comptée qu'une fois : en Pomme une fois quel
///          que soit le nombre de joueurs, en Jass / Mise une fois par équipe.
/// Entrées: [mode] mode de jeu ; [parties] toutes les parties des joueurs
///          affichés.
class _StatsGlobalesJoueurs extends StatelessWidget {
  final ModeJeu mode;
  final List<PartieStat> parties;

  const _StatsGlobalesJoueurs({required this.mode, required this.parties});

  @override
  Widget build(BuildContext context) {
    final bool pomme = mode == ModeJeu.pomme;
    final bool rams = mode == ModeJeu.rams;

    final Set<String> partiesComptees = {};
    int totalParties = 0;
    int totalPlies = 0;
    int totalAnnonces = 0;
    int totalSpeciaux = 0;
    int totalPointsPomme = 0;
    int totalPommes = 0;

    for (final p in parties) {
      if (rams) {
        if (partiesComptees.add('${p.dateInt}')) totalParties++;
        totalPlies += p.pointsPlies;
        totalPommes += p.pommes;
      } else if (pomme) {
        if (partiesComptees.add('${p.dateInt}')) totalParties++;
        // Points et pommes de tous les joueurs affichés
        totalPointsPomme += p.pointsPlies;
        totalPommes += p.pommes;
      } else {
        if (!partiesComptees.add('${p.dateInt}_${p.equipe}')) continue;
        totalParties++;
        totalPlies += p.pointsPlies;
        totalAnnonces += p.pointsAnnonces;
        totalSpeciaux += p.pointsSpeciaux;
      }
    }

    final int totalJass = totalPlies + totalAnnonces + totalSpeciaux;
    final int totalPomme = totalPointsPomme + totalPommes;

    return _PanneauStats(
      elements: [
        _ElementStat(
          titre: context.l10n.parties,
          valeur: "$totalParties",
          couleur: Theme.of(context).colorScheme.onSurface,
        ),
        if (rams)
          ..._elementsRams(context, totalPlies, totalPommes)
        else if (pomme) ...[
          _ElementStat(
            titre: context.l10n.points,
            valeur: '$totalPointsPomme',
            detail: '${_pourcentage(totalPointsPomme, totalPomme)}%',
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: nomPommes(context.l10n),
            valeur: '$totalPommes',
            detail: '${_pourcentage(totalPommes, totalPomme)}%',
            couleur: couleurPommes(context),
          ),
        ] else ...[
          _ElementStat(
            titre: context.l10n.totalpts,
            valeur: "$totalJass",
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: context.l10n.plis,
            valeur: '$totalPlies',
            detail: '${_pourcentage(totalPlies, totalJass)}%',
            couleur: AppColors.statPlis,
          ),
          _ElementStat(
            titre: context.l10n.annonces,
            valeur: '$totalAnnonces',
            detail: '${_pourcentage(totalAnnonces, totalJass)}%',
            couleur: AppColors.statAnnonces,
          ),
          if (totalSpeciaux > 0)
            _ElementStat(
              titre: context.l10n.speciaux,
              valeur: '$totalSpeciaux',
              detail: '${_pourcentage(totalSpeciaux, totalJass)}%',
              couleur: AppColors.statSpeciaux,
            ),
        ],
      ],
    );
  }
}

/// _StatsGlobalesParties
/// Rôle   : résumé des parties affichées après filtres (vue « Parties »).
/// Entrées: [parties] parties affichées ; [mode] mode de jeu.
class _StatsGlobalesParties extends StatelessWidget {
  final List<PartieEnregistree> parties;
  final ModeJeu mode;

  const _StatsGlobalesParties({required this.parties, required this.mode});

  @override
  Widget build(BuildContext context) {
    int points = 0; // Pomme : points ; Jass / Mise : score total
    double plis = 0;
    double annonces = 0;
    double speciaux = 0;
    int pommes = 0;
    for (final p in parties) {
      points += p.pointsTotaux;
      if (p.mode == 'rams') {
        for (final (i, _) in p.joueursRams.indexed) {
          pommes += p.scoresRams.pommes(i);
        }
      } else if (p.mode == 'pomme') {
        pommes += p.joueursPomme.fold(0, (s, j) => s + j.pommes);
      } else {
        plis += p.pointsPliesEquipe(1) + p.pointsPliesEquipe(2);
        annonces += p.pointsAnnoncesEquipe(1) + p.pointsAnnoncesEquipe(2);
        speciaux += p.pointsSpeciauxEquipe(1) + p.pointsSpeciauxEquipe(2);
      }
    }

    final bool pomme = mode == ModeJeu.pomme;
    final double totalJass = plis + annonces + speciaux;
    final int totalPomme = points + pommes;

    return _PanneauStats(
      elements: [
        _ElementStat(
          titre: context.l10n.parties,
          valeur: '${parties.length}',
          couleur: Theme.of(context).colorScheme.onSurface,
        ),
        if (mode == ModeJeu.rams)
          ..._elementsRams(context, points, pommes)
        else if (pomme) ...[
          _ElementStat(
            titre: context.l10n.points,
            valeur: '$points',
            detail: '${_pourcentage(points, totalPomme)}%',
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: nomPommes(context.l10n),
            valeur: '$pommes',
            detail: '${_pourcentage(pommes, totalPomme)}%',
            couleur: couleurPommes(context),
          ),
        ] else ...[
          _ElementStat(
            titre: context.l10n.totalpts,
            valeur: '$points',
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: context.l10n.plis,
            valeur: '${plis.toInt()}',
            detail: '${_pourcentage(plis, totalJass)}%',
            couleur: AppColors.statPlis,
          ),
          _ElementStat(
            titre: context.l10n.annonces,
            valeur: '${annonces.toInt()}',
            detail: '${_pourcentage(annonces, totalJass)}%',
            couleur: AppColors.statAnnonces,
          ),
          if (speciaux > 0)
            _ElementStat(
              titre: context.l10n.speciaux,
              valeur: '${speciaux.toInt()}',
              detail: '${_pourcentage(speciaux, totalJass)}%',
              couleur: AppColors.statSpeciaux,
            ),
        ],
      ],
    );
  }
}

// ============================================================================
//  WIDGETS : CARTES DE LA VUE « JOUEURS »
// ============================================================================

/// _BadgeRang
/// Rôle   : pastille ronde qui affiche un rang (1, 2, 3…).
/// Entrées: [place] numéro affiché ; [rayon] taille de la pastille ;
///          numéro en style commun ; [couleurFond] et
///          [couleurTexte] couleurs de la pastille et du numéro.
class _BadgeRang extends StatelessWidget {
  final int place;
  final double rayon;
  final Color couleurFond;
  final Color couleurTexte;

  const _BadgeRang({
    required this.place,
    required this.rayon,
    required this.couleurFond,
    required this.couleurTexte,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: rayon,
      backgroundColor: couleurFond,
      child: Text(
        "$place",
        style: AppTypography.subtitle.copyWith(color: couleurTexte),
      ),
    );
  }
}

/// Courbe d'un joueur pour une de ses parties ; null si elle est inconnue.
typedef _CourbeDe =
    _CourbeJoueur? Function(CompteJoueur joueur, PartieStat stat);

/// _CarteJoueur
/// Rôle   : carte d'un joueur classé : nom, rang, résumé (parties, victoires,
///          nuls, défaites, ratio). Dépliée, elle montre les statistiques
///          cumulées du joueur puis chacune de ses parties.
/// Entrées: [joueur] joueur affiché ; [rang] position dans le classement
///          (0 = premier) ; [mode] mode de jeu.
class _CarteJoueur extends StatelessWidget {
  final CompteJoueur joueur;
  final int rang;
  final ModeJeu mode;
  final _CourbeDe courbeDe;

  const _CarteJoueur({
    required this.joueur,
    required this.rang,
    required this.mode,
    required this.courbeDe,
  });

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;

    // Extraction des données selon le mode actuel
    final int parties = _getParties(joueur, mode);
    final int victoires = _getVictoires(joueur, mode);
    final int defaites = _getDefaites(joueur, mode);
    final int nuls = _getNuls(joueur, mode);
    final double ratioVictoires = _getRatioVictoires(joueur, mode);
    final List<PartieStat> listeParties = _getPartiesList(joueur, mode);

    final Color couleurFondRang = rang == 0
        ? AppColors.rangOr
        : (rang == 1
              ? AppColors.rangArgent
              : (rang == 2 ? AppColors.rangBronze : AppColors.rangAutre));

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        // Annule le padding interne de surbrillance de ListTile
        data: Theme.of(context).copyWith(dividerColor: AppColors.transparent),
        child: ExpansionTile(
          onExpansionChanged: Sons.deplier,
          childrenPadding: EdgeInsets.zero,
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          shape: const Border(),
          title: Row(
            children: [
              _BadgeRang(
                place: rang + 1,
                rayon: AppIconSize.sm,
                couleurFond: couleurFondRang,
                couleurTexte: rang < 3
                    ? AppColors.surAccent
                    : AppColors.rangAutreTexte,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  _nomAffiche(joueur),
                  style: AppTypography.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ElementStat(
                  titre: langue.parties,
                  valeur: '$parties',
                  couleur: Theme.of(context).colorScheme.onSurface,
                ),
                _ElementStat(
                  titre: langue.victoires,
                  valeur: '$victoires',
                  detail: '${ratioVictoires.toStringAsFixed(1)}%',
                  couleur: AppColors.victoire,
                ),
                _ElementStat(
                  titre: langue.nuls,
                  valeur: '$nuls',
                  couleur: AppColors.nul,
                ),
                _ElementStat(
                  titre: langue.defaites,
                  valeur: '$defaites',
                  couleur: AppColors.defaite,
                ),
              ],
            ),
          ),
          children: [
            if (listeParties.isEmpty)
              Padding(
                padding: EdgeInsets.all(12.0),
                child: Text(context.l10n.aucunepartieenregistree),
              )
            else ...[
              // Statistiques cumulées de toutes les parties du joueur
              _StatsGlobalesDuJoueur(parties: listeParties, mode: mode),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: listeParties.length,
                itemBuilder: (context, pIndex) => _CartePartieStat(
                  partie: listeParties[pIndex],
                  index: pIndex,
                  modePomme: mode == ModeJeu.pomme,
                  modeRams: mode == ModeJeu.rams,
                  courbe: () => courbeDe(joueur, listeParties[pIndex]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// _StatsGlobalesDuJoueur
/// Rôle   : statistiques cumulées de toutes les parties d'un joueur (points
///          des plis, annonces, et en Jass / Mise plis avec et sans match).
/// Entrées: [parties] parties du joueur ; [mode] mode de jeu.
class _StatsGlobalesDuJoueur extends StatelessWidget {
  final List<PartieStat> parties;
  final ModeJeu mode;

  const _StatsGlobalesDuJoueur({required this.parties, required this.mode});

  @override
  Widget build(BuildContext context) {
    int totalPlies = 0;
    int totalAnnonces = 0;
    int pliesAvecMatch = 0;
    int pliesSansMatch = 0;

    for (final p in parties) {
      totalPlies += p.pointsPlies;
      totalAnnonces += p.pointsAnnonces;
      final ptsMatch = p.pointsDe(Annonces.match, p.match, 257);
      pliesAvecMatch += ptsMatch;
      pliesSansMatch += p.pointsPlies - ptsMatch;
    }

    final int totalPoints = totalPlies + totalAnnonces;
    final double propPlis = totalPoints > 0
        ? (totalPlies / totalPoints) * 100
        : 0.0;
    final double propAnnonces = totalPoints > 0
        ? (totalAnnonces / totalPoints) * 100
        : 0.0;
    final double propMatch = totalPlies > 0
        ? (pliesAvecMatch / totalPlies) * 100
        : 0.0;
    final double propSansMatch = totalPlies > 0
        ? (pliesSansMatch / totalPlies) * 100
        : 0.0;

    return Container(
      margin: const EdgeInsets.all(8.0),
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(
            context.l10n.statistiqueglobalejoueur,
            style: AppTypography.bodyStrong,
          ),
          const SizedBox(height: 6),
          if (mode == ModeJeu.rams)
            for (final (nom, valeur) in [
              (context.l10n.points, totalPlies),
              (context.l10n.plis, parties.fold(0, (s, p) => s + p.nbPlis)),
              (symboleOiseau, parties.fold(0, (s, p) => s + p.oiseaux)),
              (
                nomPommes(context.l10n),
                parties.fold(0, (s, p) => s + p.pommes),
              ),
              (context.l10n.passes, parties.fold(0, (s, p) => s + p.passes)),
              (
                context.l10n.blindsprises,
                parties.fold(0, (s, p) => s + p.blinds),
              ),
            ])
              TextePomme('• $nom : $valeur')
          else ...[
            Text(
              "• ${context.l10n.pointsdesplis} : $totalPlies (${propPlis.toStringAsFixed(1)}%)",
            ),
            Text(
              "• ${context.l10n.annonces} : $totalAnnonces (${propAnnonces.toStringAsFixed(1)}%)",
            ),
          ],
          if (mode != ModeJeu.pomme && mode != ModeJeu.rams) ...[
            Text(
              "• ${context.l10n.plisavecmatchs} : $pliesAvecMatch (${propMatch.toStringAsFixed(1)}%)",
            ),
            Text(
              "• ${context.l10n.plissansmatchs} : $pliesSansMatch (${propSansMatch.toStringAsFixed(1)}%)",
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
//  WIDGETS : CARTE DÉTAILLÉE D'UNE PARTIE (STATISTIQUES)
// ============================================================================

/// _CelluleTableau
/// Rôle   : une cellule de texte (une ligne, petite police) d'un tableau de
///          détails ; en gras et plus serrée pour l'en-tête.
/// Entrées: [texte] contenu ; [entete] true pour une cellule d'en-tête.
class _CelluleTableau extends StatelessWidget {
  final String texte;
  final bool entete;

  const _CelluleTableau(this.texte, {this.entete = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(entete ? 2 : 3),
      child: Text(
        texte,
        style: AppTypography.captionStrong.copyWith(
          fontWeight: entete ? FontWeight.bold : null,
        ),
        maxLines: 1,
      ),
    );
  }
}

/// _TableauDetails
/// Rôle   : titre + tableau de détails (plis ou annonces) avec, pour chaque
///          ligne : quantité, % de fréquence, % des points et total des points.
/// Entrées: [titre] titre au-dessus du tableau ; [titreColonne] en-tête de la
///          première colonne ; [lignes] lignes du tableau ; [totalQte] total
///          des quantités ; [totalPts] total des points (bases des %).
class _TableauDetails extends StatelessWidget {
  final String titre;
  final String titreColonne;
  final List<_LigneDetail> lignes;
  final int totalQte;
  final int totalPts;

  const _TableauDetails({
    required this.titre,
    required this.titreColonne,
    required this.lignes,
    required this.totalQte,
    required this.totalPts,
  });

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titre, style: AppTypography.bodyStrong),
        const SizedBox(height: 6),
        Table(
          border: TableBorder.all(color: AppColors.ombreLegere, width: 2),
          columnWidths: const {
            0: FlexColumnWidth(2.0),
            1: FlexColumnWidth(1.0),
            2: FlexColumnWidth(1.0),
            3: FlexColumnWidth(1.0),
            4: FlexColumnWidth(1.3),
          },
          children: [
            TableRow(
              decoration: const BoxDecoration(color: AppColors.fondEntete),
              children: [
                _CelluleTableau(" $titreColonne", entete: true),
                _CelluleTableau(" ${context.l10n.quantite}", entete: true),
                _CelluleTableau(
                  " ${context.l10n.pourcentfrequence}",
                  entete: true,
                ),
                _CelluleTableau(" % ${context.l10n.pts}", entete: true),
                _CelluleTableau(
                  " ${context.l10n.total} ${langue.pts}",
                  entete: true,
                ),
              ],
            ),
            for (final ligne in lignes)
              TableRow(
                children: [
                  _CelluleTableau(" ${ligne.nom}"),
                  _CelluleTableau(" ${ligne.quantite}"),
                  _CelluleTableau(
                    " ${(totalQte > 0 ? (ligne.quantite / totalQte) * 100 : 0.0).toStringAsFixed(1)}%",
                  ),
                  _CelluleTableau(
                    " ${(totalPts > 0 ? (ligne.points / totalPts) * 100 : 0.0).toStringAsFixed(1)}%",
                  ),
                  _CelluleTableau(" ${ligne.points} ${langue.pts}"),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// _CartePartieStat
/// Rôle   : carte d'une partie (statistiques d'un joueur ou d'une équipe) :
///          titre + résultat coloré ; dépliée, elle montre points, objectif
///          et, en Jass / Mise, les tableaux de détails des plis et annonces.
/// Entrées: [partie] statistiques de la partie ; [index] numéro de la partie
///          (pour le titre par défaut) ; [modePomme] true en mode Pomme ;
///          [titre] titre à la place de « Partie n » (optionnel).
class _CartePartieStat extends StatelessWidget {
  final PartieStat partie;
  final int index;
  final bool modePomme;
  final bool modeRams;
  final String? titre;
  final _CourbeJoueur? Function()? courbe; // calculée une fois dépliée

  const _CartePartieStat({
    required this.partie,
    required this.index,
    required this.modePomme,
    this.modeRams = false,
    this.titre,
    this.courbe,
  });

  Widget _buildGraphique() => Builder(
    builder: (context) {
      final donnees = courbe?.call();
      if (donnees == null || donnees.courbe.vide) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: GraphiquePoints.compact(
          courbe: donnees.courbe,
          premiereCouleur: donnees.position,
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final int totalPts = partie.pointsPlies + partie.pointsAnnonces;
    final double propPlis = totalPts > 0
        ? (partie.pointsPlies / totalPts) * 100
        : 0.0;
    final double propAnnonces = totalPts > 0
        ? (partie.pointsAnnonces / totalPts) * 100
        : 0.0;

    final resultat = switch (partie.resultat) {
      'victoire' => context.l10n.resultatvictoire,
      'defaite' => context.l10n.resultatdefaite,
      _ => context.l10n.resultatnul,
    };
    // Points des plis : total partie, dont les matchs (257 pts, ou le double)
    final int ptsMatch = partie.pointsDe(Annonces.match, partie.match, 257);
    final List<_LigneDetail> lignesPlies = [
      _LigneDetail(
        nom: context.l10n.plissansmatchs,
        quantite: partie.nbTours - partie.match,
        points: partie.pointsPlies - ptsMatch,
      ),
      _LigneDetail(
        nom: context.l10n.plisavecmatchs,
        quantite: partie.match,
        points: ptsMatch,
      ),
    ];

    // Types d'annonces avec leur valeur en points
    final List<({String cle, String nom, int nb, int val})> annoncesDefs = [
      (
        cle: Annonces.troisCartes,
        nom: context.l10n.courttroiscartes,
        nb: partie.troisCartes,
        val: 20,
      ),
      (
        cle: Annonces.cinquante,
        nom: '50 ${context.l10n.pts}',
        nb: partie.cinquante,
        val: 50,
      ),
      (
        cle: Annonces.cent,
        nom: '100 ${context.l10n.pts}',
        nb: partie.cent,
        val: 100,
      ),
      (
        cle: Annonces.centAs,
        nom: context.l10n.courtcentas,
        nb: partie.centLesAs,
        val: 100,
      ),
      (
        cle: Annonces.centRois,
        nom: context.l10n.courtcentrois,
        nb: partie.centLesRois,
        val: 100,
      ),
      (
        cle: Annonces.centDames,
        nom: context.l10n.courtcentdames,
        nb: partie.centLesDames,
        val: 100,
      ),
      (
        cle: Annonces.centDix,
        nom: context.l10n.courtcentdix,
        nb: partie.centLesDix,
        val: 100,
      ),
      (
        cle: Annonces.centCinquanteNells,
        nom: context.l10n.courtnells,
        nb: partie.centCinquanteLesNells,
        val: 150,
      ),
      (
        cle: Annonces.deuxCentsBuurs,
        nom: context.l10n.courtbuurs,
        nb: partie.deuxCentsLesBuugs,
        val: 200,
      ),
      (
        cle: Annonces.stock,
        nom: context.l10n.annoncestock,
        nb: partie.stock,
        val: 20,
      ),
    ];
    final List<_LigneDetail> lignesAnnonces = [
      for (final a in annoncesDefs)
        _LigneDetail(
          nom: a.nom,
          quantite: a.nb,
          points: partie.pointsDe(a.cle, a.nb, a.val),
        ),
    ];
    final int totalNombreAnnonces = annoncesDefs.fold(
      0,
      (sum, a) => sum + a.nb,
    );

    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: ExpansionTile(
        onExpansionChanged: Sons.deplier,
        shape: const Border(),
        title: Text(
          '${titre ?? '${context.l10n.partie} ${index + 1}'} · $resultat',
          style: AppTypography.bodyStrong.copyWith(
            color: partie.resultat == 'victoire'
                ? AppColors.victoireVive
                : (partie.resultat == 'defaite'
                      ? AppColors.defaite
                      : AppColors.nul),
          ),
        ),
        subtitle: Text(
          modePomme || modeRams
              ? '${context.l10n.points} : ${partie.pointsPlies} · '
                    '${nomPommes(context.l10n)} : ${partie.pommes}'
              : '${context.l10n.plis} : ${partie.pointsPlies} · '
                    '${context.l10n.annonces} : ${partie.pointsAnnonces}',
          style: AppTypography.caption,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGraphique(),
                if (partie.dateInt > 0)
                  Text(
                    MaterialLocalizations.of(context).formatFullDate(
                      DateTime.fromMillisecondsSinceEpoch(partie.dateInt),
                    ),
                    style: AppTypography.captionStrong,
                  ),
                if (modeRams) ...[
                  for (final (nom, valeur) in [
                    (context.l10n.points, partie.pointsPlies),
                    (context.l10n.plis, partie.nbPlis),
                    (symboleOiseau, partie.oiseaux),
                    (nomPommes(context.l10n), partie.pommes),
                    (context.l10n.passes, partie.passes),
                    (context.l10n.blindsprises, partie.blinds),
                    (context.l10n.objectif, partie.objectif),
                  ])
                    TextePomme('$nom : $valeur'),
                ] else if (modePomme) ...[
                  Text("${context.l10n.points} : ${partie.pointsPlies}"),
                  Text('${nomPommes(context.l10n)} : ${partie.pommes}'),
                  Text("${context.l10n.objectif} : ${partie.objectif}"),
                ] else ...[
                  Text("${context.l10n.equipe} : ${partie.equipe}"),
                  Text(
                    "${context.l10n.pointsdesplis} : ${partie.pointsPlies} (${propPlis.toStringAsFixed(1)}%)",
                  ),
                  Text(
                    "${context.l10n.pointdesannonces} : ${partie.pointsAnnonces} (${propAnnonces.toStringAsFixed(1)}%)",
                  ),
                  Text("${context.l10n.objectif} : ${partie.objectif}"),
                  const Divider(),
                  _TableauDetails(
                    titre: context.l10n.detailsdesplis,
                    titreColonne: context.l10n.plies,
                    lignes: lignesPlies,
                    totalQte: partie.nbTours,
                    totalPts: partie.pointsPlies,
                  ),
                  _TableauDetails(
                    titre: context.l10n.detailsdesannonces,
                    titreColonne: context.l10n.annonce,
                    lignes: lignesAnnonces,
                    totalQte: totalNombreAnnonces,
                    totalPts: partie.pointsAnnonces,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  WIDGETS : CARTE D'UNE PARTIE ENREGISTRÉE (VUE « PARTIES »)
// ============================================================================

/// _BlocEquipe
/// Rôle   : bloc d'une équipe dans la carte d'une partie Jass / Mise : nom de
///          l'équipe (couronne si gagnante), joueurs et score.
/// Entrées: [partie] partie enregistrée ; [equipe] 1 ou 2 ;
///          [gagnante] true si l'équipe a gagné ; [nomJoueur] nom d'un joueur.
class _BlocEquipe extends StatelessWidget {
  final PartieEnregistree partie;
  final int equipe;
  final bool gagnante;
  final _NomJoueurPartie nomJoueur;

  const _BlocEquipe({
    required this.partie,
    required this.equipe,
    required this.gagnante,
    required this.nomJoueur,
  });

  @override
  Widget build(BuildContext context) {
    final noms = (equipe == 1 ? partie.equipe1 : partie.equipe2)
        .map(nomJoueur)
        .toList();

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: gagnante ? AppColors.victoire : AppColors.bordureNeutre,
            width: gagnante ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (gagnante)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: FaIcon(
                      FontAwesomeIcons.crown,
                      size: 14,
                      color: AppColors.couronne,
                    ),
                  ),
                Text(
                  context.l10n.equipenumero(equipe),
                  style: AppTypography.captionStrong,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              noms.isEmpty ? '—' : noms.join('\n'),
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
            const SizedBox(height: 4),
            Text(
              '${partie.scoreEquipe(equipe).toInt()} ${context.l10n.pts}',
              style: AppTypography.bodyStrong.copyWith(
                color: gagnante ? AppColors.victoire : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// _ResumeEquipes
/// Rôle   : résumé d'une partie Jass / Mise : les deux équipes côte à côte,
///          puis une ligne (résultat, objectif, ratios, nombre de tours).
/// Entrées: [partie] partie enregistrée ; [nomJoueur] nom d'un joueur.
class _ResumeEquipes extends StatelessWidget {
  final PartieEnregistree partie;
  final _NomJoueurPartie nomJoueur;

  const _ResumeEquipes({required this.partie, required this.nomJoueur});

  @override
  Widget build(BuildContext context) {
    final p = partie;
    final int? gagnante = p.equipeGagnante;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BlocEquipe(
              partie: p,
              equipe: 1,
              gagnante: gagnante == 1,
              nomJoueur: nomJoueur,
            ),
            const SizedBox(width: 10),
            _BlocEquipe(
              partie: p,
              equipe: 2,
              gagnante: gagnante == 2,
              nomJoueur: nomJoueur,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${gagnante == null ? context.l10n.egalitecourt : context.l10n.victoireequipe(gagnante)}'
          ' · ${context.l10n.objectif} ${p.objectif2 == 0 || p.objectif2 == p.objectif ? '${p.objectif}' : '${p.objectif} / ${p.objectif2}'}'
          ' · ${context.l10n.plis} ${p.ratioPlis.toStringAsFixed(1)}%'
          ' · ${context.l10n.annonces} ${p.ratioAnnonces.toStringAsFixed(1)}%'
          ' · ${context.l10n.nombretours(p.nbTours)}',
          textAlign: TextAlign.center,
          style: AppTypography.caption,
        ),
      ],
    );
  }
}

/// _LigneClassementPomme
/// Rôle   : une ligne du podium d'une partie Pomme ou Ram's : rang, nom du joueur et
///          son score.
/// Entrées: [place] rang du joueur ; [nom] nom affiché ; [detail] texte du
///          score (points et pommes).
class _LigneClassementPomme extends StatelessWidget {
  final int place;
  final String nom;
  final String detail;

  const _LigneClassementPomme({
    required this.place,
    required this.nom,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          _BadgeRang(
            place: place,
            rayon: 10,
            couleurFond: _couleurPlace(place),
            couleurTexte: AppColors.texteSurPodium,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(nom, overflow: TextOverflow.ellipsis)),
          TextePomme(detail, style: AppTypography.caption),
        ],
      ),
    );
  }
}

/// _ClassementPomme
/// Rôle   : résumé d'une partie Pomme : le classement des joueurs, puis une
///          ligne avec l'objectif et le ratio de pommes.
/// Entrées: [partie] partie enregistrée ; [nomJoueur] nom d'un joueur.
class _ClassementPomme extends StatelessWidget {
  final PartieEnregistree partie;
  final _NomJoueurPartie nomJoueur;

  const _ClassementPomme({required this.partie, required this.nomJoueur});

  @override
  Widget build(BuildContext context) {
    final classes = partie.joueursPommeClasses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < classes.length; i++)
          _LigneClassementPomme(
            place: i + 1,
            nom: nomJoueur(
              JoueurPartie(id: classes[i].id, nom: classes[i].nom),
            ),
            detail: context.l10n.pointsetpommes(
              classes[i].points,
              classes[i].pommes,
            ),
          ),
        const SizedBox(height: 4),
        TextePomme(
          '${context.l10n.objectif} ${partie.objectif} · ${context.l10n.ratiode(nomPommes(context.l10n))} ${partie.ratioPommes.toStringAsFixed(1)}%',
          style: AppTypography.caption,
        ),
      ],
    );
  }
}

/// _ClassementRams
/// Rôle   : résumé d'une partie de Ram's : classement, objectif et valeur d'une pomme.
/// Entrées: [partie] partie enregistrée ; [nomJoueur] nom d'un joueur.
class _ClassementRams extends StatelessWidget {
  final PartieEnregistree partie;
  final _NomJoueurPartie nomJoueur;

  const _ClassementRams({required this.partie, required this.nomJoueur});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scores = partie.scoresRams;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final i in scores.classement)
          _LigneClassementPomme(
            place: scores.place(i),
            nom: nomJoueur(partie.joueursRams[i]),
            detail: l.pointsetpommes(scores.score(i), scores.pommes(i)),
          ),
        const SizedBox(height: 4),
        TextePomme(
          '${l.objectif} ${partie.objectif} · ${l.pommevaut(-partie.penaliteRams)} · ${l.nombretours(partie.toursRams.length)}',
          style: AppTypography.caption,
        ),
      ],
    );
  }
}

/// _ToursAtout
/// Rôle   : section dépliable d'une partie Jass / Mise : pour chaque tour, qui
///          a fait atout, la couleur, les points des plis et les matchs.
/// Entrées: [partie] partie enregistrée ; [nomJoueur] nom d'un joueur.
class _ToursAtout extends StatelessWidget {
  final PartieEnregistree partie;
  final _NomJoueurPartie nomJoueur;

  const _ToursAtout({required this.partie, required this.nomJoueur});

  String _nom(String? id) {
    for (final j in partie.tousLesJoueurs) {
      if (j.id == id) return nomJoueur(j);
    }
    return '—';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final joueursSuivis = partie.plis.any((p) => p.atoutPar != null);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: _SectionDepliable(
        titre: joueursSuivis ? l.quiafaitatout : l.atout,
        sousTitre: l.nombretours(partie.plis.length),
        ouverteInitialement: false,
        children: [
          for (final (i, pli) in partie.plis.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(
                    '${l.tourn}${i + 1}  ',
                    style: AppTypography.captionStrong,
                  ),
                  if (pli.couleurAtout case final couleur?) ...[
                    PastilleCouleur(couleur),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(
                      !joueursSuivis
                          ? ''
                          : pli.chibres.isEmpty
                          ? _nom(pli.atoutPar)
                          : '${_nom(pli.atoutPar)} · ${l.chibrepar(pli.chibres.map(_nom).join(', '))}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ),
                  if (pli.description == Annonces.match)
                    Text(
                      pli.matchARebours ? l.matcharebours : l.annoncematch,
                      style: AppTypography.captionStrong.copyWith(
                        color: AppColors.annonce,
                      ),
                    ),
                  Text(
                    '  ${pli.brut(1).toInt()} - ${pli.brut(2).toInt()}',
                    style: AppTypography.captionStrong,
                  ),
                  if (pli.compteDouble) ...[
                    const SizedBox(width: 6),
                    Etiquette(l.tourdouble),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// _CartePartieEnregistree
/// Courbe d'un joueur (ou de son équipe) et sa position dans la partie.
typedef _CourbeJoueur = ({CourbePoints courbe, int position});

/// Rôle   : carte d'une partie enregistrée : titre, date, bouton supprimer et
///          résumé (podium en Pomme, équipes en Jass / Mise). Dépliée, elle
///          montre le détail de chaque joueur ou équipe.
/// Entrées: [partie] partie enregistrée ; [nomJoueur] nom d'un joueur ;
///          [onSupprimer] appelé sur le bouton supprimer.
class _CartePartieEnregistree extends StatelessWidget {
  final PartieEnregistree partie;
  final _NomJoueurPartie nomJoueur;
  final PartieEnregistree? precedente; // revanche : la partie d'avant
  final String? lieu; // null : pas enregistré
  final VoidCallback onSupprimer;

  const _CartePartieEnregistree({
    required this.partie,
    required this.precedente,
    required this.lieu,
    required this.nomJoueur,
    required this.onSupprimer,
  });

  @override
  Widget build(BuildContext context) {
    final bool pomme = partie.mode == 'pomme';
    final bool rams = partie.mode == 'rams';
    final String titre = _titrePartie(context.l10n, partie);
    final courbe = CourbePoints.dePartie(
      partie,
      nomEquipe: context.l10n.equipenumero,
      nomJoueur: nomJoueur,
    );
    final classes = partie.joueursPommeClasses;
    _CourbeJoueur seule(int i) => (courbe: courbe.seule(i), position: i);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.transparent),
        child: ExpansionTile(
          onExpansionChanged: Sons.deplier,
          tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          shape: const Border(),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  titre,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyStrong,
                ),
              ),
              Text(_formatDate(partie.date), style: AppTypography.caption),
              if (!courbe.vide)
                IconButton(
                  tooltip: context.l10n.graphiquedespoints,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.show_chart, size: 22),
                  onPressed: () => Page_Graphique.ouvrir(context, courbe),
                ),
              IconButton(
                tooltip: context.l10n.supprimerlapartie,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.only(left: 6),
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.delete,
                  color: AppColors.danger,
                  size: 22,
                ),
                onPressed: onSupprimer,
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RappelVariante(Variante.parNom(partie.variante)),
                _InfosPartie(
                  partie: partie,
                  precedente: precedente,
                  lieu: lieu,
                ),
                rams
                    ? _ClassementRams(partie: partie, nomJoueur: nomJoueur)
                    : pomme
                    ? _ClassementPomme(partie: partie, nomJoueur: nomJoueur)
                    : _ResumeEquipes(partie: partie, nomJoueur: nomJoueur),
              ],
            ),
          ),
          children: rams
              ? [
                  for (final i in partie.scoresRams.classement)
                    _CartePartieStat(
                      partie: partie.statPourJoueurRams(i),
                      index: i,
                      modePomme: false,
                      modeRams: true,
                      courbe: () => seule(i),
                      titre:
                          '${partie.scoresRams.place(i)}. ${nomJoueur(partie.joueursRams[i])}',
                    ),
                ]
              : pomme
              ? [
                  for (int i = 0; i < classes.length; i++)
                    _CartePartieStat(
                      partie: partie.statPourJoueurPomme(classes[i]),
                      index: i,
                      modePomme: true,
                      courbe: () =>
                          seule(partie.joueursPomme.indexOf(classes[i])),
                      titre:
                          '${i + 1}. ${nomJoueur(JoueurPartie(id: classes[i].id, nom: classes[i].nom))}',
                    ),
                ]
              : [
                  _CartePartieStat(
                    partie: partie.statPourEquipe(1),
                    index: 0,
                    modePomme: false,
                    titre: context.l10n.equipe1,
                    courbe: () => seule(0),
                  ),
                  _CartePartieStat(
                    partie: partie.statPourEquipe(2),
                    index: 1,
                    modePomme: false,
                    titre: context.l10n.equipe2,
                    courbe: () => seule(1),
                  ),
                  if (partie.plis.any(
                    (p) => p.atoutPar != null || p.couleurAtout != null,
                  ))
                    _ToursAtout(partie: partie, nomJoueur: nomJoueur),
                ],
        ),
      ),
    );
  }
}

// ============================================================================
//  WIDGETS : BRIQUES DES FENÊTRES DE FILTRES
// ============================================================================

/// _TitreSection
/// Rôle   : titre en gras d'une section dans une fenêtre de dialogue.
/// Entrées: [texte] le titre.
class _TitreSection extends StatelessWidget {
  final String texte;

  const _TitreSection(this.texte);

  @override
  Widget build(BuildContext context) {
    return Text(texte, style: AppTypography.bodyStrong);
  }
}

/// _SectionDepliable
/// Rôle   : section repliable d'une fenêtre de filtres (titre, sous-titre
///          et contenu).
/// Entrées: [titre] et [sousTitre] textes de l'en-tête ;
///          [ouverteInitialement] ouverte dès l'affichage ;
///          [children] contenu de la section.
class _SectionDepliable extends StatelessWidget {
  final String titre;
  final String sousTitre;
  final bool ouverteInitialement;
  final List<Widget> children;

  const _SectionDepliable({
    required this.titre,
    required this.sousTitre,
    required this.ouverteInitialement,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      onExpansionChanged: Sons.deplier,
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: ouverteInitialement,
      title: Text(titre),
      subtitle: Text(sousTitre, style: AppTypography.caption),
      children: children,
    );
  }
}

/// _ChoixModeSelection
/// Rôle   : deux puces « Voir seulement » / « Cacher » qui disent ce qu'on
///          fait des éléments cochés.
/// Entrées: [mode] choix actuel ; [onChange] appelé avec le nouveau choix.
class _ChoixModeSelection extends StatelessWidget {
  final ModeSelectionJoueurs mode;
  final ValueChanged<ModeSelectionJoueurs> onChange;

  const _ChoixModeSelection({required this.mode, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      children: [
        ChoiceChip(
          label: Text(context.l10n.voirseulement),
          selected: mode == ModeSelectionJoueurs.voir,
          onSelected: (_) => onChange(ModeSelectionJoueurs.voir),
        ),
        ChoiceChip(
          label: Text(context.l10n.cacher),
          selected: mode == ModeSelectionJoueurs.cacher,
          onSelected: (_) => onChange(ModeSelectionJoueurs.cacher),
        ),
      ],
    );
  }
}

/// _CaseSelection
/// Rôle   : ligne avec une case à cocher dans une fenêtre de filtres
///          (icône « personne » pour un invité).
/// Entrées: [titre] texte ; [coche] état de la case ; [onChange] appelé avec
///          le nouvel état ; [sousTitre] petit texte optionnel ;
///          [invite] true pour afficher l'icône invité.
class _CaseSelection extends StatelessWidget {
  final String titre;
  final bool coche;
  final ValueChanged<bool> onChange;
  final String? sousTitre;
  final bool invite;

  const _CaseSelection({
    required this.titre,
    required this.coche,
    required this.onChange,
    this.sousTitre,
    this.invite = false,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      value: coche,
      title: Text(titre),
      subtitle: sousTitre == null
          ? null
          : Text(sousTitre!, style: AppTypography.caption),
      secondary: invite ? const Icon(Icons.person_outline) : null,
      onChanged: (v) {
        onChange(v == true);
        RetourHaptique.basculer();
      },
    );
  }
}

// ============================================================================
//  WIDGETS : FENÊTRES DE DIALOGUE
// ============================================================================

/// _DialogueFiltresParties
/// Rôle   : fenêtre « Filtrer les parties » : joueurs présents + parties
///          choisies (voir seulement certaines parties, ou les cacher).
///          Renvoie les choix à « Appliquer », null si annulée.
/// Entrées: [joueurs] joueurs proposés (clé, nom) ; [parties] parties du
///          mode ; [joueursChoisis], [partiesChoisies], [mode] choix actuels.
///          Ouverture : `_DialogueFiltresParties.ouvrir(...)`.
class _DialogueFiltresParties extends StatefulWidget {
  final List<MapEntry<String, String>> joueurs;
  final List<PartieEnregistree> parties;
  final Set<String> joueursChoisis;
  final Set<String> partiesChoisies;
  final Set<Variante> variantesChoisies;
  final ModeSelectionJoueurs mode;

  const _DialogueFiltresParties({
    required this.joueurs,
    required this.parties,
    required this.joueursChoisis,
    required this.partiesChoisies,
    required this.variantesChoisies,
    required this.mode,
  });

  static Future<_FiltresPartiesChoisis?> ouvrir(
    BuildContext context, {
    required List<MapEntry<String, String>> joueurs,
    required List<PartieEnregistree> parties,
    required Set<String> joueursChoisis,
    required Set<String> partiesChoisies,
    required Set<Variante> variantesChoisies,
    required ModeSelectionJoueurs mode,
  }) {
    return showDialog<_FiltresPartiesChoisis>(
      context: context,
      builder: (_) => _DialogueFiltresParties(
        joueurs: joueurs,
        parties: parties,
        joueursChoisis: joueursChoisis,
        partiesChoisies: partiesChoisies,
        variantesChoisies: variantesChoisies,
        mode: mode,
      ),
    );
  }

  @override
  State<_DialogueFiltresParties> createState() =>
      _DialogueFiltresPartiesState();
}

class _DialogueFiltresPartiesState extends State<_DialogueFiltresParties> {
  // Copies de travail : on ne modifie la page qu'au clic sur « Appliquer »
  late final Set<String> _joueursChoisis = {...widget.joueursChoisis};
  late final Set<String> _partiesChoisies = {...widget.partiesChoisies};
  late final Set<Variante> _variantesChoisies = {...widget.variantesChoisies};
  late ModeSelectionJoueurs _mode = widget.mode;

  /// Seulement les variantes déjà jouées.
  List<Variante> get _variantes {
    final jouees = {
      for (final p in widget.parties) Variante.parNom(p.variante),
    };
    return Variante.values.where(jouees.contains).toList();
  }

  void _cocher<T>(Set<T> ensemble, T cle, bool coche) {
    setState(() {
      if (coche) {
        ensemble.add(cle);
      } else {
        ensemble.remove(cle);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.filtrerparties),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _SectionDepliable(
                titre: context.l10n.joueurspresents(_joueursChoisis.length),
                sousTitre: context.l10n.joueurspresentsaide,
                ouverteInitialement: _joueursChoisis.isNotEmpty,
                children: [
                  if (widget.joueurs.isEmpty)
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(context.l10n.aucunjoueurdansparties),
                    ),
                  for (final e in widget.joueurs)
                    _CaseSelection(
                      titre: e.value,
                      invite: e.key.startsWith('invite:'),
                      coche: _joueursChoisis.contains(e.key),
                      onChange: (v) => _cocher(_joueursChoisis, e.key, v),
                    ),
                ],
              ),
              if (_variantes.length > 1)
                _SectionDepliable(
                  titre: context.l10n.variantes,
                  sousTitre: _variantes
                      .map((v) => v.titre(context.l10n))
                      .join(', '),
                  ouverteInitialement: _variantesChoisies.isNotEmpty,
                  children: [
                    for (final v in _variantes)
                      _CaseSelection(
                        titre: v.titre(context.l10n),
                        coche: _variantesChoisies.contains(v),
                        onChange: (c) => _cocher(_variantesChoisies, v, c),
                      ),
                  ],
                ),
              _SectionDepliable(
                titre: context.l10n.partieschoisiestitre(
                  _partiesChoisies.length,
                ),
                sousTitre: context.l10n.partieschoisiesaide,
                ouverteInitialement: _partiesChoisies.isNotEmpty,
                children: [
                  _ChoixModeSelection(
                    mode: _mode,
                    onChange: (m) => setState(() => _mode = m),
                  ),
                  if (widget.parties.isEmpty)
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(context.l10n.aucunepartieenregistree),
                    ),
                  for (final p in widget.parties)
                    _CaseSelection(
                      titre: _titrePartie(context.l10n, p),
                      sousTitre:
                          '${_formatDate(p.date)} · ${p.pointsTotaux} ${context.l10n.pts}',
                      coche: _partiesChoisies.contains(p.id),
                      onChange: (v) => _cocher(_partiesChoisies, p.id, v),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            _joueursChoisis.clear();
            _partiesChoisies.clear();
            _variantesChoisies.clear();
            _mode = ModeSelectionJoueurs.voir;
          }),
          child: Text(context.l10n.effacer),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.annuler),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            _FiltresPartiesChoisis(
              joueurs: _joueursChoisis,
              parties: _partiesChoisies,
              variantes: _variantesChoisies,
              mode: _mode,
            ),
          ),
          child: Text(context.l10n.appliquer),
        ),
      ],
    );
  }
}

/// _DialogueFiltresJoueurs
/// Rôle   : fenêtre « Filtrer les joueurs » : invités (tous / cachés /
///          seulement) + joueurs choisis (voir seulement, ou cacher).
///          Renvoie les choix à « Appliquer », null si annulée.
/// Entrées: [joueurs] joueurs proposés (triés par nom) ; [invites], [mode],
///          [choisis] choix actuels.
///          Ouverture : `_DialogueFiltresJoueurs.ouvrir(...)`.
class _DialogueFiltresJoueurs extends StatefulWidget {
  final List<CompteJoueur> joueurs;
  final FiltreInvites invites;
  final ModeSelectionJoueurs mode;
  final Set<String> choisis;

  const _DialogueFiltresJoueurs({
    required this.joueurs,
    required this.invites,
    required this.mode,
    required this.choisis,
  });

  static Future<_FiltresJoueursChoisis?> ouvrir(
    BuildContext context, {
    required List<CompteJoueur> joueurs,
    required FiltreInvites invites,
    required ModeSelectionJoueurs mode,
    required Set<String> choisis,
  }) {
    return showDialog<_FiltresJoueursChoisis>(
      context: context,
      builder: (_) => _DialogueFiltresJoueurs(
        joueurs: joueurs,
        invites: invites,
        mode: mode,
        choisis: choisis,
      ),
    );
  }

  @override
  State<_DialogueFiltresJoueurs> createState() =>
      _DialogueFiltresJoueursState();
}

class _DialogueFiltresJoueursState extends State<_DialogueFiltresJoueurs> {
  // Copies de travail : on ne modifie la page qu'au clic sur « Appliquer »
  late FiltreInvites _invites = widget.invites;
  late ModeSelectionJoueurs _mode = widget.mode;
  late final Set<String> _choisis = {...widget.choisis};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.filtrerjoueurs),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TitreSection(context.l10n.invites),
              Wrap(
                spacing: 6,
                children: [
                  for (final e in {
                    FiltreInvites.tous: context.l10n.tous,
                    FiltreInvites.masquer: context.l10n.cacherinvites,
                    FiltreInvites.seulement: context.l10n.seulementinvites,
                  }.entries)
                    ChoiceChip(
                      label: Text(e.value),
                      selected: _invites == e.key,
                      onSelected: (_) => setState(() => _invites = e.key),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _TitreSection(context.l10n.joueurschoisistitre),
              _ChoixModeSelection(
                mode: _mode,
                onChange: (m) => setState(() => _mode = m),
              ),
              if (_choisis.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    context.l10n.aucunjoueurcoche,
                    style: AppTypography.caption.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              for (final j in widget.joueurs)
                _CaseSelection(
                  titre: _nomAffiche(j),
                  invite: j.estInvite,
                  coche: _choisis.contains(j.id),
                  onChange: (v) => setState(() {
                    if (v) {
                      _choisis.add(j.id);
                    } else {
                      _choisis.remove(j.id);
                    }
                  }),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            _invites = _filtreInvitesParDefaut;
            _mode = ModeSelectionJoueurs.voir;
            _choisis.clear();
          }),
          child: Text(context.l10n.reinitialiser),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.annuler),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            _FiltresJoueursChoisis(
              invites: _invites,
              mode: _mode,
              choisis: _choisis,
            ),
          ),
          child: Text(context.l10n.appliquer),
        ),
      ],
    );
  }
}

/// _DialogueSuppressionPartie
/// Rôle   : pop-up de confirmation avant de supprimer une partie enregistrée.
///          Renvoie true si l'utilisateur confirme, false s'il annule.
/// Entrées: [partie] partie à supprimer.
///          Ouverture : `_DialogueSuppressionPartie.ouvrir(...)`.
class _DialogueSuppressionPartie extends StatelessWidget {
  final PartieEnregistree partie;

  const _DialogueSuppressionPartie({required this.partie});

  static Future<bool?> ouvrir(
    BuildContext context, {
    required PartieEnregistree partie,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => _DialogueSuppressionPartie(partie: partie),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(context.l10n.supprimerlapartie),
      content: Text(
        context.l10n.supprimerpartiemessage(
          _titrePartie(context.l10n, partie),
          _formatDate(partie.date),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(langue.annuler),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            langue.supprimer,
            style: const TextStyle(
              color: AppColors.surAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
