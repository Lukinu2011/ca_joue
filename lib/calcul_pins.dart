/// ============================================================================
/// calcul_pins.dart — Pins des joueurs, calculés à partir des parties.
///
/// Contenu principal :
///  - CalculPins.valeurs() : avancée d'un joueur pour chaque pin.
///  - CalculPins.obtenus() / affiches() : pins gagnés ; ceux à côté du nom.
///  - CalculPins.suivreEnregistrement() : retient les pins gagnés par une partie.
///  - CalculPins.prendreNouveaux() : à annoncer à l'accueil.
///  - _Suivi : compteurs d'un joueur, partie après partie.
///
/// Rien n'est enregistré : le résultat reste en mémoire. Une partie de plus est
/// ajoutée aux compteurs ; tout est relu seulement après une suppression.
/// Réglage désactivé : rien à côté des noms, mais la page des pins marche.
/// ============================================================================
library;

import 'dart:math';

import 'gestionnaire_comptes.dart';
import 'models/action_pomme.dart';
import 'models/affichage_jeu.dart';
import 'models/annonces.dart';
import 'models/couleur_carte.dart';
import 'models/lieu.dart';
import 'models/pins.dart';
import 'models/rams.dart';
import 'partie_enregistree.dart';
import 'partie_stat.dart';

/// Résultat d'un joueur, et ses séries depuis la première partie d'une suite de
/// revanches.
typedef _Resultat = ({String resultat, int victoires, int defaites});

/// [rang] : nombre de revanches de suite dans la même soirée.
typedef _Bilan = ({Map<String, _Resultat> joueurs, int rang, int date});

/// Un pin gagné (ou un niveau de plus) pendant une partie.
typedef NouveauPin = ({String idJoueur, String nom, PinObtenu obtenu});

abstract final class CalculPins {
  static Map<String, _Suivi> _suivis = {};
  static Map<String, Map<String, int>>? _valeurs;
  static int _revision = -1;
  static int _derniereDate = 0;

  /// Partie → joueur → résultat : la revanche dépend de la partie d'avant.
  static final Map<String, _Bilan> _resultats = {};

  /// Pins déjà choisis pour un nom : évite de les trier à chaque affichage.
  static final Map<
    (String, String?, int),
    ({List<PinObtenu> pins, int reste})
  >
  _affiches = {};
  static int _revisionComptes = -1;

  static final Map<(String, String), NouveauPin> _nouveaux = {};

  static bool _estInvite(String id) => id.isEmpty || id.startsWith('invite');

  static Map<String, Map<String, int>> get _toutes {
    if (_valeurs == null || _revision != GestionComptes.revisionParties) {
      _valeurs = _calculer();
      _revision = GestionComptes.revisionParties;
      _affiches.clear();
    }
    return _valeurs!;
  }

  static Map<String, Map<String, int>> _calculer() {
    _suivis = {};
    _resultats.clear();
    final evenements = <({int date, void Function() ajouter})>[];
    // Statistiques d'avant les parties complètes, gardées dans les comptes
    for (final c in GestionComptes.recupererTousLesComptes()) {
      for (final (mode, stats) in [
        ('jass', c.partiesJass),
        ('mise', c.partiesMise),
        ('pomme', c.partiesPomme),
      ]) {
        for (final s in stats) {
          evenements.add((
            date: s.dateInt,
            ajouter: () => _suivi(c.id).ajouterStat(mode, s),
          ));
        }
      }
    }
    for (final p in GestionComptes.recupererToutesLesParties()) {
      evenements.add((date: p.dateInt, ajouter: () => _ajouterPartie(p)));
    }
    // Dans l'ordre des dates, pour les séries
    evenements.sort((a, b) => a.date.compareTo(b.date));
    for (final e in evenements) {
      e.ajouter();
    }
    _derniereDate = evenements.isEmpty ? 0 : evenements.last.date;
    return {for (final s in _suivis.values) s.id: s.valeurs()};
  }

  static _Suivi _suivi(String id) => _suivis.putIfAbsent(id, () => _Suivi(id));

  /// Compte la partie pour tous ses joueurs ; retourne leurs ids.
  static Set<String> _ajouterPartie(PartieEnregistree p) {
    final ids = {
      for (final j in p.tousLesJoueurs)
        if (!_estInvite(j.id)) j.id,
    };
    final commun = _DetailPartie(p, _resultats[p.revancheDe], {
      for (final id in ids)
        if (!_suivi(id).aJoue) id,
    });
    _resultats[p.id] = (
      joueurs: {for (final id in ids) id: _suivi(id).ajouterPartie(commun)},
      rang: commun.rang,
      date: p.dateInt,
    );
    return ids;
  }

