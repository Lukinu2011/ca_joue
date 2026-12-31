/// ============================================================================
/// Page_Statistique.dart — Statistiques des joueurs et des parties.
///
/// Contenu principal :
///  - _chargerEtTrierDonnees() / _trierListe() : lecture et tri des joueurs.
///  - _partiesAffichees() : parties du mode, filtrées et triées.
///  - _ouvrirFiltresParties() / _ouvrirFiltresJoueurs() / _supprimerPartie().
///  - _VueJoueurs / _VueParties : les deux vues de la page.
///  - _BarreTriJoueurs / _BarreTriParties / _BarreRechercheFiltre : outils.
///  - _CarteJoueur / _CartePartieEnregistree / _CartePartieStat : cartes.
///  - _StatsGlobales* / _TableauDetails / _BlocEquipe : détails.
///  - _ToursAtout : qui a fait atout à chaque tour, et la couleur.
///  - _DialogueFiltres* / _DialogueSuppressionPartie : fenêtres.
///
/// Chaque élément visuel est un widget dédié : pour réorganiser la page,
/// déplacer les widgets dans Page_Statistiques.build().
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../compte_joueur.dart';
import '../partie_stat.dart';
import '../partie_enregistree.dart';
import '../gestionnaire_comptes.dart';
import '../l10n/l10n_ext.dart';
import '../models/annonces.dart';
import '../models/variante.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/retour_haptique.dart';
import '../widgets/choix_variante.dart';
import 'Page_Carte.dart';
import '../widgets/couleurs_cartes.dart';
import '../widgets/etiquette.dart';
import '../widgets/icone_pomme.dart';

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
///          revanche, null si elle a été supprimée.
class _InfosPartie extends StatelessWidget {
  final PartieEnregistree partie;
  final PartieEnregistree? precedente;

