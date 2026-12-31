/// ============================================================================
/// partie_enregistree.dart — Partie complète telle qu'elle est enregistrée.
///
/// Contenu principal :
///  - toMap() / fromMap() : enregistrement (anciens formats acceptés).
///  - objectifBase : réglage de la Mise au moment de la partie.
///  - duree, revancheDe, actionsPomme : heures, partie d'avant, déroulement.
///  - scoreEquipe(), points*Equipe(), nbTours.
///  - scoresRams, statPourJoueurRams() : Ram's.
///  - equipeGagnante, ratio*, joueursPommeClasses.
///  - statPour() / statPourEquipe() / statPourJoueurPomme() : statistiques.
/// ============================================================================
library;

import 'models/action_pomme.dart';
import 'models/affichage_jeu.dart';
import 'models/annonces.dart';
import 'models/chronometre.dart';
import 'models/couleur_carte.dart';
import 'models/lieu.dart';
import 'models/rams.dart';
import 'partie_stat.dart';

/// Une ligne de l'historique d'une partie (pli ou annonce).
/// Équivalent de `EntreePoint` dans les pages de jeu Jass / Mise.
class EntreeHistorique {
  final double ptsEquipe1;
  final double ptsEquipe2;
  final bool estAnnonce; // false = pli
  final bool estSpecial; // points ajoutés à la main (ni pli, ni annonce)
  final String? description;
  final String? atoutPar; // pli : id du joueur qui a fait atout
  final int? atoutEquipe; // son équipe à ce moment (1 ou 2)
  final List<String> chibres; // pli : ids de ceux qui ont passé l'atout
  final String? annoncePar; // annonce : id du joueur, null : pas indiqué
  final int? dernierPli; // pli : équipe qui fait le dernier (1 ou 2)
  final int? heure; // secondes depuis le début de la partie
  final CouleurCarte? couleurAtout; // pli : couleur choisie
  final bool compteDouble; // variante : les points ci-dessus sont déjà × 2

  const EntreeHistorique({
    required this.ptsEquipe1,
    required this.ptsEquipe2,
    required this.estAnnonce,
    this.estSpecial = false,
    this.description,
    this.atoutPar,
    this.atoutEquipe,
    this.chibres = const [],
    this.annoncePar,
    this.dernierPli,
    this.heure,
    this.couleurAtout,
    this.compteDouble = false,
  });

  /// Points notés par les joueurs, avant doublement.
  double brut(int equipe) =>
      (equipe == 1 ? ptsEquipe1 : ptsEquipe2) / (compteDouble ? 2 : 1);

  Map<String, dynamic> toMap() => {
    if (ptsEquipe1 != 0) 'ptsEquipe1': ptsEquipe1,
    if (ptsEquipe2 != 0) 'ptsEquipe2': ptsEquipe2,
    if (estAnnonce) 'estAnnonce': true,
    if (estSpecial) 'estSpecial': true,
    'description': ?description,
    if (atoutPar != null) 'atoutPar': atoutPar,
    if (atoutEquipe != null) 'atoutEquipe': atoutEquipe,
    if (chibres.isNotEmpty) 'chibres': chibres,
    'annoncePar': ?annoncePar,
    'dernierPli': ?dernierPli,
    'heure': ?heure,
    if (couleurAtout != null) 'couleurAtout': couleurAtout!.name,
    if (compteDouble) 'compteDouble': true,
  };

  /// Match réussi contre l'équipe qui a fait atout.
  bool get matchARebours => estMatchARebours(
    description: description,
    atoutEquipe: atoutEquipe,
    ptsEquipe1: ptsEquipe1,
    ptsEquipe2: ptsEquipe2,
  );

