/// ============================================================================
/// courbe_points.dart — Score de chacun au fil d'une partie, pour le graphique.
///
/// Contenu principal :
///  - EvenementPoints : points gagnés ou perdus à un moment.
///  - CourbePoints() : scores cumulés, placés selon l'heure des actions.
///  - parActions : la même courbe, une action par pas au lieu du temps.
///  - CourbePoints.dePartie() : à partir d'une partie enregistrée.
///  - seule() : la courbe d'un seul joueur ou d'une équipe.
///  - tangentes() : courbe lisse qui ne dépasse jamais les vrais scores.
///  - graduations() : valeurs rondes de l'axe.
/// ============================================================================
library;

import 'dart:math';

import '../partie_enregistree.dart';
import 'action_pomme.dart';

/// [gains] : position de la courbe → points (négatifs : perdus).
typedef EvenementPoints = ({Map<int, double> gains, int? heure});

/// Objectif à atteindre ; [nom] seulement s'il n'est pas commun à tous.
typedef ObjectifCourbe = ({String? nom, double valeur});

class CourbePoints {
  final List<String> noms;
  final List<ObjectifCourbe> objectifs;

  /// true : [x] en secondes de jeu ; false : une action par unité (ancienne
  /// partie sans heures, ou [parActions]).
  final bool parHeure;

  /// Croissants, sans répétition ; le premier vaut 0.
  final List<double> x;

  /// Une liste de scores par nom, de la même longueur que [x].
  final List<List<double>> scores;

  final CourbePoints? _parActions;

  const CourbePoints._(
    this.noms,
    this.objectifs,
    this.parHeure,
    this.x,
    this.scores, [
    this._parActions,
  ]);

  /// Les mêmes scores, une action par unité au lieu du temps de jeu.
  CourbePoints get parActions => _parActions ?? this;

  /// [pauses] : absences retirées du temps de jeu.
  factory CourbePoints({
    required List<String> noms,
    required List<EvenementPoints> evenements,
    List<ObjectifCourbe> objectifs = const [],
    Iterable<(int, int)> pauses = const [],
  }) {
    // Tout dans la première seconde : pas de durée à montrer
    final parHeure = evenements.any((e) => (e.heure ?? 0) > 0);
    final actions = _calculer(noms, evenements, objectifs);
    return parHeure
        ? _calculer(noms, evenements, objectifs, pauses, actions)
        : actions;
  }

  /// [actions] : la même courbe par actions ; null : c'est elle.
  static CourbePoints _calculer(
    List<String> noms,
    List<EvenementPoints> evenements,
    List<ObjectifCourbe> objectifs, [
    Iterable<(int, int)> pauses = const [],
    CourbePoints? actions,
  ]) {
    final parHeure = actions != null;
    double temps(int heure) => pauses
        .fold<int>(
          heure,
          (t, p) => heure <= p.$1 ? t : t - (min(heure, p.$2) - p.$1),
        )
        .toDouble();

    final x = [0.0];
    final scores = [for (final _ in noms) <double>[0.0]];
    for (final (i, e) in evenements.indexed) {
      // Sans heure (points de départ) : en même temps que ce qui précède
      final position = !parHeure
          ? i + 1.0
          : e.heure == null
          ? x.last
          : max(x.last, temps(e.heure!));
      final nouveau = position > x.last;
      if (nouveau) x.add(position);
      for (final (s, liste) in scores.indexed) {
        final total = liste.last + (e.gains[s] ?? 0);
        nouveau ? liste.add(total) : liste.last = total;
      }
    }
    return CourbePoints._(noms, objectifs, parHeure, x, scores, actions);
  }