  /// Partie qui vient d'être enregistrée : sans relire les autres.
  static void _completer(PartieEnregistree p) {
    final valeurs = _valeurs;
    if (valeurs == null ||
        _revision != GestionComptes.revisionParties - 1 ||
        p.dateInt < _derniereDate ||
        _resultats.containsKey(p.id)) {
      return; // tout sera recalculé
    }
    for (final id in _ajouterPartie(p)) {
      valeurs[id] = _suivis[id]!.valeurs();
    }
    _derniereDate = p.dateInt;
    _revision = GestionComptes.revisionParties;
    _affiches.clear();
  }

  /// Avancée du joueur : id du pin → valeur (absente : 0).
  static Map<String, int> valeurs(String idJoueur) =>
      _toutes[idJoueur] ?? const {};

  static List<PinObtenu> _gagnes(Map<String, int> valeurs) => [
    for (final pin in pinsDisponibles)
      if (valeurs[pin.id] case final v? when pin.obtenu(v))
        (pin: pin, niveau: pin.niveau(v)),
  ];

  /// Pins gagnés ; [mode] : seulement ceux du jeu et les généraux.
  static List<PinObtenu> obtenus(String idJoueur, {String? mode}) => [
    for (final o in _gagnes(valeurs(idJoueur)))
      if (o.pin.visibleEn(mode)) o,
  ];

  /// Un pin sans niveau vaut un pin à niveaux aussi difficile.
  static int _rang(PinObtenu o) =>
      (o.niveau ??
              switch (o.pin.rarete) {
                RaretePin.commun => NiveauPin.alu,
                RaretePin.epique => NiveauPin.silicium,
                RaretePin.legendaire => NiveauPin.diamant,
                _ => NiveauPin.argent,
              })
          .index;

  /// Pins à côté du nom : ceux choisis par le joueur, puis ses meilleurs.
  static ({List<PinObtenu> pins, int reste}) affiches(
    String idJoueur, {
    String? mode,
    int? maximum,
  }) {
    if (_estInvite(idJoueur) || !AffichageJeu.pins) {
      return (pins: const [], reste: 0);
    }
    _toutes; // à jour avant de lire les choix gardés
    if (_revisionComptes != GestionComptes.revisionComptes) {
      _affiches.clear();
      _revisionComptes = GestionComptes.revisionComptes;
    }
    final nombre = maximum ?? AffichageJeu.nombrePins;
    return _affiches.putIfAbsent(
      (idJoueur, mode, nombre),
      () => _choisir(idJoueur, mode, nombre),
    );
  }

  static ({List<PinObtenu> pins, int reste}) _choisir(
    String idJoueur,
    String? mode,
    int maximum,
  ) {
    final gagnes = obtenus(idJoueur, mode: mode);
    if (gagnes.isEmpty) return (pins: const [], reste: 0);
    final choix = GestionComptes.trouverJoueurParId(idJoueur)?.pinsChoisis;
    int place(PinObtenu o) {
      final i = choix?.indexOf(o.pin.id) ?? -1;
      return i < 0 ? pinsDisponibles.length : i;
    }

    final ordre = [for (final (i, o) in gagnes.indexed) (i, o)]
      ..sort((a, b) {
        for (final ecart in [
          place(a.$2) - place(b.$2),
          _rang(b.$2) - _rang(a.$2),
        ]) {
          if (ecart != 0) return ecart;
        }
        return a.$1 - b.$1; // ordre du catalogue
      });
    final nombre = min(maximum, ordre.length);
    return (
      pins: [for (final (_, o) in ordre.take(nombre)) o],
      reste: ordre.length - nombre,
    );
  }

  // ================= NOUVEAUX PINS =================
  /// Entoure l'enregistrement d'une partie pour voir ce qu'elle rapporte.
  static Future<void> suivreEnregistrement(
    PartieEnregistree partie,
    Future<void> Function() enregistrer,
  ) async {
    if (!AffichageJeu.pins) return enregistrer();
    Map<String, int> niveaux(String id) => {
      for (final o in obtenus(id)) o.pin.id: o.niveau?.index ?? 0,
    };
    final joueurs = {
      for (final j in partie.tousLesJoueurs)
        if (!_estInvite(j.id)) j.id: j.nom,
    };
    final avant = {for (final id in joueurs.keys) id: niveaux(id)};
    await enregistrer();
    _completer(partie);
    for (final MapEntry(key: id, value: nom) in joueurs.entries) {
      for (final o in obtenus(id)) {
        if ((avant[id]![o.pin.id] ?? -1) >= (o.niveau?.index ?? 0)) continue;
        // Deux niveaux pendant les revanches : seulement le dernier
        _nouveaux[(id, o.pin.id)] = (idJoueur: id, nom: nom, obtenu: o);
      }
    }
  }