  /// [equipeDe] : équipe d'un joueur, pour les parties où le dernier pli était
  /// noté par joueur.
  factory EntreeHistorique.fromMap(
    Map<dynamic, dynamic> map, {
    int? Function(String id)? equipeDe,
  }) {
    return EntreeHistorique(
      ptsEquipe1: (map['ptsEquipe1'] as num?)?.toDouble() ?? 0.0,
      ptsEquipe2: (map['ptsEquipe2'] as num?)?.toDouble() ?? 0.0,
      estAnnonce: map['estAnnonce'] ?? false,
      estSpecial: map['estSpecial'] ?? false,
      description: map['description'],
      atoutPar: map['atoutPar'],
      atoutEquipe: (map['atoutEquipe'] as num?)?.toInt(),
      chibres: List<String>.from(map['chibres'] ?? const []),
      annoncePar: map['annoncePar'],
      dernierPli: switch (map['dernierPli']) {
        final int equipe => equipe,
        final String id => equipeDe?.call(id),
        _ => null,
      },
      heure: (map['heure'] as num?)?.toInt(),
      couleurAtout: CouleurCarte.depuis(map['couleurAtout']),
      compteDouble: map['compteDouble'] == true,
    );
  }
}

/// Un joueur d'une partie (compte ou invité). Le nom est gardé pour que les
/// invités (joueurs sans compte) restent visibles dans les statistiques.
class JoueurPartie {
  final String id;
  final String nom;

  const JoueurPartie({required this.id, this.nom = ''});

  bool get estInvite => id.startsWith('invite_');

  Map<String, dynamic> toMap() => {'id': id, 'nom': nom};

  factory JoueurPartie.fromMap(Map<dynamic, dynamic> map) => JoueurPartie(
    id: map['id']?.toString() ?? '',
    nom: map['nom']?.toString() ?? '',
  );
}

/// Un joueur d'une partie de Pomme (points + pommes finales).
class JoueurPommePartie {
  final String id;
  final String nom; // nom du joueur / de l'invité (peut être vide)
  final int points;
  final int pommes;
  final int place; // classement final (0 = inconnu)

  const JoueurPommePartie({
    required this.id,
    this.nom = '',
    required this.points,
    required this.pommes,
    this.place = 0,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nom': nom,
    'points': points,
    'pommes': pommes,
    'place': place,
  };

  factory JoueurPommePartie.fromMap(Map<dynamic, dynamic> map) {
    return JoueurPommePartie(
      id: map['id'] ?? '',
      nom: map['nom']?.toString() ?? '',
      points: map['points'] ?? 0,
      pommes: map['pommes'] ?? 0,
      place: map['place'] ?? 0,
    );
  }
}

/// Une partie complète, sauvegardée telle quelle.
/// Les statistiques sont calculées à partir de cet objet (voir [statPour]).
class PartieEnregistree {
  /// 'jass', 'mise', 'pomme' ou 'rams'
  /// (String pour éviter les conflits entre les différents `ModeJeu`)
  final String mode;
  final String id;
  final int dateInt;
  final String nom;
  final int objectif;
  final int objectif2; // Mise : objectif de l'équipe 2 (0 = identique à objectif)
  final int objectifBase; // Mise : réglage au moment de la partie
  final String variante; // voir models/variante.dart
  final bool finManuelle; // partie terminée depuis le menu (gagnant aux points)
  final Chronometre? chrono; // null : partie d'avant les heures
  final String? revancheDe; // id de la partie juste avant
  final Lieu? lieu; // null : position non enregistrée

  // Réglages de la partie, null : non suivi ou inconnu
  final bool? antiHoraire;
  final int? atoutDepart; // place du premier à faire atout (OrdreAtout)
  final bool egaliteObjectif; // Jass, Mise : les deux à l'objectif = égalité
  final bool classementComplet; // Pomme : jouée jusqu'au dernier joueur

  // Jass / Mise
  final List<JoueurPartie> equipe1; // joueurs (comptes et invités)
  final List<JoueurPartie> equipe2;
  final List<EntreeHistorique> historique;

  // Pomme
  final List<JoueurPommePartie> joueursPomme;
  final List<ActionPomme> actionsPomme; // vide : anciennes parties

