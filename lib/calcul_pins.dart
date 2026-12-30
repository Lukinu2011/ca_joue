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
/// Rien n'est enregistré : le résultat reste en mémoire jusqu'à ce qu'une
/// partie soit ajoutée ou supprimée. Réglage désactivé : aucun calcul.
/// ============================================================================
library;

import 'dart:math';

import 'gestionnaire_comptes.dart';
import 'models/affichage_jeu.dart';
import 'models/annonces.dart';
import 'models/couleur_carte.dart';
import 'models/pins.dart';
import 'partie_enregistree.dart';
import 'partie_stat.dart';

/// Un pin gagné (ou un niveau de plus) pendant une partie.
typedef NouveauPin = ({String idJoueur, String nom, PinObtenu obtenu});

abstract final class CalculPins {
  static Map<String, Map<String, int>>? _valeurs;
  static int _revision = -1;
  static final Map<(String, String), NouveauPin> _nouveaux = {};

  static bool _estInvite(String id) => id.isEmpty || id.startsWith('invite');

  static Map<String, Map<String, int>> get _toutes {
    if (_valeurs == null || _revision != GestionComptes.revisionParties) {
      _valeurs = _calculer();
      _revision = GestionComptes.revisionParties;
    }
    return _valeurs!;
  }

  static Map<String, Map<String, int>> _calculer() {
    final suivis = <String, _Suivi>{};
    final evenements = <({int date, void Function() ajouter})>[];
    _Suivi suivi(String id) => suivis.putIfAbsent(id, () => _Suivi(id));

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
            ajouter: () => suivi(c.id).ajouterStat(mode, s),
          ));
        }
      }
    }
    for (final p in GestionComptes.recupererToutesLesParties()) {
      evenements.add((
        date: p.dateInt,
        ajouter: () {
          final commun = _DetailPartie(p);
          for (final id in {for (final j in p.tousLesJoueurs) j.id}) {
            if (!_estInvite(id)) suivi(id).ajouterPartie(commun);
          }
        },
      ));
    }
    // Dans l'ordre des dates, pour les séries
    evenements.sort((a, b) => a.date.compareTo(b.date));
    for (final e in evenements) {
      e.ajouter();
    }
    return {for (final s in suivis.values) s.id: s.valeurs()};
  }

  /// Avancée du joueur : id du pin → valeur (absente : 0).
  static Map<String, int> valeurs(String idJoueur) =>
      AffichageJeu.pins ? _toutes[idJoueur] ?? const {} : const {};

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

  /// Un pin sans niveau vaut un pin en or.
  static int _rang(PinObtenu o) => (o.niveau ?? NiveauPin.or).index;

  /// Pins à côté du nom : ceux choisis par le joueur, puis ses meilleurs.
  static ({List<PinObtenu> pins, int reste}) affiches(
    String idJoueur, {
    String? mode,
    int? maximum,
  }) {
    final gagnes = _estInvite(idJoueur)
        ? const <PinObtenu>[]
        : obtenus(idJoueur, mode: mode);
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
    final nombre = min(maximum ?? AffichageJeu.nombrePins, ordre.length);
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
  _DetailPartie(this.partie);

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
    _serie = victoire ? _serie + 1 : 0;
    _record('enfeu', _serie);
    if (s.dateInt > 0) _ajouterDate(s.dateInt);
    switch (mode) {
      case 'pomme':
        _ajouterPomme(s, victoire);
      case 'rams':
        _ajouterRams(s, victoire);
      default:
        _ajouterEquipe(mode, s, victoire);
    }
  }

  void _ajouterDate(int dateInt) {
    final d = DateTime.fromMillisecondsSinceEpoch(dateInt);
    final jour = d.year * 10000 + d.month * 100 + d.day;
    _jours.add(jour);
    _record('marathon', _parJour[jour] = (_parJour[jour] ?? 0) + 1);
    _si(d.month == 1 && d.day == 1, 'bonneannee');
    _si(d.month == 8 && d.day == 1, 'premieraout');
    _si(d.hour < 5, 'noctambule');
  }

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
  }

  // ================= PARTIES COMPLÈTES =================
  void ajouterPartie(_DetailPartie d) {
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
    switch (p.mode) {
      case 'pomme':
        final autres = p.joueursPomme.where((j) => j.id != id);
        _si(
          victoire &&
              autres.isNotEmpty &&
              autres.every((j) => j.points - j.pommes <= 0),
          'seulverger',
        );
      case 'rams':
        final moi = p.joueursRams.indexWhere((j) => j.id == id);
        _plus('oiseauaveugle', d.scores.oiseauxAveugles(moi));
      default:
        _ajouterDetailEquipe(d, equipe, stat, victoire);
    }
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
      if (e.atoutPar != id || mode != 'jass') continue;
      _plus('jass_maitreatout');
      if (e.couleurAtout case final couleur?) _atouts.add(couleur);
    }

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
      final serie = victoire ? (_duos[(mode, mate)] ?? 0) + 1 : 0;
      _duos[(mode, mate)] = serie;
      _record('${mode}_duo', serie);
    }

    if (!victoire) return;
    final monObjectif = stat.objectif;
    final sonObjectif = d.stats[autre]!.objectif;
    final monScore = p.scoreEquipe(equipe), sonScore = p.scoreEquipe(autre);
    // Mise terminée normalement : gagnée sur l'écart avec son objectif
    final ecart = mode == 'mise' && normale
        ? (monScore - monObjectif) - (sonScore - sonObjectif)
        : monScore - sonScore;
    _si(ecart <= 10, 'photofinish');
    if (mode == 'jass') {
      _si(monScore >= 2 * sonScore, 'jass_ecrasant');
      return;
    }
    _si(equipiers.length < adversaires.length, 'mise_seulcontretous');
    if (!normale) return; // les objectifs n'ont pas compté
    _si(monObjectif > sonObjectif, 'mise_grossemise');
    _si(monObjectif >= 2 * sonObjectif, 'mise_goliath');
    _si(
      equipiers.length > adversaires.length && monObjectif > p.objectifBase,
      'mise_surenchere',
    );
  }

  // ================= RÉSULTAT =================
  Map<String, int> valeurs() => {
    ..._v,
    'fidele': _jours.length,
    'compagnie': _rencontres.length,
    'toucheatout': [
      for (final m in const ['jass', 'mise', 'pomme', 'rams']) _parties[m] ?? 0,
    ].reduce(min),
    'grandchelem': _gagnes.length,
    'explorateur': _variantes.length,
    'jass_arcenciel': _atouts.length,
    for (final m in const ['jass', 'mise'])
      '${m}_collection': _carres[m]!.length,
  };
}