  /// Pins gagnés depuis le dernier passage à l'accueil ; la liste est vidée.
  static List<NouveauPin> prendreNouveaux() {
    final liste = AffichageJeu.pins ? [..._nouveaux.values] : <NouveauPin>[];
    _nouveaux.clear();
    liste.sort((a, b) => a.idJoueur.compareTo(b.idJoueur));
    return liste;
  }
}

/// Ce qui est commun à tous les joueurs d'une partie, calculé une seule fois.
class _DetailPartie {
  final PartieEnregistree partie;

  /// Revanche : résultat de chaque joueur à la partie d'avant ; null si ce
  /// n'en est pas une, ou si cette partie a été supprimée.
  final _Bilan? avant;

  /// Comptes dont c'est la première partie.
  final Set<String> debutants;
  _DetailPartie(this.partie, this.avant, this.debutants);

  /// Plus de six heures après : ce n'est plus la même soirée.
  late final int rang = partie.revancheDe == null
      ? 0
      : avant == null ||
            partie.dateInt - avant!.date > const Duration(hours: 6).inMilliseconds
      ? 1
      : avant!.rang + 1;

  /// Durée de chaque tour, et s'il contient une absence.
  late final List<({int secondes, bool absence})> durees = () {
    final absences = partie.chrono?.absences ?? const [];
    final resultat = <({int secondes, bool absence})>[];
    var debut = 0;
    for (final fin in partie.finsDeTour) {
      resultat.add((
        secondes: fin - debut,
        absence: absences.any((a) => a.$1 < fin && a.$2 > debut),
      ));
      debut = fin;
    }
    return resultat;
  }();

  /// Objectif à partir duquel une partie compte comme express.
  static const _objectifsExpress = {
    'jass': 1000,
    'mise': 1000,
    'pomme': 7,
    'rams': 21,
  };

  late final bool express =
      !partie.finManuelle &&
      partie.objectifMax >= _objectifsExpress[partie.mode]! &&
      (partie.duree ?? const Duration(days: 1)) < const Duration(minutes: 10);

  late final bool longue =
      (partie.duree ?? Duration.zero) > const Duration(hours: 3);

  late final Map<int, _DetailEquipe> equipes = {
    for (final e in [1, 2]) e: _DetailEquipe(partie, e),
  };

  /// Fois où l'équipe en tête a changé, à la fin d'un tour.
  late final int changementsDeTete = () {
    var ecart = 0.0, nombre = 0;
    int? tete;
    for (final e in partie.historique) {
      ecart += e.ptsEquipe1 - e.ptsEquipe2;
      if (e.estAnnonce || e.estSpecial || ecart == 0) continue;
      final devant = ecart > 0 ? 1 : 2;
      if (tete != null && tete != devant) nombre++;
      tete = devant;
    }
    return nombre;
  }();

  late final Map<int, PartieStat> stats = {
    for (final e in [1, 2]) e: partie.statPourEquipe(e),
  };

  /// Plus gros retard de chaque équipe pendant la partie.
  late final Map<int, double> retards = () {
    var ecart = 0.0; // équipe 1 − équipe 2
    var pire1 = 0.0, pire2 = 0.0;
    for (final e in partie.historique) {
      ecart += e.ptsEquipe1 - e.ptsEquipe2;
      pire1 = max(pire1, -ecart);
      pire2 = max(pire2, ecart);
    }
    return {1: pire1, 2: pire2};
  }();

  /// Équipes qui ont annoncé les Buurs et les Nells dans le même tour.
  late final Set<int> superJackpots = () {
    final resultat = <int>{};
    final tour = <int, Set<String?>>{1: {}, 2: {}};
    void finir() {
      for (final e in [1, 2]) {
        if (tour[e]!.containsAll(const [
          Annonces.deuxCentsBuurs,
          Annonces.centCinquanteNells,
        ])) {
          resultat.add(e);
        }
        tour[e]!.clear();
      }
    }

    for (final e in partie.historique) {
      if (e.estAnnonce) {
        tour[e.ptsEquipe1 > 0 ? 1 : 2]!.add(e.description);
      } else if (!e.estSpecial) {
        finir(); // un pli ferme le tour
      }
    }
    finir();
    return resultat;
  }();

  late final scores = partie.scoresRams;
}

/// Exploits d'une équipe pendant une partie de Jass ou de Mise.
class _DetailEquipe {
  int tourMax = 0; // points d'un tour, annonces comprises
  int annonces = 0;
  int matchsSubis = 0;
  int memeCouleur = 0; // atouts de l'équipe dans sa couleur préférée
  bool deuxMatchsDeSuite = false;
  int annoncesMax = 0; // dans un tour
  int toursPauvres = 0; // plus longue série sous 40 points de plis
  bool tousGagnes = false; // au moins cinq tours