  /// [nomEquipe] et [nomJoueur] : noms affichés.
  factory CourbePoints.dePartie(
    PartieEnregistree p, {
    required String Function(int equipe) nomEquipe,
    required String Function(JoueurPartie joueur) nomJoueur,
  }) {
    final equipes = p.mode != 'pomme' && p.mode != 'rams';
    final separes =
        equipes && p.objectif2 > 0 && p.objectif2 != p.objectif;
    return CourbePoints(
      noms: equipes
          ? [nomEquipe(1), nomEquipe(2)]
          : p.tousLesJoueurs.map(nomJoueur).toList(),
      pauses: p.chrono?.pauses ?? const [],
      objectifs: [
        (nom: separes ? nomEquipe(1) : null, valeur: p.objectif.toDouble()),
        if (separes) (nom: nomEquipe(2), valeur: p.objectif2.toDouble()),
      ],
      evenements: switch (p.mode) {
        'pomme' => evenementsPomme(p.actionsPomme),
        'rams' => [
          for (final t in p.toursRams)
            evenementRams(t.plis, p.penaliteRams, t.heure),
        ],
        _ => [
          for (final e in p.historique)
            (gains: {0: e.ptsEquipe1, 1: e.ptsEquipe2}, heure: e.heure),
        ],
      },
    );
  }

  static List<EvenementPoints> evenementsPomme(List<ActionPomme> actions) => [
    for (final a in actions)
      if (a.joueur case final joueur?)
        (
          gains: {
            joueur: a.type == TypeActionPomme.pomme
                ? -a.valeur.toDouble()
                : a.valeur.toDouble(),
          },
          heure: a.heure,
        ),
  ];

  /// Un tour joué sans pli fait perdre [penalite] points.
  static EvenementPoints evenementRams(
    List<int?> plis,
    int penalite,
    int? heure,
  ) => (
    gains: {
      for (final (j, n) in plis.indexed)
        if (n != null) j: n == 0 ? -penalite.toDouble() : n.toDouble(),
    },
    heure: heure,
  );

  /// Courbe d'un seul joueur ou d'une équipe, avec son objectif.
  CourbePoints seule(int i, {String? nom}) => CourbePoints._(
    [nom ?? noms[i]],
    [
      if (objectifs.isNotEmpty)
        (nom: null, valeur: objectifs[objectifs.length > 1 ? i : 0].valeur),
    ],
    parHeure,
    x,
    [scores[i]],
    _parActions?.seule(i, nom: nom),
  );

  /// Rien à dessiner avant le premier point.
  bool get vide => x.length < 2;

  double get minimum => scores.expand((s) => s).fold(0, min);
  double get maximum => [
    ...scores.expand((s) => s),
    for (final o in objectifs) o.valeur,
  ].fold(1, max);

  /// Position dans [x] la plus proche de [valeur].
  int plusProche(double valeur) {
    var meilleur = 0;
    for (var i = 1; i < x.length; i++) {
      if ((x[i] - valeur).abs() < (x[meilleur] - valeur).abs()) meilleur = i;
    }
    return meilleur;
  }

  /// Pente à chaque point (Fritsch-Carlson) : lisse, mais entre deux points la
  /// courbe reste entre leurs scores.
  static List<double> tangentes(List<double> x, List<double> y) {
    final n = x.length;
    if (n < 2) return List.filled(n, 0);
    final pentes = [
      for (var i = 0; i < n - 1; i++) (y[i + 1] - y[i]) / (x[i + 1] - x[i]),
    ];
    final m = [
      pentes.first,
      for (var i = 1; i < n - 1; i++)
        pentes[i - 1] * pentes[i] <= 0 ? 0.0 : (pentes[i - 1] + pentes[i]) / 2,
      pentes.last,
    ];
    for (var i = 0; i < n - 1; i++) {
      if (pentes[i] == 0) {
        m[i] = m[i + 1] = 0;
        continue;
      }
      final a = m[i] / pentes[i], b = m[i + 1] / pentes[i];
      final longueur = a * a + b * b;
      if (longueur > 9) {
        final t = 3 / sqrt(longueur);
        m[i] = t * a * pentes[i];
        m[i + 1] = t * b * pentes[i];
      }
    }
    return m;
  }

  /// Multiples de 1, 2 ou 5 (× 10, 100…), environ [nombre], zéro compris.
  static List<double> graduations(double min, double max, {int nombre = 4}) {
    final ideal = (max - min) / nombre;
    if (ideal <= 0) return const [0];
    final base = pow(10, (log(ideal) / ln10).floor()).toDouble();
    final pas = [1, 2, 5, 10]
        .map((k) => k * base)
        .firstWhere((p) => p >= ideal)
        .clamp(1, double.infinity)
        .toDouble();
    return [
      for (var k = (min / pas).floor(); k <= (max / pas).ceil(); k++) k * pas,
    ];
  }
}