  // Ram's
  final List<JoueurPartie> joueursRams;
  final List<TourRams> toursRams; // dans l'ordre de joueursRams
  final int penaliteRams;

  /// Valeur d'origine du réglage, supposée pour les anciennes parties.
  static const int _objectifBaseInitial = AffichageJeu.objectifBaseInitial;

  const PartieEnregistree({
    required this.mode,
    required this.id,
    required this.dateInt,
    required this.objectif,
    this.objectif2 = 0,
    this.objectifBase = _objectifBaseInitial,
    this.finManuelle = false,
    this.chrono,
    this.revancheDe,
    this.lieu,
    this.antiHoraire,
    this.atoutDepart,
    this.egaliteObjectif = false,
    this.classementComplet = false,
    this.variante = 'classique',
    this.nom = '',
    this.equipe1 = const [],
    this.equipe2 = const [],
    this.historique = const [],
    this.joueursPomme = const [],
    this.actionsPomme = const [],
    this.joueursRams = const [],
    this.toursRams = const [],
    this.penaliteRams = ScoresRams.penaliteInitiale,
  });

  /// Ids des joueurs de chaque équipe (comptes et invités).
  List<String> get joueursEquipe1 => equipe1.map((j) => j.id).toList();
  List<String> get joueursEquipe2 => equipe2.map((j) => j.id).toList();

  // ================= MAPPAGE =================
  Map<String, dynamic> toMap() => {
    'mode': mode,
    'id': id,
    'dateInt': dateInt,
    'nom': nom,
    'objectif': objectif,
    if (objectif2 != 0) 'objectif2': objectif2,
    if (objectifBase != _objectifBaseInitial) 'objectifBase': objectifBase,
    if (finManuelle) 'finManuelle': true,
    'chrono': ?chrono?.toJson(),
    'revancheDe': ?revancheDe,
    'lieu': ?lieu?.toJson(),
    'antiHoraire': ?antiHoraire,
    'atoutDepart': ?atoutDepart,
    if (egaliteObjectif) 'egaliteObjectif': true,
    if (classementComplet) 'classementComplet': true,
    if (variante != 'classique') 'variante': variante,
    if (mode == 'jass' || mode == 'mise') ...{
      'equipe1': equipe1.map((j) => j.toMap()).toList(),
      'equipe2': equipe2.map((j) => j.toMap()).toList(),
      'historique': historique.map((e) => e.toMap()).toList(),
    },
    if (mode == 'pomme') ...{
      'joueursPomme': joueursPomme.map((j) => j.toMap()).toList(),
      if (actionsPomme.isNotEmpty)
        'actionsPomme': actionsPomme.map((a) => a.toMap()).toList(),
    },
    if (mode == 'rams') ...{
      'joueursRams': joueursRams.map((j) => j.toMap()).toList(),
      'toursRams': toursRams.map((t) => t.toJson()).toList(),
      'penaliteRams': penaliteRams,
    },
  };

