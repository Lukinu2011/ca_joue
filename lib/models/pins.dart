/// ============================================================================
/// pins.dart — Catalogue des pins (récompenses des joueurs).
///
/// Contenu principal :
///  - NiveauPin : bois à diamant, un par palier.
///  - Pin : dessin du centre, paliers, jeux concernés.
///  - Pin.niveau() / prochainPalier() : selon la valeur atteinte.
///  - pinsDisponibles : ORDRE et paliers de tous les pins.
///  - PinObtenu : un pin gagné, avec son niveau.
///
/// Pour ajouter un pin : une ligne dans pinsDisponibles, sa valeur dans
/// calcul_pins.dart, ses textes dans textes_pins.dart et les .arb.
/// ============================================================================
library;

import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Un par palier, du plus facile au plus difficile.
enum NiveauPin { bois, alu, bronze, argent, or, silicium, rubis, diamant }

enum GroupePin { general, jass, mise, pomme, rams, secret }

class Pin {
  /// Enregistré dans les comptes (pins choisis) : ne jamais le renommer.
  /// Jass et Mise : `<mode>_<cle>`.
  final String id;

  /// Désigne les textes ; la même pour le Jass et la Mise.
  final String cle;
  final GroupePin groupe;

  /// Jeux où le pin s'affiche en partie ; vide : tous.
  final Set<String> modes;

  /// Centre : une icône ou un texte court.
  final FaIconData? icone;
  final String? texte;

  /// Huit paliers, ou un seul pour un pin sans niveau.
  final List<int> paliers;

  /// Dessin et nom changent quand les pommes sont des patates.
  final bool pomme;

  const Pin(
    this.cle,
    this.groupe,
    this.icone,
    this.paliers, {
    this.texte,
    this.modes = const {},
    this.pomme = false,
    String? id,
  }) : id = id ?? cle;

  bool get secret => groupe == GroupePin.secret;
  bool get sansNiveau => paliers.length == 1;

  /// null : tous les pins (hors partie).
  bool visibleEn(String? mode) =>
      mode == null || modes.isEmpty || modes.contains(mode);

  bool obtenu(int valeur) => valeur >= paliers.first;

  /// null : pas encore obtenu, ou pin sans niveau.
  NiveauPin? niveau(int valeur) => sansNiveau || !obtenu(valeur)
      ? null
      : NiveauPin.values[paliers.lastIndexWhere((p) => valeur >= p)];

  /// null : dernier palier atteint.
  int? prochainPalier(int valeur) =>
      paliers.where((p) => valeur < p).firstOrNull;
}

/// Un pin gagné ; [niveau] est null pour un pin sans niveau.
typedef PinObtenu = ({Pin pin, NiveauPin? niveau});

const _victoires = [1, 5, 12, 25, 50, 100, 200, 350];
const _exploits = [1, 2, 4, 8, 15, 25, 45, 80];
const _rares = [1, 2, 3, 5, 8, 12, 18, 25];

List<Pin> _general() => const [
  Pin('habitue', GroupePin.general, FontAwesomeIcons.dice, [
    3, 10, 25, 50, 100, 250, 500, 1000, //
  ]),
  Pin('vainqueur', GroupePin.general, FontAwesomeIcons.trophy, [
    1, 5, 15, 30, 60, 150, 300, 600, //
  ]),
  Pin('enfeu', GroupePin.general, FontAwesomeIcons.fire, [
    2, 3, 4, 5, 6, 8, 11, 15, //
  ]),
  Pin('fidele', GroupePin.general, FontAwesomeIcons.solidCalendarDays, [
    2, 7, 15, 30, 60, 100, 200, 300, //
  ]),
  Pin('compagnie', GroupePin.general, FontAwesomeIcons.users, [
    2, 4, 6, 8, 10, 13, 16, 20, //
  ]),
  Pin('toucheatout', GroupePin.general, FontAwesomeIcons.shapes, [
    1, 3, 6, 12, 20, 35, 60, 100, //
  ]),
  Pin('bienvenue', GroupePin.general, FontAwesomeIcons.doorOpen, [1]),
  Pin('grandchelem', GroupePin.general, FontAwesomeIcons.solidStar, [4]),
  Pin('marathon', GroupePin.general, FontAwesomeIcons.personRunning, [5]),
  Pin('bonneannee', GroupePin.general, FontAwesomeIcons.champagneGlasses, [1]),
  Pin('explorateur', GroupePin.general, FontAwesomeIcons.solidCompass, [5]),
];