  _DetailEquipe(PartieEnregistree partie, int equipe) {
    double points(EntreeHistorique e, int eq) =>
        eq == 1 ? e.ptsEquipe1 : e.ptsEquipe2;
    final autre = equipe == 1 ? 2 : 1;
    final couleurs = <CouleurCarte, int>{};
    var tour = 0.0;
    var matchAvant = false;
    var annoncesDuTour = 0, pauvres = 0, plis = 0, gagnes = 0;
    for (final e in partie.historique) {
      if (e.estSpecial) continue;
      tour += points(e, equipe);
      tourMax = max(tourMax, tour.toInt());
      if (e.estAnnonce) {
        if (points(e, equipe) > 0) {
          annonces++;
          annoncesMax = max(annoncesMax, ++annoncesDuTour);
        }
        continue;
      }
      tour = 0; // un pli ferme le tour
      annoncesDuTour = 0;
      plis++;
      if (e.brut(equipe) > e.brut(autre)) gagnes++;
      pauvres = e.brut(equipe) < 40 ? pauvres + 1 : 0;
      toursPauvres = max(toursPauvres, pauvres);
      final match = e.description == Annonces.match;
      if (match && points(e, autre) > 0) matchsSubis++;
      final reussi = match && points(e, equipe) > 0;
      if (reussi && matchAvant) deuxMatchsDeSuite = true;
      matchAvant = reussi;
      if (e.atoutEquipe == equipe) {
        if (e.couleurAtout case final c?) {
          memeCouleur = max(memeCouleur, couleurs[c] = (couleurs[c] ?? 0) + 1);
        }
      }
    }
    tousGagnes = plis >= 5 && gagnes == plis;
  }
}

class _Suivi {
  final String id;
  _Suivi(this.id);

  final Map<String, int> _v = {};
  final Set<int> _jours = {};
  final Set<String> _rencontres = {};
  final Set<String> _variantes = {};
  final Set<CouleurCarte> _atouts = {};
  final Map<String, Set<String>> _carres = {'jass': {}, 'mise': {}};
  final Map<String, int> _parties = {}; // par mode
  final Set<String> _gagnes = {}; // modes
  final Map<int, int> _parJour = {};
  final Map<(String, String), int> _duos = {}; // (mode, coéquipier) → série
  int _serie = 0;
  int _defaites = 0; // de suite
  final Map<String, int> _battus = {}; // adversaire → victoires
  final Map<int, int> _victoiresParJour = {};
  final Map<int, Set<String>> _modesParJour = {};
  final Set<int> _mois = {};
  final Set<String> _variantesGagnees = {}; // `<mode>_<variante>`
  DateTime? _premiere, _derniere;
  final Map<int, int> _defaitesParJour = {};
  final Map<String, int> _ensemble = {}; // coéquipier → parties
  final Set<String> _allies = {}; // coéquipiers d'une victoire
  final Map<int, Set<String>> _alliesParJour = {};
  final List<Lieu> _lieux = [];
  int _secondes = 0; // temps de jeu

  bool get aJoue => _v.containsKey('habitue');

  void _plus(String pin, [int n = 1]) => _v[pin] = (_v[pin] ?? 0) + max(0, n);
  void _record(String pin, int n) => _v[pin] = max(_v[pin] ?? 0, n);
  void _si(bool condition, String pin) {
    if (condition) _plus(pin);
  }

  // ================= TOUTES LES PARTIES =================
  /// Suffit aux anciennes statistiques, sans le détail de la partie.
  void ajouterStat(String mode, PartieStat s) {
    final victoire = s.resultat == 'victoire';
    _plus('habitue');
    _plus('bienvenue');
    _parties[mode] = (_parties[mode] ?? 0) + 1;
    _si(victoire, 'vainqueur');
    if (victoire) _gagnes.add(mode);
    _si(s.resultat == 'defaite', 'portemalheur');
    _si(victoire && _defaites >= 3, 'venttourne');
    _defaites = s.resultat == 'defaite' ? _defaites + 1 : 0;
    _serie = victoire ? _serie + 1 : 0;
    _record('enfeu', _serie);
    if (s.dateInt > 0) _ajouterDate(s.dateInt, mode, victoire);
    switch (mode) {
      case 'pomme':
        _ajouterPomme(s, victoire);
      case 'rams':
        _ajouterRams(s, victoire);
      default:
        _ajouterEquipe(mode, s, victoire);
    }
  }