  factory PartieEnregistree.fromMap(Map<dynamic, dynamic> map) {
    // Nouveau format : joueurs avec leur nom. Ancien format : seulement des ids.
    List<JoueurPartie> lireEquipe(String cle, String ancienneCle) {
      final nouveau = map[cle];
      if (nouveau is List) {
        return nouveau
            .map((e) => JoueurPartie.fromMap(Map<dynamic, dynamic>.from(e)))
            .toList();
      }
      return List<String>.from(
        map[ancienneCle] ?? const [],
      ).map((id) => JoueurPartie(id: id)).toList();
    }

    final equipe1 = lireEquipe('equipe1', 'joueursEquipe1');
    final equipe2 = lireEquipe('equipe2', 'joueursEquipe2');
    int? equipeDe(String id) => equipe1.any((j) => j.id == id)
        ? 1
        : equipe2.any((j) => j.id == id)
        ? 2
        : null;

    return PartieEnregistree(
      mode: map['mode'] ?? 'jass',
      id: map['id'] ?? '',
      dateInt: map['dateInt'] ?? 0,
      nom: map['nom'] ?? '',
      objectif: map['objectif'] ?? 0,
      objectif2: map['objectif2'] ?? 0,
      objectifBase: map['objectifBase'] ?? _objectifBaseInitial,
      finManuelle: map['finManuelle'] ?? false,
      chrono: Chronometre.fromJson(map['chrono']),
      revancheDe: map['revancheDe']?.toString(),
      lieu: Lieu.fromJson(map['lieu']),
      antiHoraire: map['antiHoraire'],
      atoutDepart: (map['atoutDepart'] as num?)?.toInt(),
      egaliteObjectif: map['egaliteObjectif'] == true,
      classementComplet: map['classementComplet'] == true,
      variante: map['variante'] ?? 'classique',
      equipe1: equipe1,
      equipe2: equipe2,
      historique:
          (map['historique'] as List?)
              ?.map(
                (e) => EntreeHistorique.fromMap(
                  Map<dynamic, dynamic>.from(e),
                  equipeDe: equipeDe,
                ),
              )
              .toList() ??
          [],
      joueursPomme:
          (map['joueursPomme'] as List?)
              ?.map(
                (e) =>
                    JoueurPommePartie.fromMap(Map<dynamic, dynamic>.from(e)),
              )
              .toList() ??
          [],
      actionsPomme: [
        for (final a in (map['actionsPomme'] as List?) ?? const [])
          ActionPomme.fromMap(Map<dynamic, dynamic>.from(a)),
      ],
      joueursRams: [
        for (final j in (map['joueursRams'] as List?) ?? const [])
          JoueurPartie.fromMap(Map<dynamic, dynamic>.from(j)),
      ],
      toursRams: ScoresRams.lireTours(map['toursRams']),
      penaliteRams: map['penaliteRams'] ?? ScoresRams.penaliteInitiale,
    );
  }

  // ================= DÉCOMPOSITION =================

  double _somme(int equipe, {bool? annonce}) {
    return historique
        .where((e) {
          if (annonce == null) return true; // score total (tout compris)
          if (e.estSpecial) return false; // les spéciaux ne sont ni pli ni annonce
          return e.estAnnonce == annonce;
        })
        .fold(0.0, (s, e) => s + (equipe == 1 ? e.ptsEquipe1 : e.ptsEquipe2));
  }

  /// Points « Special » d'une équipe.
  double _sommeSpeciaux(int equipe) {
    return historique
        .where((e) => e.estSpecial)
        .fold(0.0, (s, e) => s + (equipe == 1 ? e.ptsEquipe1 : e.ptsEquipe2));
  }

  /// Les plis seuls, dans l'ordre (un par tour terminé).
  List<EntreeHistorique> get plis =>
      historique.where((e) => !e.estAnnonce && !e.estSpecial).toList();

  /// Nombre de tours : un pli ferme un tour, et des annonces restantes
  /// sans pli comptent pour un tour supplémentaire.
  int get nbTours {
    int tours = 0;
    bool enCours = false;
    for (final e in historique) {
      enCours = true;
      if (!e.estAnnonce && !e.estSpecial) {
        tours++;
        enCours = false;
      }
    }
    return enCours ? tours + 1 : tours;
  }

  int _compter(int equipe, String description) {
    return historique.where((e) {
      if (e.description != description) return false;
      return equipe == 1 ? e.ptsEquipe1 > 0 : e.ptsEquipe2 > 0;
    }).length;
  }

  /// Annonces et matchs comptés double : description → nombre.
  Map<String, int> _doubles(int equipe) {
    final nombres = <String, int>{};
    for (final e in historique) {
      final cle = e.description;
      if (!e.compteDouble || cle == null || e.brut(equipe) <= 0) continue;
      nombres[cle] = (nombres[cle] ?? 0) + 1;
    }
    return nombres;
  }

  // ================= AFFICHAGE / TRI / FILTRES =================

  /// Temps de jeu ; null : partie d'avant les heures.
  Duration? get duree => chrono?.duree;

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(dateInt);