  const _InfosPartie({required this.partie, required this.precedente});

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
    // Comptes + invités (joueurs sans compte), avec leurs statistiques
    final liste = GestionComptes.recupererTousLesJoueursAvecStats();
    _trierListe(liste, _critereActuel);
    setState(() {
      _joueurs = liste;
      _parties = GestionComptes.recupererToutesLesParties();
      _comptesParId = {
        for (final c in liste)
          if (!c.estInvite) c.id: c,
      };
      _chargement = false;
    });
  }

  void _trierListe(List<CompteJoueur> liste, CritereTri critere) {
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
  }

  void _changerCritereTri(CritereTri nouveauCritere) {
    setState(() {
      _critereActuel = nouveauCritere;
      _trierListe(_joueurs, _critereActuel);
    });
  }

  /// Un second appui sur le critère déjà choisi inverse l'ordre.
  void _changerCritereParties(CritereTriPartie critere) {
    setState(() {
      if (_critereParties == critere) {
        _ordreCroissant = !_ordreCroissant;
      } else {
        _critereParties = critere;
        _ordreCroissant = false;
      }
    });
  }

  void _changerModeJeu(ModeJeu nouveauMode) {
    if (_modeActuel == nouveauMode) return;
    setState(() {
      _modeActuel = nouveauMode;
      _critereActuel = CritereTri.victoires;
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
      if (!_partieDuMode(p)) return false;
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
      CritereTriPartie.points => p.pointsTotaux.toDouble(),
      CritereTriPartie.objectif => p.objectifMax.toDouble(),
      CritereTriPartie.ratioPlis => p.ratioPlis,
      CritereTriPartie.ratioAnnonces => p.ratioAnnonces,
      CritereTriPartie.ratioPommes => p.ratioPommes,
    };

    liste.sort((a, b) {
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
      body: SafeArea(top: false, child: _chargement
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
                    barreTri: _BarreTriParties(
                      mode: _modeActuel,
                      critereActuel: _critereParties,
                      ordreCroissant: _ordreCroissant,
                      onChange: _changerCritereParties,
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
                    joueurs: joueursAffiches,
                    mode: _modeActuel,
                    barreTri: _BarreTriJoueurs(
                      mode: _modeActuel,
                      critereActuel: _critereActuel,
                      onChange: _changerCritereTri,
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
            )),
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
  Size get preferredSize => const Size.fromHeight(40);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(titre, style: AppTypography.headline),
      actions: [
        IconButton(
          tooltip: context.l10n.cartedesparties,
          icon: const Icon(Icons.map, size: AppIconSize.lg),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const Page_Carte()),
          ),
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
    final double largeurecran = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: largeurecran * 0.04,
        vertical: 4,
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
        showSelectedIcon: false, // quatre jeux : la place est comptée
        selected: {mode},
        onSelectionChanged: (Set<ModeJeu> selection) => onChange(selection.first),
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
    final double largeurecran = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: largeurecran * 0.04,
        vertical: 4,
      ),
      child: SegmentedButton<VueStats>(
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
///          [messageVide] texte affiché si la liste est vide.
class _ListeDefilante extends StatelessWidget {
  final List<Widget> entete;
  final int nbElements;
  final IndexedWidgetBuilder constructeurElement;
  final String messageVide;

  const _ListeDefilante({
    required this.entete,
    required this.nbElements,
    required this.constructeurElement,
    required this.messageVide,
  });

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
              child: Center(child: Text(messageVide)),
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
/// Rôle   : vue « Joueurs » : barre de tri, filtres, statistiques globales,
///          puis la liste des joueurs classés.
/// Entrées: [joueurs] joueurs à afficher ; [mode] mode de jeu ;
///          [barreTri], [filtres], [statsGlobales] widgets de l'en-tête.
class _VueJoueurs extends StatelessWidget {
  final List<CompteJoueur> joueurs;
  final ModeJeu mode;
  final Widget barreTri;
  final Widget filtres;
  final Widget statsGlobales;

  const _VueJoueurs({
    required this.joueurs,
    required this.mode,
    required this.barreTri,
    required this.filtres,
    required this.statsGlobales,
  });

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;

    return _ListeDefilante(
      entete: [barreTri, filtres, const Divider(height: 1), statsGlobales],
      nbElements: joueurs.length,
      messageVide: langue.aucunjoueurenregistre,
      constructeurElement: (context, index) =>
          _CarteJoueur(joueur: joueurs[index], rang: index, mode: mode),
    );
  }
}

/// _VueParties
/// Rôle   : vue « Parties » : barre de tri, filtres, statistiques globales,
///          puis la liste des parties enregistrées.
/// Entrées: [parties] parties à afficher ; [nomJoueur] nom d'un joueur ;
///          [partieParId] retrouve la partie d'avant une revanche ;
///          [onSupprimer] appelé pour supprimer une partie ;
///          [barreTri], [filtres], [statsGlobales] widgets de l'en-tête.
class _VueParties extends StatelessWidget {
  final List<PartieEnregistree> parties;
  final _NomJoueurPartie nomJoueur;
  final PartieEnregistree? Function(String? id) partieParId;
  final ValueChanged<PartieEnregistree> onSupprimer;
  final Widget barreTri;
  final Widget filtres;
  final Widget statsGlobales;

  const _VueParties({
    required this.parties,
    required this.nomJoueur,
    required this.partieParId,
    required this.onSupprimer,
    required this.barreTri,
    required this.filtres,
    required this.statsGlobales,
  });

  @override
  Widget build(BuildContext context) {
    return _ListeDefilante(
      entete: [
        barreTri,
        filtres,
        const SizedBox(height: 4),
        const Divider(height: 1),
        statsGlobales,
      ],
      nbElements: parties.length,
      messageVide: context.l10n.aucunepartie,
      constructeurElement: (context, index) => _CartePartieEnregistree(
        partie: parties[index],
        precedente: partieParId(parties[index].revancheDe),
        nomJoueur: nomJoueur,
        onSupprimer: () => onSupprimer(parties[index]),
      ),
    );
  }
}

// ============================================================================
//  WIDGETS : BARRES DE TRI
// ============================================================================

/// _BarreDefilante
/// Rôle   : bande horizontale défilante qui contient une rangée de boutons.
/// Entrées: [children] les boutons à afficher.
class _BarreDefilante extends StatelessWidget {
  final List<Widget> children;

  const _BarreDefilante({required this.children});

  @override
  Widget build(BuildContext context) {
    final Size ecran = MediaQuery.of(context).size;

    return Container(
      height: ecran.height * 0.06,
      margin: EdgeInsets.symmetric(vertical: ecran.height * 0.01),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: ecran.width * 0.02),
        children: children,
      ),
    );
  }
}

/// _BoutonTri
/// Rôle   : bouton (puce) d'un critère de tri ; en gras quand il est choisi.
/// Entrées: [label] texte ; [icone] icône ; [selectionne] critère actif ;
///          [onPressed] appelé au clic ; [iconeSelectionnee] icône à la place
///          de [icone] quand il est actif (ex. flèche d'ordre) ;
///          [couleurIconeSelectionnee] couleur de l'icône quand il est actif.
class _BoutonTri extends StatelessWidget {
  final String label;
  final IconData icone;
  final bool selectionne;
  final VoidCallback onPressed;
  final IconData? iconeSelectionnee;
  final Color? couleurIconeSelectionnee;

  const _BoutonTri({
    required this.label,
    required this.icone,
    required this.selectionne,
    required this.onPressed,
    this.iconeSelectionnee,
    this.couleurIconeSelectionnee,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ChoiceChip(
        avatar: Icon(
          selectionne ? (iconeSelectionnee ?? icone) : icone,
          size: 16,
          color: selectionne ? couleurIconeSelectionnee : null,
        ),
        label: TextePomme(label),
        selected: selectionne,
        labelStyle: TextStyle(
          fontWeight: selectionne ? FontWeight.bold : FontWeight.normal,
        ),
        onSelected: (_) => onPressed(),
      ),
    );
  }
}

/// _BarreTriJoueurs
/// Rôle   : rangée des critères de tri de la vue « Joueurs » (la liste des
///          critères dépend du mode : Pomme ou Jass / Mise).
/// Entrées: [mode] mode de jeu ; [critereActuel] critère choisi ;
///          [onChange] appelé avec le nouveau critère.
class _BarreTriJoueurs extends StatelessWidget {
  final ModeJeu mode;
  final CritereTri critereActuel;
  final ValueChanged<CritereTri> onChange;

  const _BarreTriJoueurs({
    required this.mode,
    required this.critereActuel,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;

    Widget bouton(String label, CritereTri critere, IconData icone) {
      return _BoutonTri(
        label: label,
        icone: icone,
        selectionne: critereActuel == critere,
        couleurIconeSelectionnee: AppColors.iconeSelectionnee,
        onPressed: () => onChange(critere),
      );
    }

    return _BarreDefilante(
      children: mode == ModeJeu.rams
          ? [
              bouton(langue.victoires, CritereTri.victoires, Icons.emoji_events),
              bouton(langue.pointstotal, CritereTri.totalPointsRams, Icons.stars),
              bouton(langue.parties, CritereTri.parties, Icons.sports_esports),
              bouton(langue.defaites, CritereTri.defaites, Icons.close),
              bouton(langue.nuls, CritereTri.nuls, Icons.remove),
              bouton(symbolePomme, CritereTri.totalPommesRams, Icons.tag),
              bouton(
                langue.ratiodevictoire,
                CritereTri.ratioVictoires,
                Icons.percent,
              ),
            ]
          : mode == ModeJeu.pomme
          ? [
              bouton(langue.victoires, CritereTri.victoires, Icons.emoji_events),
              bouton(langue.defaites, CritereTri.defaites, Icons.close),
              bouton(langue.parties, CritereTri.parties, Icons.sports_esports),
              bouton(
                langue.pointstotal,
                CritereTri.totalPointsPomme,
                Icons.stars,
              ),
              bouton(symbolePomme, CritereTri.totalPommes, Icons.tag),
              bouton(context.l10n.pointsnet, CritereTri.totalNet, Icons.calculate),
              bouton(
                langue.ratiodevictoire,
                CritereTri.ratioVictoires,
                Icons.percent,
              ),
              bouton(context.l10n.ratiopommes, CritereTri.ratioPommes, Icons.percent),
            ]
          : [
              bouton(langue.victoires, CritereTri.victoires, Icons.emoji_events),
              bouton(langue.pointstotal, CritereTri.points, Icons.stars),
              bouton(langue.parties, CritereTri.parties, Icons.sports_esports),
              bouton(langue.defaites, CritereTri.defaites, Icons.close),
              bouton(langue.nuls, CritereTri.nuls, Icons.remove),
              bouton(
                "${langue.pts} ${langue.plies}",
                CritereTri.plies,
                Icons.style,
              ),
              bouton(
                "${langue.pts} ${langue.annonces}",
                CritereTri.annonces,
                Icons.campaign,
              ),
              bouton(
                langue.ratiodevictoire,
                CritereTri.ratioVictoires,
                Icons.percent,
              ),
              bouton(langue.ratioplie, CritereTri.ratioplie, Icons.percent),
              bouton(
                langue.ratioannonce,
                CritereTri.ratioannonce,
                Icons.percent,
              ),
            ],
    );
  }
}

/// _BarreTriParties
/// Rôle   : rangée des critères de tri de la vue « Parties » ; un second
///          appui sur le critère choisi inverse l'ordre (flèche affichée).
/// Entrées: [mode] mode de jeu ; [critereActuel] critère choisi ;
///          [ordreCroissant] sens du tri ; [onChange] appelé avec le critère.
class _BarreTriParties extends StatelessWidget {
  final ModeJeu mode;
  final CritereTriPartie critereActuel;
  final bool ordreCroissant;
  final ValueChanged<CritereTriPartie> onChange;

  const _BarreTriParties({
    required this.mode,
    required this.critereActuel,
    required this.ordreCroissant,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;

    Widget bouton(String label, CritereTriPartie critere, IconData icone) {
      return _BoutonTri(
        label: label,
        icone: icone,
        selectionne: critereActuel == critere,
        iconeSelectionnee: ordreCroissant
            ? Icons.arrow_upward
            : Icons.arrow_downward,
        onPressed: () => onChange(critere),
      );
    }

    return _BarreDefilante(
      children: [
        bouton(context.l10n.date, CritereTriPartie.date, Icons.event),
        bouton(langue.pointstotal, CritereTriPartie.points, Icons.stars),
        bouton(context.l10n.objectif, CritereTriPartie.objectif, Icons.flag),
        if (mode == ModeJeu.pomme)
          bouton(context.l10n.ratiopommes, CritereTriPartie.ratioPommes, Icons.percent)
        else if (mode != ModeJeu.rams) ...[
          bouton(langue.ratioplie, CritereTriPartie.ratioPlis, Icons.percent),
          bouton(
            langue.ratioannonce,
            CritereTriPartie.ratioAnnonces,
            Icons.percent,
          ),
        ],
      ],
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
/// Rôle   : ligne « bouton Filtrer (taille réduite et adaptative) + champ de recherche », 
///          suivie des puces des filtres actifs (affichées seulement s'il y en a).
/// Entrées: [libelleFiltre] texte du bouton ; [onFiltrer] clic sur le bouton ;
///          [indiceRecherche] texte d'aide du champ ; [onRecherche] appelé à
///          chaque saisie ; [puces] filtres actifs ; [margeVerticale] marge
///          au-dessus et en dessous.
class _BarreRechercheFiltre extends StatelessWidget {
  final String libelleFiltre;
  final VoidCallback onFiltrer;
  final String indiceRecherche;
  final ValueChanged<String> onRecherche;
  final List<Widget> puces;
  final double margeVerticale;

  const _BarreRechercheFiltre({
    required this.libelleFiltre,
    required this.onFiltrer,
    required this.indiceRecherche,
    required this.onRecherche,
    required this.puces,
    this.margeVerticale = 0,
  });

  @override
  Widget build(BuildContext context) {
    final double largeurEcran = MediaQuery.of(context).size.width;
    // Calcul adaptatif de la taille de police et du padding selon l'écran

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: largeurEcran * 0.03,
        vertical: margeVerticale,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Bouton de filtre réduit et adaptatif
              SizedBox(
                height: 38,
                child: ActionChip(
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  avatar: const Icon(Icons.filter_list, size: 14),
                  label: Text(
                    libelleFiltre,
                    style: AppTypography.body,
                  ),
                  onPressed: onFiltrer,
                ),
              ),
              const SizedBox(width: 8),
              // Recherche par nom (Expanded : largeur bornée)
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: TextField(
                    style: AppTypography.body,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      prefixIcon: const Icon(Icons.search, size: 16),
                      hintText: indiceRecherche,
                      hintStyle: AppTypography.body,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: onRecherche,
                  ),
                ),
              ),
            ],
          ),
          if (puces.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(spacing: 6, runSpacing: 0, children: puces),
              ),
            ),
        ],
      ),
    );
  }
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
      margeVerticale: 6,
      libelleFiltre: actif ? context.l10n.filtresnombre(nbFiltres) : context.l10n.filtrerjoueurs,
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
      libelleFiltre: nbFiltres == 0
          ? context.l10n.filtrerparties
          : context.l10n.filtrerpartiesnombre(nbFiltres),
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
/// Rôle   : petite case de statistique : une valeur colorée au-dessus de
///          son titre.
/// Entrées: [titre] libellé ; [valeur] texte de la valeur ; [couleur] de la
///          valeur.
class _ElementStat extends StatelessWidget {
  final String titre;
  final String valeur;
  final Color couleur;

  const _ElementStat({
    required this.titre,
    required this.valeur,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: AppTypography.subtitle.copyWith(color: couleur),
        ),
        TextePomme(
          titre,
          style: AppTypography.caption.copyWith(color: AppColors.texteSecondaire),
        ),
      ],
    );
  }
}