  static int _jour(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  void _ajouterDate(int dateInt, String mode, bool victoire) {
    final d = DateTime.fromMillisecondsSinceEpoch(dateInt);
    final jour = _jour(d);
    _jours.add(jour);
    _record('marathon', _parJour[jour] = (_parJour[jour] ?? 0) + 1);
    _si(d.month == 1 && d.day == 1, 'bonneannee');
    _si(d.month == 8 && d.day == 1, 'premieraout');
    _si(d.hour < 5, 'noctambule');
    _si(d.hour >= 5 && d.hour < 8, 'levetot');
    _si(d.weekday >= DateTime.saturday, 'weekend');
    _si(d.month == 12 && (d.day == 24 || d.day == 25), 'souslesapin');
    _si(d.month == 2 && d.day == 29, 'bissextile');
    _si(d.month == 12 && d.day == 6, 'saintnicolas');
    _si(d.month == 4 && d.day == 1, 'poissonavril');
    _si(jour == _jour(mardiGras(d.year)), 'carnaval');
    // Troisième dimanche : entre le 15 et le 21
    _si(
      d.month == 9 && d.weekday == DateTime.sunday && d.day >= 15 && d.day <= 21,
      'jeunefederal',
    );
    _mois.add(d.month);
    final modes = _modesParJour.putIfAbsent(jour, () => {})..add(mode);
    _record('menucomplet', modes.length);
    if (victoire) {
      _record(
        'tournoi',
        _victoiresParJour[jour] = (_victoiresParJour[jour] ?? 0) + 1,
      );
    }
    if (_derniere case final avant?) {
      _si(_moisEntre(avant, d) >= 6, 'leretour');
    }
    _premiere ??= d;
    _derniere = d;
    _record('ancien', _moisEntre(_premiere!, d));
  }

  /// Quarante-sept jours avant Pâques (calcul grégorien de Meeus).
  static DateTime mardiGras(int annee) {
    final a = annee % 19, b = annee ~/ 100, c = annee % 100;
    final d = (19 * a + b - b ~/ 4 - (b - (b + 8) ~/ 25 + 1) ~/ 3 + 15) % 30;
    final e = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - d - c % 4) % 7;
    final f = d + e - 7 * ((a + 11 * d + 22 * e) ~/ 451) + 114;
    return DateTime(annee, f ~/ 31, f % 31 + 1 - 47);
  }

  /// Mois entiers écoulés.
  static int _moisEntre(DateTime debut, DateTime fin) =>
      (fin.year - debut.year) * 12 +
      fin.month -
      debut.month -
      (fin.day < debut.day ? 1 : 0);

  void _ajouterEquipe(String mode, PartieStat s, bool victoire) {
    _si(victoire, mode == 'jass' ? 'jass_roijass' : 'mise_paroletenue');
    _plus('${mode}_moulin', s.pointsPlies + s.pointsAnnonces);
    _plus('${mode}_grandegueule', s.pointsAnnonces);
    _plus('${mode}_ramasseur', s.pointsPlies);
    _plus('${mode}_buurs', s.deuxCentsLesBuugs);
    _plus('${mode}_nells', s.centCinquanteLesNells);
    _plus(
      '${mode}_carre',
      s.centLesAs + s.centLesRois + s.centLesDames + s.centLesDix,
    );
    _plus('${mode}_bellesuite', s.troisCartes + s.cinquante + s.cent);
    _plus('${mode}_stock', s.stock);
    _plus('${mode}_match', s.match);
    _record('${mode}_toutpuissant', s.match);
    _plus('${mode}_marathonien', s.nbTours);
    _plus('${mode}_quatreas', s.centLesAs);
    _si(s.centLesRois > 0 && s.centLesDames > 0, '${mode}_courroyale');
    _si(
      s.deuxCentsLesBuugs > 0 && s.centCinquanteLesNells > 0,
      '${mode}_jackpot',
    );
    _carres[mode]!.addAll([
      if (s.centLesAs > 0) Annonces.centAs,
      if (s.centLesRois > 0) Annonces.centRois,
      if (s.centLesDames > 0) Annonces.centDames,
      if (s.centLesDix > 0) Annonces.centDix,
      if (s.deuxCentsLesBuugs > 0) Annonces.deuxCentsBuurs,
      if (s.centCinquanteLesNells > 0) Annonces.centCinquanteNells,
    ]);
  }

  void _ajouterPomme(PartieStat s, bool victoire) {
    _si(victoire, 'roiverger');
    _plus('croqueur', s.pointsPlies);
    _plus('cueilleur', s.pommes);
    _si(victoire && s.pommes == 0, 'sanspepin');
    _si(s.pommes >= 5, 'compote');
    _si(victoire && s.pommes >= 3, 'malgretout');
    _si(s.pointsPlies == s.pommes, 'casedepart');
    _si(
      s.objectif > 0 && s.pointsPlies - s.pommes <= -s.objectif,
      'danslespommes',
    );
  }