  /// Tous les joueurs de la partie (équipes 1 puis 2, ou joueurs seuls).
  List<JoueurPartie> get tousLesJoueurs => switch (mode) {
    'pomme' =>
      joueursPomme.map((j) => JoueurPartie(id: j.id, nom: j.nom)).toList(),
    'rams' => joueursRams,
    _ => [...equipe1, ...equipe2],
  };

  /// Heure de la fin de chaque tour ; vide si une manque (ancienne partie).
  List<int> get finsDeTour {
    final heures = switch (mode) {
      'pomme' => [
        for (final a in actionsPomme)
          if (a.type == TypeActionPomme.tour) a.heure,
      ],
      'rams' => [for (final t in toursRams) t.heure],
      _ => [for (final e in plis) e.heure],
    };
    return heures.contains(null) ? const [] : heures.nonNulls.toList();
  }

  ScoresRams get scoresRams => ScoresRams(
    tours: toursRams,
    nbJoueurs: joueursRams.length,
    penalite: penaliteRams,
  );

  double scoreEquipe(int equipe) => _somme(equipe);
  double pointsPliesEquipe(int equipe) => _somme(equipe, annonce: false);
  double pointsAnnoncesEquipe(int equipe) => _somme(equipe, annonce: true);
  double pointsSpeciauxEquipe(int equipe) => _sommeSpeciaux(equipe);

  /// 1 ou 2 = équipe gagnante, null = égalité (Jass / Mise).
  int? get equipeGagnante {
    final r = statPourEquipe(1).resultat;
    return r == 'victoire' ? 1 : (r == 'defaite' ? 2 : null);
  }

  /// Plus grand objectif de la partie (Mise : les deux équipes peuvent différer).
  int get objectifMax => objectif2 > objectif ? objectif2 : objectif;

  /// Total de points de la partie (toutes équipes / tous les joueurs).
  int get pointsTotaux => switch (mode) {
    'pomme' => joueursPomme.fold(0, (s, j) => s + j.points),
    'rams' => [
      for (final (i, _) in joueursRams.indexed) scoresRams.score(i),
    ].fold(0, (s, p) => s + p),
    _ => (_somme(1) + _somme(2)).toInt(),
  };

  /// Part des plis dans les points de la partie, en %.
  double get ratioPlis {
    final double plis = pointsPliesEquipe(1) + pointsPliesEquipe(2);
    final double annonces = pointsAnnoncesEquipe(1) + pointsAnnoncesEquipe(2);
    return (plis + annonces) > 0 ? plis / (plis + annonces) * 100 : 0.0;
  }

  /// Part des annonces dans les points de la partie, en %.
  double get ratioAnnonces {
    final double plis = pointsPliesEquipe(1) + pointsPliesEquipe(2);
    final double annonces = pointsAnnoncesEquipe(1) + pointsAnnoncesEquipe(2);
    return (plis + annonces) > 0 ? annonces / (plis + annonces) * 100 : 0.0;
  }

  /// Pomme : part des pommes dans les points, en %.
  double get ratioPommes {
    final int points = joueursPomme.fold(0, (s, j) => s + j.points);
    final int pommes = joueursPomme.fold(0, (s, j) => s + j.pommes);
    return points > 0 ? pommes / points * 100 : 0.0;
  }

  /// Pomme : joueurs dans l'ordre du classement final.
  List<JoueurPommePartie> get joueursPommeClasses {
    final liste = [...joueursPomme];
    liste.sort((a, b) {
      if (a.place > 0 && b.place > 0) return a.place.compareTo(b.place);
      if (a.place > 0) return -1;
      if (b.place > 0) return 1;
      return (b.points - b.pommes).compareTo(a.points - a.pommes);
    });
    return liste;
  }