/// Pins du Jass ou de la Mise : communs dans leur principe, comptés à part.
List<Pin> _equipes(String mode) {
  Pin pin(
    String cle,
    FaIconData? icone,
    List<int> paliers, {
    String? texte,
  }) => Pin(
    cle,
    mode == 'jass' ? GroupePin.jass : GroupePin.mise,
    icone,
    paliers,
    texte: texte,
    modes: {mode},
    id: '${mode}_$cle',
  );
  return [
    if (mode == 'jass') ...[
      pin('roijass', FontAwesomeIcons.crown, _victoires),
      pin('maitreatout', FontAwesomeIcons.solidHandPointer, const [
        5, 20, 60, 150, 300, 600, 1200, 2000, //
      ]),
      pin('ecrasant', FontAwesomeIcons.hammer, _exploits),
    ] else ...[
      pin('paroletenue', FontAwesomeIcons.solidHandshake, _victoires),
      pin('grossemise', FontAwesomeIcons.sackDollar, _exploits),
      pin('surenchere', FontAwesomeIcons.arrowUpRightDots, _exploits),
      pin('seulcontretous', FontAwesomeIcons.userShield, _exploits),
    ],
    pin('moulin', FontAwesomeIcons.coins, const [
      1000, 5000, 12000, 25000, 50000, 100000, 200000, 400000, //
    ]),
    pin('grandegueule', FontAwesomeIcons.bullhorn, const [
      100, 500, 1200, 3000, 6000, 12000, 25000, 50000, //
    ]),
    pin('ramasseur', FontAwesomeIcons.layerGroup, const [
      800, 4000, 10000, 20000, 40000, 80000, 160000, 320000, //
    ]),
    pin('buurs', null, _rares, texte: '200'),
    pin('nells', null, _rares, texte: '150'),
    pin('carre', null, const [1, 3, 6, 12, 20, 35, 60, 100], texte: '100'),
    pin('bellesuite', FontAwesomeIcons.arrowUp19, const [
      3, 10, 25, 60, 120, 250, 500, 1000, //
    ]),
    pin('stock', FontAwesomeIcons.solidHeart, const [
      1, 5, 15, 30, 60, 120, 250, 500, //
    ]),
    pin('match', FontAwesomeIcons.broom, const [
      1, 4, 8, 15, 30, 60, 120, 200, //
    ]),
    pin('arebours', FontAwesomeIcons.rotateLeft, const [
      1, 2, 4, 8, 13, 20, 30, 50, //
    ]),
    pin('beauparleur', FontAwesomeIcons.solidCommentDots, const [
      10, 15, 20, 25, 30, 40, 50, 60, //
    ]),
    pin('sansunmot', FontAwesomeIcons.commentSlash, _exploits),
    pin('duo', FontAwesomeIcons.userGroup, const [2, 3, 4, 5, 6, 8, 10, 12]),
    pin('jackpot', FontAwesomeIcons.solidGem, const [1, 2, 3, 4, 5, 6, 8, 10]),
    pin('collection', FontAwesomeIcons.solidClone, const [6]),
    pin('remontada', FontAwesomeIcons.arrowTrendUp, const [1]),
    if (mode == 'jass')
      pin('arcenciel', FontAwesomeIcons.palette, const [4])
    else
      pin('goliath', FontAwesomeIcons.mountain, const [1]),
  ];
}

List<Pin> _pomme() => const [
  Pin(
    'roiverger',
    GroupePin.pomme,
    FontAwesomeIcons.tree,
    _victoires,
    modes: {'pomme'},
    pomme: true,
  ),
  Pin(
    'croqueur',
    GroupePin.pomme,
    FontAwesomeIcons.utensils,
    [5, 25, 75, 175, 400, 800, 1500, 2500],
    modes: {'pomme'},
    pomme: true,
  ),
  Pin(
    'cueilleur',
    GroupePin.pomme,
    FontAwesomeIcons.appleWhole,
    [3, 10, 25, 60, 120, 250, 500, 1000],
    modes: {'pomme'},
    pomme: true,
  ),
  Pin(
    'sanspepin',
    GroupePin.pomme,
    FontAwesomeIcons.seedling,
    _exploits,
    modes: {'pomme'},
    pomme: true,
  ),
  Pin(
    'seulverger',
    GroupePin.pomme,
    FontAwesomeIcons.solidSun,
    [1],
    modes: {'pomme'},
    pomme: true,
  ),
];

List<Pin> _rams() {
  Pin pin(String cle, FaIconData icone, List<int> paliers) =>
      Pin(cle, GroupePin.rams, icone, paliers, modes: const {'rams'});
  return [
    pin('roirams', FontAwesomeIcons.medal, _victoires),
    pin('chasseur', FontAwesomeIcons.solidHandBackFist, const [
      20, 75, 200, 450, 900, 1800, 3500, 6000, //
    ]),
    pin('oiseleur', FontAwesomeIcons.dove, _exploits),
    pin('temeraire', FontAwesomeIcons.solidEyeSlash, const [
      1, 5, 15, 30, 60, 120, 250, 500, //
    ]),
    pin('oiseauaveugle', FontAwesomeIcons.crow, const [
      1, 2, 4, 7, 11, 17, 25, 40, //
    ]),
    pin('prudent', FontAwesomeIcons.solidHand, const [
      5, 20, 60, 150, 300, 600, 1200, 2000, //
    ]),
    pin('voliere', FontAwesomeIcons.feather, const [3]),
  ];
}

List<Pin> _secrets() => const [
  Pin('noctambule', GroupePin.secret, FontAwesomeIcons.solidMoon, _exploits),
  Pin('premieraout', GroupePin.secret, FontAwesomeIcons.mountainSun, [
    1, 2, 3, 4, 6, 9, 12, 16, //
  ]),
  Pin(
    'photofinish',
    GroupePin.secret,
    FontAwesomeIcons.flagCheckered,
    _rares,
    modes: {'jass', 'mise'},
  ),
  Pin(
    'compote',
    GroupePin.secret,
    FontAwesomeIcons.blender,
    _exploits,
    modes: {'pomme'},
    pomme: true,
  ),
  Pin(
    'souszero',
    GroupePin.secret,
    FontAwesomeIcons.solidSnowflake,
    [1, 2, 4, 8, 13, 20, 30, 50],
    modes: {'rams'},
  ),
  Pin(
    'superjackpot',
    GroupePin.secret,
    FontAwesomeIcons.bolt,
    [1],
    modes: {'jass', 'mise'},
  ),
  Pin(
    'danslespommes',
    GroupePin.secret,
    FontAwesomeIcons.solidFaceDizzy,
    [1],
    modes: {'pomme'},
    pomme: true,
  ),
];

/// ORDRE d'affichage dans la page des pins.
final List<Pin> pinsDisponibles = List.unmodifiable([
  ..._general(),
  ..._equipes('jass'),
  ..._equipes('mise'),
  ..._pomme(),
  ..._rams(),
  ..._secrets(),
]);