  void _ajouterRams(PartieStat s, bool victoire) {
    _si(victoire, 'roirams');
    _plus('chasseur', s.nbPlis);
    _plus('oiseleur', s.oiseaux);
    _plus('temeraire', s.blinds);
    _plus('prudent', s.passes);
    _record('voliere', s.oiseaux);
    _si(s.pointsPlies < 0, 'souszero');
    _plus('panierperce', s.pommes);
    _si(victoire && s.pommes == 0, 'sansfaute');
    _si(victoire && s.passes == 0, 'tetebrulee');
    _si(victoire && s.pointsPlies == s.objectif, 'justecompte');
  }

  // ================= PARTIES COMPLÈTES =================
  /// Retourne le résultat du joueur.
  _Resultat ajouterPartie(_DetailPartie d) {
    final p = d.partie;
    final int equipe;
    final PartieStat stat;
    if (p.mode == 'pomme' || p.mode == 'rams') {
      equipe = 0;
      stat = p.statPour(id)!;
    } else {
      equipe = p.joueursEquipe1.contains(id) ? 1 : 2;
      stat = d.stats[equipe]!;
    }
    ajouterStat(p.mode, stat);
    _rencontres.addAll([
      for (final j in p.tousLesJoueurs)
        if (j.id != id && !CalculPins._estInvite(j.id)) j.id,
    ]);
    if (p.variante != 'classique') _variantes.add(p.variante);

    final victoire = stat.resultat == 'victoire';
    final avant = d.avant?.joueurs[id];
    if (victoire && p.variante != 'classique') {
      _variantesGagnees.add('${p.mode}_${p.variante}');
    }
    _si(p.tousLesJoueurs.length >= 6, 'grandetablee');
    _si(p.tousLesJoueurs.any((j) => j.estInvite), 'hoteparfait');
    _si(d.express, 'partieexpress');
    _si(d.longue, 'nuitblanche');
    if (victoire) {
      _si(avant?.resultat == 'victoire', 'championtitre');
      _si(avant?.resultat == 'defaite', 'heurerevanche');
      _si((avant?.defaites ?? 0) >= 2, 'retournement');
      _si(d.express, 'vainqueureclair');
      final battus = switch (equipe) {
        1 => p.equipe2,
        2 => p.equipe1,
        _ => p.tousLesJoueurs,
      };
      for (final autre in {for (final j in battus) j.id}) {
        if (autre == id || CalculPins._estInvite(autre)) continue;
        _record('betenoire', _battus[autre] = (_battus[autre] ?? 0) + 1);
      }
      _si(
        !d.debutants.contains(id) &&
            battus.any((j) => j.id != id && d.debutants.contains(j.id)),
        'bizuteur',
      );
    }
    final victoires = victoire ? (avant?.victoires ?? 0) + 1 : 0;
    final perdue = stat.resultat == 'defaite';
    final defaites = perdue ? (avant?.defaites ?? 0) + 1 : 0;
    _record('jamaisdeux', victoires);
    _record('encoreune', d.rang);
    _si(p.revancheDe != null, 'rancunier');
    if (perdue && p.dateInt > 0) {
      final jour = _jour(p.date);
      _record(
        'mauvaisjour',
        _defaitesParJour[jour] = (_defaitesParJour[jour] ?? 0) + 1,
      );
    }
    _ajouterHeures(d);
    if (p.lieu case final lieu? when !_lieux.any(lieu.memeQue)) {
      _lieux.add(lieu);
    }
    switch (p.mode) {
      case 'pomme':
        final autres = p.joueursPomme.where((j) => j.id != id);
        _si(
          victoire &&
              autres.isNotEmpty &&
              autres.every((j) => j.points - j.pommes <= 0),
          'seulverger',
        );
        _ajouterDetailPomme(p, victoire);
      case 'rams':
        final moi = p.joueursRams.indexWhere((j) => j.id == id);
        _plus('oiseauaveugle', d.scores.oiseauxAveugles(moi));
        _ajouterDetailRams(d.scores, moi);
      default:
        _ajouterDetailEquipe(d, equipe, stat, victoire);
    }
    return (
      resultat: stat.resultat,
      victoires: victoires,
      defaites: defaites,
    );
  }

  void _ajouterHeures(_DetailPartie d) {
    final chrono = d.partie.chrono;
    if (chrono == null) return;
    _secondes += chrono.duree.inSeconds;
    _si(chrono.pauses.isNotEmpty, 'pausefondue');
    final debut = chrono.dateDebut, fin = chrono.dateFin;
    _si(_jour(debut) < _jour(fin), 'feuilleton');
    _si(
      debut.month == 12 &&
          debut.day == 31 &&
          _jour(fin) == _jour(DateTime(debut.year + 1)),
      'reveillon',
    );
    _si(d.durees.any((t) => t.secondes < 30), 'reflexe');
    _si(d.durees.any((t) => t.secondes > 1200 && !t.absence), 'escargot');
  }