  /// Décompose la partie en statistique pour un joueur donné.
  /// Retourne null si le joueur n'a pas participé à cette partie.
  PartieStat? statPour(String joueurId) {
    if (mode == 'pomme') {
      final matches = joueursPomme.where((j) => j.id == joueurId);
      if (matches.isEmpty) return null;
      return statPourJoueurPomme(matches.first);
    }
    if (mode == 'rams') {
      final i = joueursRams.indexWhere((j) => j.id == joueurId);
      return i == -1 ? null : statPourJoueurRams(i);
    }

    final int equipe = joueursEquipe1.contains(joueurId)
        ? 1
        : (joueursEquipe2.contains(joueurId) ? 2 : 0);
    if (equipe == 0) return null;
    return statPourEquipe(equipe);
  }

  /// Statistique d'un joueur de Ram's, selon sa position dans [joueursRams].
  PartieStat statPourJoueurRams(int joueur) => PartieStat(
    dateInt: dateInt,
    resultat: scoresRams.resultat(joueur),
    pointsPlies: scoresRams.score(joueur),
    nbPlis: scoresRams.plis(joueur),
    pommes: scoresRams.pommes(joueur),
    passes: scoresRams.passes(joueur),
    blinds: scoresRams.blinds(joueur),
    oiseaux: scoresRams.oiseaux(joueur),
    objectif: objectif,
    nbTours: toursRams.length,
  );

  /// Statistique d'un joueur de Pomme.
  PartieStat statPourJoueurPomme(JoueurPommePartie j) {
    return PartieStat(
      dateInt: dateInt,
      resultat: ((j.points - j.pommes) >= objectif || j.place == 1)
          ? 'victoire'
          : 'defaite',
      pointsPlies: j.points,
      pommes: j.pommes,
      objectif: objectif,
    );
  }

  /// Statistique d'une équipe (Jass / Mise) : 1 ou 2.
  PartieStat statPourEquipe(int equipe) {
    final double score1 = _somme(1);
    final double score2 = _somme(2);
    final double monScore = equipe == 1 ? score1 : score2;
    final double scoreAdverse = equipe == 1 ? score2 : score1;

    // Mise : chaque équipe a son objectif, le vainqueur est celui qui le
    // dépasse le plus (et non celui qui a le plus de points bruts).
    final double obj1 = objectif.toDouble();
    final double obj2 = (objectif2 > 0 ? objectif2 : objectif).toDouble();
    // Mise terminée normalement : on compare le dépassement de l'objectif
    final bool parObjectif = mode == 'mise' && !finManuelle;
    final double monResultat = parObjectif
        ? monScore - (equipe == 1 ? obj1 : obj2)
        : monScore;
    final double resultatAdverse = parObjectif
        ? scoreAdverse - (equipe == 1 ? obj2 : obj1)
        : scoreAdverse;

    final String resultat = monResultat > resultatAdverse
        ? 'victoire'
        : (monResultat < resultatAdverse ? 'defaite' : 'nul');

    return PartieStat(
      dateInt: dateInt,
      resultat: resultat,
      pointsPlies: _somme(equipe, annonce: false).toInt(),
      pointsAnnonces: _somme(equipe, annonce: true).toInt(),
      pointsSpeciaux: _sommeSpeciaux(equipe).toInt(),
      objectif: (mode == 'mise' && equipe == 2 && objectif2 > 0)
          ? objectif2
          : objectif,
      equipe: equipe.toString(),
      nbTours: nbTours,
      troisCartes: _compter(equipe, 'Trois cartes'),
      cinquante: _compter(equipe, 'Cinquante'),
      cent: _compter(equipe, 'Cent'),
      centLesAs: _compter(equipe, 'Cent les AS'),
      centLesRois: _compter(equipe, 'Cent les Rois'),
      centLesDames: _compter(equipe, 'Cent les Dames'),
      deuxCentsLesBuugs: _compter(equipe, 'Deux cents les Buurs'),
      centLesDix: _compter(equipe, 'Cent les dix'),
      centCinquanteLesNells: _compter(equipe, 'Cent cinquante les Nells'),
      stock: _compter(equipe, 'Stöck'),
      match: _compter(equipe, 'Match'),
      doubles: _doubles(equipe),
    );
  }
}