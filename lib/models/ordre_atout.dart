/// ============================================================================
/// ordre_atout.dart — Qui doit faire atout (Jass / Mise).
///
/// Contenu principal :
///  - Siege : place d'un joueur (équipe + position dans son équipe).
///  - OrdreAtout.sieges() : tour de table, équipes en alternance.
///  - OrdreAtout.quiFaitAtout() : places concernées ; à la Mise, seulement la
///    plus petite équipe.
///  - OrdreAtout.possible() / nombreInvalide() / equipesAChanger() : nombre de
///    joueurs accepté.
///  - OrdreAtout.pour() / courant() : joueur qui fait atout à un tour donné.
///  - apresChibre() : coéquipier à qui l'atout est passé.
///  - toJson() / fromJson() : sauvegarde dans la partie en cours.
///
/// L'ordre des joueurs vient de l'ordre des deux listes d'équipe ; seuls le
/// siège de départ et le sens sont enregistrés.
/// ============================================================================
library;

typedef Siege = ({int equipe, int index});

class OrdreAtout {
  /// Position, dans [quiFaitAtout], du joueur qui fait atout au premier tour.
  final int depart;
  final bool antiHoraire;

  const OrdreAtout({required this.depart, this.antiHoraire = false});

  /// Places dans le sens horaire : E1, E2, E1, E2… Si une équipe est plus
  /// grande (Mise), ses joueurs en trop se suivent à la fin.
  static List<Siege> sieges(int nb1, int nb2) => [
    for (var i = 0; i < nb1 || i < nb2; i++) ...[
      if (i < nb1) (equipe: 1, index: i),
      if (i < nb2) (equipe: 2, index: i),
    ],
  ];

  /// Joueurs qui font atout chacun leur tour. À la Mise, c'est toujours
  /// l'équipe avec le moins de joueurs ; ailleurs, tout le monde.
  static List<Siege> quiFaitAtout(String mode, int nb1, int nb2) {
    final places = sieges(nb1, nb2);
    if (mode != 'mise' || nb1 == nb2 || nb1 == 0 || nb2 == 0) return places;
    final equipe = nb1 < nb2 ? 1 : 2;
    return places.where((s) => s.equipe == equipe).toList();
  }

  /// Jass : autant de joueurs par équipe. Mise : une équipe a exactement un
  /// joueur de plus que l'autre.
  static bool possible(String mode, int nb1, int nb2) =>
      nb1 + nb2 >= 2 && (nb1 - nb2).abs() == (mode == 'mise' ? 1 : 0);

  /// Plus petite partie normale.
  static int minimum(String mode) => mode == 'mise' ? 3 : 4;

  /// Il manque des joueurs, ou les équipes ne conviennent pas.
  static bool nombreInvalide(String mode, int nb1, int nb2) =>
      nb1 + nb2 < minimum(mode) || !possible(mode, nb1, nb2);

  /// Le total convient : déplacer des joueurs suffit. Jass : nombre pair ;
  /// Mise : nombre impair, puisqu'une équipe a un joueur de plus.
  static bool equipesAChanger(String mode, int nb1, int nb2) =>
      nb1 + nb2 >= 2 &&
      !possible(mode, nb1, nb2) &&
      (nb1 + nb2).isOdd == (mode == 'mise');

  /// Ordre dans lequel [joueur] fait atout après [tours] tours joués.
  factory OrdreAtout.pour(
    Siege joueur, {
    required String mode,
    required int nb1,
    required int nb2,
    required int tours,
    required bool antiHoraire,
  }) {
    final places = quiFaitAtout(mode, nb1, nb2);
    final position = places.indexOf(joueur);
    return OrdreAtout(
      depart:
          (antiHoraire ? position + tours : position - tours) % places.length,
      antiHoraire: antiHoraire,
    );
  }

  /// Joueur qui fait atout après [tours] tours joués.
  Siege courant(String mode, int nb1, int nb2, int tours) {
    final places = quiFaitAtout(mode, nb1, nb2);
    return places[(antiHoraire ? depart - tours : depart + tours) %
        places.length];
  }

  /// [fois] : nombre de chibres ; le choix passe au coéquipier suivant, dans
  /// le sens du jeu. [nb] : joueurs de l'équipe.
  Siege apresChibre(Siege joueur, int nb, int fois) => (
    equipe: joueur.equipe,
    index: (joueur.index + (antiHoraire ? -fois : fois)) % nb,
  );

  Map<String, dynamic> toJson() => {
    'depart': depart,
    if (antiHoraire) 'antiHoraire': true,
  };

  /// `null` pour une sauvegarde d'avant cette fonction.
  static OrdreAtout? fromJson(dynamic json) => json is Map
      ? OrdreAtout(
          depart: (json['depart'] as num?)?.toInt() ?? 0,
          antiHoraire: json['antiHoraire'] == true,
        )
      : null;
}