  void _ajouterDetailPomme(PartieEnregistree p, bool victoire) {
    final moi = p.joueursPomme.indexWhere((j) => j.id == id);
    final place = p.joueursPomme[moi].place;
    final nombre = p.joueursPomme.length;
    _si(nombre >= 4 && place >= 1 && place <= 3, 'podium');
    _si(nombre >= 2 && place == nombre, 'dernierclasse');

    var net = 0, serie = 0;
    var negatif = false, pointDuTour = false;
    for (final a in p.actionsPomme) {
      switch (a.type) {
        case TypeActionPomme.point:
          serie = a.joueur == moi ? serie + 1 : 0;
          _record('croquelavie', serie);
          if (a.joueur != moi) continue;
          net += a.valeur;
          pointDuTour = true;
        case TypeActionPomme.pomme:
          if (a.joueur != moi) continue;
          net -= a.valeur;
          if (net < 0) negatif = true;
        case TypeActionPomme.tour:
          _si(pointDuTour && (a.blinds?.contains(moi) ?? false), 'aveuglebon');
          pointDuTour = false;
      }
    }
    _si(victoire && negatif, 'remonteeverger');
  }

  void _ajouterDetailRams(ScoresRams scores, int moi) {
    _plus('donneurchanceux', scores.plisPlot(moi));
    _record('poulemouillee', scores.passesDeSuite(moi));
    final blinds = scores.tours.where((t) => t.blind == moi);
    _si(
      blinds.length >= 4 && blinds.every((t) => (t.plis[moi] ?? 0) == 0),
      'blindratee',
    );
  }