/// _PanneauStats
/// Rôle   : cadre « Statistiques Globales » : un titre vert puis une rangée
///          de cases de statistiques.
/// Entrées: [elements] les cases à afficher ; [couleurFond] fond optionnel.
class _PanneauStats extends StatelessWidget {
  final List<Widget> elements;

  const _PanneauStats({required this.elements});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        children: [
          Text(
            context.l10n.statistiquesglobales,
            style: AppTypography.bodyStrong.copyWith(color: AppColors.victoire),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: elements,
          ),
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
    titre: symbolePomme,
    valeur: '$pommes',
    couleur: AppColors.statPommes,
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
          couleur: AppColors.statParties,
        ),
        if (rams)
          ..._elementsRams(context, totalPlies, totalPommes)
        else if (pomme) ...[
          _ElementStat(
            titre: context.l10n.points,
            valeur:
                "$totalPointsPomme (${_pourcentage(totalPointsPomme, totalPomme)}%)",
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: symbolePomme,
            valeur: "$totalPommes (${_pourcentage(totalPommes, totalPomme)}%)",
            couleur: AppColors.statPommes,
          ),
        ] else ...[
          _ElementStat(
            titre: context.l10n.totalpts,
            valeur: "$totalJass",
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: context.l10n.plis,
            valeur: "$totalPlies (${_pourcentage(totalPlies, totalJass)}%)",
            couleur: AppColors.statPlis,
          ),
          _ElementStat(
            titre: context.l10n.annonces,
            valeur:
                "$totalAnnonces (${_pourcentage(totalAnnonces, totalJass)}%)",
            couleur: AppColors.statAnnonces,
          ),
          if (totalSpeciaux > 0)
            _ElementStat(
              titre: context.l10n.speciaux,
              valeur:
                  "$totalSpeciaux (${_pourcentage(totalSpeciaux, totalJass)}%)",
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
          couleur: AppColors.statParties,
        ),
        if (mode == ModeJeu.rams)
          ..._elementsRams(context, points, pommes)
        else if (pomme) ...[
          _ElementStat(
            titre: context.l10n.points,
            valeur: '$points (${_pourcentage(points, totalPomme)}%)',
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: symbolePomme,
            valeur: '$pommes (${_pourcentage(pommes, totalPomme)}%)',
            couleur: AppColors.statPommes,
          ),
        ] else ...[
          _ElementStat(
            titre: context.l10n.totalpts,
            valeur: '$points',
            couleur: AppColors.statPoints,
          ),
          _ElementStat(
            titre: context.l10n.plis,
            valeur: '${plis.toInt()} (${_pourcentage(plis, totalJass)}%)',
            couleur: AppColors.statPlis,
          ),
          _ElementStat(
            titre: context.l10n.annonces,
            valeur:
                '${annonces.toInt()} (${_pourcentage(annonces, totalJass)}%)',
            couleur: AppColors.statAnnonces,
          ),
          if (speciaux > 0)
            _ElementStat(
              titre: context.l10n.speciaux,
              valeur:
                  '${speciaux.toInt()} (${_pourcentage(speciaux, totalJass)}%)',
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

  const _CarteJoueur({
    required this.joueur,
    required this.rang,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final langue = AppLocalizations.of(context)!;
    final Size ecran = MediaQuery.of(context).size;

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
      margin: EdgeInsets.symmetric(vertical: ecran.height * 0.008),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        // Annule le padding interne de surbrillance de ListTile
        data: Theme.of(context).copyWith(dividerColor: AppColors.transparent),
        child: ExpansionTile(
          childrenPadding: EdgeInsets.zero,
          tilePadding: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
          shape: const Border(),
          trailing: const SizedBox.shrink(),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _nomAffiche(joueur),
                      style: AppTypography.title,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _BadgeRang(
                    place: rang + 1,
                    rayon: ecran.width * 0.04,
                    couleurFond: couleurFondRang,
                    couleurTexte: rang < 3
                        ? AppColors.surAccent
                        : AppColors.rangAutreTexte,
                  ),
                ],
              ),
              SizedBox(height: ecran.height * 0.01),
              // Rangée de statistiques adaptative
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ElementStat(
                    titre: langue.parties,
                    valeur: "$parties",
                    couleur: AppColors.statNeutre,
                  ),
                  _ElementStat(
                    titre: langue.victoires,
                    valeur: "$victoires",
                    couleur: AppColors.victoire,
                  ),
                  _ElementStat(
                    titre: langue.nuls,
                    valeur: "$nuls",
                    couleur: AppColors.nul,
                  ),
                  _ElementStat(
                    titre: langue.defaites,
                    valeur: "$defaites",
                    couleur: AppColors.defaite,
                  ),
                  _ElementStat(
                    titre: langue.ratiodevictoire,
                    valeur: "${ratioVictoires.toStringAsFixed(1)}%",
                    couleur: AppColors.statPoints,
                  ),
                ],
              ),
            ],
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
              (symbolePomme, parties.fold(0, (s, p) => s + p.pommes)),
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
        style: AppTypography.captionStrong.copyWith(fontWeight: entete ? FontWeight.bold : null),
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
                _CelluleTableau(" ${context.l10n.pourcentfrequence}", entete: true),
                _CelluleTableau(" % ${context.l10n.pts}", entete: true),
                _CelluleTableau(" ${context.l10n.total} ${langue.pts}", entete: true),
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

  const _CartePartieStat({
    required this.partie,
    required this.index,
    required this.modePomme,
    this.modeRams = false,
    this.titre,
  });

  @override
  Widget build(BuildContext context) {
    final int totalPts = partie.pointsPlies + partie.pointsAnnonces;
    final double propPlis = totalPts > 0
        ? (partie.pointsPlies / totalPts) * 100
        : 0.0;
    final double propAnnonces = totalPts > 0
        ? (partie.pointsAnnonces / totalPts) * 100
        : 0.0;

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
      (cle: Annonces.troisCartes, nom: context.l10n.courttroiscartes, nb: partie.troisCartes, val: 20),
      (cle: Annonces.cinquante, nom: '50 ${context.l10n.pts}', nb: partie.cinquante, val: 50),
      (cle: Annonces.cent, nom: '100 ${context.l10n.pts}', nb: partie.cent, val: 100),
      (cle: Annonces.centAs, nom: context.l10n.courtcentas, nb: partie.centLesAs, val: 100),
      (cle: Annonces.centRois, nom: context.l10n.courtcentrois, nb: partie.centLesRois, val: 100),
      (cle: Annonces.centDames, nom: context.l10n.courtcentdames, nb: partie.centLesDames, val: 100),
      (cle: Annonces.centDix, nom: context.l10n.courtcentdix, nb: partie.centLesDix, val: 100),
      (cle: Annonces.centCinquanteNells, nom: context.l10n.courtnells, nb: partie.centCinquanteLesNells, val: 150),
      (cle: Annonces.deuxCentsBuurs, nom: context.l10n.courtbuurs, nb: partie.deuxCentsLesBuugs, val: 200),
      (cle: Annonces.stock, nom: context.l10n.annoncestock, nb: partie.stock, val: 20),
    ];
    final List<_LigneDetail> lignesAnnonces = [
      for (final a in annoncesDefs)
        _LigneDetail(nom: a.nom, quantite: a.nb, points: partie.pointsDe(a.cle, a.nb, a.val)),
    ];
    final int totalNombreAnnonces = annoncesDefs.fold(
      0,
      (sum, a) => sum + a.nb,
    );

    return Card(
      surfaceTintColor: AppColors.teinteCarte,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 1,
      child: ExpansionTile(
        title: Text(
          "${titre ?? "Partie ${index + 1}"} - ${partie.resultat.toUpperCase()}",
          style: AppTypography.bodyStrong.copyWith(color: partie.resultat == 'victoire'
                ? AppColors.victoireVive
                : (partie.resultat == 'defaite' ? AppColors.defaite : AppColors.nul)),
        ),
        subtitle: Text(
          context.l10n.identifiantdate(partie.dateInt.toString()),
          style: AppTypography.caption,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (modeRams) ...[
                  for (final (nom, valeur) in [
                    (context.l10n.points, partie.pointsPlies),
                    (context.l10n.plis, partie.nbPlis),
                    (symboleOiseau, partie.oiseaux),
                    (symbolePomme, partie.pommes),
                    (context.l10n.passes, partie.passes),
                    (context.l10n.blindsprises, partie.blinds),
                    (context.l10n.objectif, partie.objectif),
                  ])
                    TextePomme('$nom : $valeur'),
                ] else if (modePomme) ...[
                  Text("${context.l10n.points} : ${partie.pointsPlies}"),
                  TextePomme('$symbolePomme : ${partie.pommes}'),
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
              style: AppTypography.bodyStrong.copyWith(color: gagnante ? AppColors.victoire : null),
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
            detail: context.l10n.pointsetpommes(classes[i].points, classes[i].pommes),
          ),
        const SizedBox(height: 4),
        TextePomme(
          '${context.l10n.objectif} ${partie.objectif} · ${context.l10n.ratiopommes} ${partie.ratioPommes.toStringAsFixed(1)}%',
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
/// Rôle   : carte d'une partie enregistrée : titre, date, bouton supprimer et
///          résumé (podium en Pomme, équipes en Jass / Mise). Dépliée, elle
///          montre le détail de chaque joueur ou équipe.
/// Entrées: [partie] partie enregistrée ; [nomJoueur] nom d'un joueur ;
///          [onSupprimer] appelé sur le bouton supprimer.
class _CartePartieEnregistree extends StatelessWidget {
  final PartieEnregistree partie;
  final _NomJoueurPartie nomJoueur;
  final PartieEnregistree? precedente; // revanche : la partie d'avant
  final VoidCallback onSupprimer;

  const _CartePartieEnregistree({
    required this.partie,
    required this.precedente,
    required this.nomJoueur,
    required this.onSupprimer,
  });

  @override
  Widget build(BuildContext context) {
    final bool pomme = partie.mode == 'pomme';
    final bool rams = partie.mode == 'rams';
    final String titre = _titrePartie(context.l10n, partie);
    final classes = partie.joueursPommeClasses;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.transparent),
        child: ExpansionTile(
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
              Text(
                _formatDate(partie.date),
                style: AppTypography.caption,
              ),
              IconButton(
                tooltip: context.l10n.supprimerlapartie,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.only(left: 6),
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.delete, color: AppColors.danger, size: 22),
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
                _InfosPartie(partie: partie, precedente: precedente),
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
                  ),
                  _CartePartieStat(
                    partie: partie.statPourEquipe(2),
                    index: 1,
                    modePomme: false,
                    titre: context.l10n.equipe2,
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
        RetourHaptique.vibrer();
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
    final jouees = {for (final p in widget.parties) Variante.parNom(p.variante)};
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
                titre: context.l10n.partieschoisiestitre(_partiesChoisies.length),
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
                      sousTitre: '${_formatDate(p.date)} · ${p.pointsTotaux} ${context.l10n.pts}',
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
                    style: AppTypography.caption.copyWith(fontStyle: FontStyle.italic),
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
        context.l10n.supprimerpartiemessage(_titrePartie(context.l10n, partie), _formatDate(partie.date)),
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