  void _ajouterDetailEquipe(
    _DetailPartie d,
    int equipe,
    PartieStat stat,
    bool victoire,
  ) {
    final p = d.partie;
    final mode = p.mode;
    final autre = equipe == 1 ? 2 : 1;
    final normale = !p.finManuelle; // pas arrêtée depuis le menu
    double points(EntreeHistorique e, int eq) =>
        eq == 1 ? e.ptsEquipe1 : e.ptsEquipe2;

    for (final e in p.historique) {
      _si(e.matchARebours && points(e, equipe) > 0, '${mode}_arebours');
      if (e.couleurAtout case final couleur?) {
        _plus('${mode}_atout${couleur.name}');
      }
      _si(e.dernierPli == equipe, '${mode}_dernierpli');
      if (e.annoncePar == id) {
        _plus('${mode}_voixequipe');
        _si(e.description == Annonces.deuxCentsBuurs, '${mode}_buursiecle');
      }
      final gagne = e.brut(equipe) > e.brut(autre);
      if (e.chibres.contains(id)) {
        _plus('${mode}_patatechaude');
        _si(gagne, '${mode}_confianceaveugle');
        _si(e.brut(equipe) < e.brut(autre), 'cadeauempoisonne');
        _si(e.chibres.length >= 2, 'doublechibre');
      }
      _si(
        e.atoutPar == id &&
            e.chibres.isNotEmpty &&
            e.description == Annonces.match &&
            gagne,
        '${mode}_sauveur',
      );
      if (e.atoutPar != id || mode != 'jass') continue;
      _plus('jass_maitreatout');
      _si(gagne, 'jass_mainsure');
      if (e.couleurAtout case final couleur?) _atouts.add(couleur);
    }

    final exploits = d.equipes[equipe]!;
    _record('${mode}_tourdefolie', exploits.tourMax);
    _record('${mode}_fidelecouleur', exploits.memeCouleur);
    _si(exploits.deuxMatchsDeSuite, '${mode}_coupdouble');
    _record('${mode}_festival', exploits.annoncesMax);
    _record('painsec', exploits.toursPauvres);
    _si(victoire && exploits.tousGagnes, '${mode}_metronome');
    final fin = p.historique.lastOrNull;
    _si(
      victoire &&
          normale &&
          fin?.description == Annonces.match &&
          points(fin!, equipe) > 0,
      '${mode}_finale',
    );
    _si(
      normale && p.scoreEquipe(equipe) == stat.objectif,
      'pileobjectif',
    );
    _plus('bredouille', exploits.matchsSubis);
    if (stat.nbTours >= 6) {
      _record(
        '${mode}_pluieannonces',
        exploits.annonces * 100 ~/ stat.nbTours,
      );
    }
    _si(victoire && d.changementsDeTete >= 5, '${mode}_coudeacoude');
    _si(
      stat.resultat == 'defaite' && normale && stat.pointsAnnonces == 0,
      'zeropointe',
    );
    _si(
      mode == 'mise' && normale && p.scoreEquipe(equipe) < stat.objectif,
      'tropgourmand',
    );

    final total = stat.pointsPlies + stat.pointsAnnonces;
    if (normale && total > 0) {
      _record('${mode}_beauparleur', stat.pointsAnnonces * 100 ~/ total);
    }
    _si(
      victoire && normale && stat.pointsAnnonces == 0,
      '${mode}_sansunmot',
    );
    _si(victoire && d.retards[equipe]! >= 300, '${mode}_remontada');
    _si(d.superJackpots.contains(equipe), 'superjackpot');

    final equipiers = equipe == 1 ? p.equipe1 : p.equipe2;
    final adversaires = equipe == 1 ? p.equipe2 : p.equipe1;
    for (final mate in {for (final j in equipiers) j.id}) {
      if (mate == id || CalculPins._estInvite(mate)) continue;
      _record('inseparables', _ensemble[mate] = (_ensemble[mate] ?? 0) + 1);
      final serie = victoire ? (_duos[(mode, mate)] ?? 0) + 1 : 0;
      _duos[(mode, mate)] = serie;
      _record('${mode}_duo', serie);
    }

    // Atout toujours fait par lui quand c'était à son équipe de choisir
    final atouts = p.plis.where((e) => e.atoutEquipe == equipe);
    if (victoire &&
        equipiers.length >= 2 &&
        atouts.every((e) => e.atoutPar == id)) {
      _record('${mode}_toujoursmoi', atouts.length);
    }
    if (victoire && p.dateInt > 0) {
      final allies = _alliesParJour.putIfAbsent(_jour(p.date), () => {});
      _si(adversaires.any((j) => allies.contains(j.id)), 'freresennemis');
      final mates = [
        for (final j in equipiers)
          if (j.id != id && !CalculPins._estInvite(j.id)) j.id,
      ];
      allies.addAll(mates);
      _allies.addAll(mates);
    }

    final monObjectif = stat.objectif;
    final sonObjectif = d.stats[autre]!.objectif;
    final monScore = p.scoreEquipe(equipe), sonScore = p.scoreEquipe(autre);
    // Mise terminée normalement : gagnée sur l'écart avec son objectif
    final ecart = mode == 'mise' && normale
        ? (monScore - monObjectif) - (sonScore - sonObjectif)
        : monScore - sonScore;
    if (stat.resultat == 'defaite') {
      _si(ecart >= -10, 'presque');
      _si(2 * monScore < sonScore, 'noye');
    }
    if (!victoire) return;
    _si(ecart <= 10, 'photofinish');
    if (mode == 'jass') {
      _si(monScore >= 2 * sonScore, 'jass_ecrasant');
      _si(p.variante == 'piqueDouble', 'jass_doublepique');
      _si(equipiers.length == 3, 'jass_trio');
      return;
    }
    _si(equipiers.length < adversaires.length, 'mise_seulcontretous');
    if (!normale) return; // les objectifs n'ont pas compté
    _si(monObjectif > sonObjectif, 'mise_grossemise');
    _si(
      equipiers.length < adversaires.length && 2 * monObjectif <= sonObjectif,
      'mise_gratuit',
    );
    if (monScore >= monObjectif) _record('mise_ambition', monObjectif);
    _si(monObjectif >= 2 * sonObjectif, 'mise_goliath');
    _si(
      equipiers.length > adversaires.length && monObjectif > p.objectifBase,
      'mise_surenchere',
    );
  }

  // ================= RÉSULTAT =================
  int _variantesGagneesEn(String mode) =>
      _variantesGagnees.where((v) => v.startsWith('${mode}_')).length;

  Map<String, int> valeurs() => {
    ..._v,
    'fidele': _jours.length,
    'compagnie': _rencontres.length,
    'toucheatout': [
      for (final m in const ['jass', 'mise', 'pomme', 'rams']) _parties[m] ?? 0,
    ].reduce(min),
    'grandchelem': _gagnes.length,
    'explorateur': _variantes.length,
    'touteannee': _mois.length,
    'centheures': _secondes ~/ 3600,
    'globetrotteur': _lieux.length,
    'tourdetable': _allies.length,
    // Hiver : décembre, janvier et février
    'quatresaisons': {for (final m in _mois) m % 12 ~/ 3}.length,
    'jass_maitrevariantes': _variantesGagneesEn('jass'),
    'vergersauvage': _variantesGagneesEn('pomme'),
    'jass_arcenciel': _atouts.length,
    for (final m in const ['jass', 'mise'])
      '${m}_collection': _carres[m]!.length,
  };
}
