/// ============================================================================
/// pins.dart — Catalogue des pins (récompenses des joueurs).
///
/// Contenu principal :
///  - NiveauPin : bois à diamant, un par palier.
///  - RaretePin / raretesPins : difficulté des pins sans niveau.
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

import 'couleur_carte.dart';

/// Un par palier, du plus facile au plus difficile.
enum NiveauPin { bois, alu, bronze, argent, or, silicium, rubis, diamant }

/// Pour les pins sans niveau, du plus facile au plus dur.
enum RaretePin { commun, rare, epique, legendaire }

/// Clé de chaque pin sans niveau : à compléter pour un nouveau pin.
const Map<String, RaretePin> raretesPins = {
  // Communs : arrivent vite en jouant
  'bienvenue': RaretePin.commun,
  'championtitre': RaretePin.commun,
  'heurerevanche': RaretePin.commun,
  'arcenciel': RaretePin.commun,
  'podium': RaretePin.commun,
  'aveuglebon': RaretePin.commun,
  'tropgourmand': RaretePin.commun,
  'dernierclasse': RaretePin.commun,
  'reflexe': RaretePin.commun,
  'freresennemis': RaretePin.commun,
  'tourdetable': RaretePin.commun,
  'voixequipe': RaretePin.commun,
  // Rares
  'grandchelem': RaretePin.rare,
  'marathon': RaretePin.rare,
  'bonneannee': RaretePin.rare,
  'explorateur': RaretePin.rare,
  'quatresaisons': RaretePin.rare,
  'menucomplet': RaretePin.rare,
  'partieexpress': RaretePin.rare,
  'goliath': RaretePin.rare,
  'fidelecouleur': RaretePin.rare,
  'seulverger': RaretePin.rare,
  'croquelavie': RaretePin.rare,
  'remonteeverger': RaretePin.rare,
  'sansfaute': RaretePin.rare,
  'tetebrulee': RaretePin.rare,
  'justecompte': RaretePin.rare,
  'souslesapin': RaretePin.rare,
  'poulemouillee': RaretePin.rare,
  'doublechibre': RaretePin.rare,
  'jamaisdeux': RaretePin.rare,
  'retournement': RaretePin.rare,
  'escargot': RaretePin.rare,
  'feuilleton': RaretePin.rare,
  'saintnicolas': RaretePin.rare,
  'carnaval': RaretePin.rare,
  'jeunefederal': RaretePin.rare,
  'poissonavril': RaretePin.rare,
  'mauvaisjour': RaretePin.rare,
  // Épiques
  'touteannee': RaretePin.epique,
  'leretour': RaretePin.epique,
  'remontada': RaretePin.epique,
  'toutpuissant': RaretePin.epique,
  'coupdouble': RaretePin.epique,
  'vergersauvage': RaretePin.epique,
  'voliere': RaretePin.epique,
  'danslespommes': RaretePin.epique,
  'nuitblanche': RaretePin.epique,
  'toujoursmoi': RaretePin.epique,
  'encoreune': RaretePin.epique,
  'painsec': RaretePin.epique,
  'metronome': RaretePin.epique,
  'finale': RaretePin.epique,
  'pileobjectif': RaretePin.epique,
  // Légendaires
  'collection': RaretePin.legendaire,
  'maitrevariantes': RaretePin.legendaire,
  'courroyale': RaretePin.legendaire,
  'superjackpot': RaretePin.legendaire,
  'bissextile': RaretePin.legendaire,
  'reveillon': RaretePin.legendaire,
  'festival': RaretePin.legendaire,
  'buursiecle': RaretePin.legendaire,
};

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

  /// Centre : une icône, un texte court ou une couleur de cartes.
  final FaIconData? icone;
  final String? texte;
  final CouleurCarte? couleur;

  /// Huit paliers, ou un seul pour un pin sans niveau.
  final List<int> paliers;

  /// Valeur enregistrée × 100 : affichée avec des décimales.
  final bool centiemes;

  /// Dessin et nom changent quand les pommes sont des patates.
  final bool pomme;

  const Pin(
    this.cle,
    this.groupe,
    this.icone,
    this.paliers, {
    this.texte,
    this.couleur,
    this.modes = const {},
    this.pomme = false,
    this.centiemes = false,
    String? id,
  }) : id = id ?? cle;

  bool get secret => groupe == GroupePin.secret;
  bool get sansNiveau => paliers.length == 1;

  /// null : pin à niveaux.
  RaretePin? get rarete => sansNiveau ? raretesPins[cle] : null;

  /// null : tous les pins (hors partie).
  bool visibleEn(String? mode) =>
      mode == null || modes.isEmpty || modes.contains(mode);

  /// Valeur à l'écran ; [virgule] : séparateur des décimales.
  String texteValeur(int valeur, {String virgule = ','}) => centiemes
      ? (valeur / 100)
            .toStringAsFixed(2)
            .replaceFirst(RegExp(r'\.?0+$'), '')
            .replaceFirst('.', virgule)
      : '$valeur';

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
const _atouts = [5, 25, 75, 180, 375, 750, 1500, 2500];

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
  Pin('portemalheur', GroupePin.general, FontAwesomeIcons.cloudRain, [
    1, 5, 15, 30, 60, 150, 300, 600, //
  ]),
  Pin('venttourne', GroupePin.general, FontAwesomeIcons.wind, _rares),
  Pin('betenoire', GroupePin.general, FontAwesomeIcons.skull, [
    2, 5, 10, 20, 40, 75, 150, 300, //
  ]),
  Pin('grandetablee', GroupePin.general, FontAwesomeIcons.cheese, [
    1, 3, 8, 15, 30, 60, 120, 200, //
  ]),
  Pin('tournoi', GroupePin.general, FontAwesomeIcons.solidChessKnight, [
    2, 3, 4, 5, 6, 7, 8, 10, //
  ]),
  Pin('weekend', GroupePin.general, FontAwesomeIcons.umbrellaBeach, [
    2, 7, 15, 30, 60, 120, 250, 500, //
  ]),
  Pin('ancien', GroupePin.general, FontAwesomeIcons.solidHourglass, [
    1, 3, 6, 12, 24, 36, 60, 120, //
  ]),
  Pin('hoteparfait', GroupePin.general, FontAwesomeIcons.solidHouse, [
    1, 5, 15, 30, 60, 120, 250, 500, //
  ]),
  Pin('quatresaisons', GroupePin.general, FontAwesomeIcons.leaf, [4]),
  Pin('touteannee', GroupePin.general, FontAwesomeIcons.solidCalendar, [12]),
  Pin('leretour', GroupePin.general, FontAwesomeIcons.personWalkingArrowLoopLeft, [1]),
  Pin('menucomplet', GroupePin.general, FontAwesomeIcons.bellConcierge, [4]),
  Pin('partieexpress', GroupePin.general, FontAwesomeIcons.stopwatch, [1]),
  Pin('championtitre', GroupePin.general, FontAwesomeIcons.award, [1]),
  Pin('heurerevanche', GroupePin.general, FontAwesomeIcons.arrowsRotate, [1]),
  Pin('rancunier', GroupePin.general, FontAwesomeIcons.solidHandBackFist, [
    1, 5, 15, 30, 60, 120, 250, 500, //
  ]),
  Pin('vainqueureclair', GroupePin.general, FontAwesomeIcons.boltLightning, _exploits),
  Pin('pausefondue', GroupePin.general, FontAwesomeIcons.solidCirclePause, _exploits),
  Pin('centheures', GroupePin.general, FontAwesomeIcons.solidClock, [
    1, 5, 15, 30, 60, 100, 200, 400, //
  ]),
  Pin('globetrotteur', GroupePin.general, FontAwesomeIcons.earthEurope, [
    2, 3, 5, 8, 12, 18, 25, 40, //
  ]),
  Pin('inseparables', GroupePin.general, FontAwesomeIcons.link, [
    3, 10, 25, 50, 100, 200, 400, 700, //
  ], modes: {'jass', 'mise'}),
  Pin('jamaisdeux', GroupePin.general, FontAwesomeIcons.diceThree, [3]),
  Pin('encoreune', GroupePin.general, FontAwesomeIcons.repeat, [5]),
  Pin('retournement', GroupePin.general, FontAwesomeIcons.arrowsUpDown, [1]),
  Pin('feuilleton', GroupePin.general, FontAwesomeIcons.tv, [1]),
  Pin(
    'freresennemis',
    GroupePin.general,
    FontAwesomeIcons.peopleArrows,
    [1],
    modes: {'jass', 'mise'},
  ),
  Pin(
    'tourdetable',
    GroupePin.general,
    FontAwesomeIcons.chair,
    [5],
    modes: {'jass', 'mise'},
  ),
];

/// Pins du Jass ou de la Mise : communs dans leur principe, comptés à part.
List<Pin> _equipes(String mode) {
  Pin pin(
    String cle,
    FaIconData? icone,
    List<int> paliers, {
    String? texte,
    CouleurCarte? couleur,
    bool centiemes = false,
  }) => Pin(
    cle,
    mode == 'jass' ? GroupePin.jass : GroupePin.mise,
    icone,
    paliers,
    texte: texte,
    couleur: couleur,
    centiemes: centiemes,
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
    pin('marathonien', FontAwesomeIcons.shoePrints, const [
      20, 100, 300, 750, 1500, 3000, 6000, 10000, //
    ]),
    pin('tourdefolie', FontAwesomeIcons.rocket, const [
      150, 200, 257, 300, 350, 400, 500, 600, //
    ]),
    pin('coudeacoude', FontAwesomeIcons.scaleBalanced, _exploits),
    pin('atoutpique', null, _atouts, couleur: CouleurCarte.pique),
    pin('atoutcoeur', null, _atouts, couleur: CouleurCarte.coeur),
    pin('atouttrefle', null, _atouts, couleur: CouleurCarte.trefle),
    pin('atoutcarreau', null, _atouts, couleur: CouleurCarte.carreau),
    pin('quatreas', null, _rares, texte: 'A'),
    pin('pluieannonces', FontAwesomeIcons.cloudShowersHeavy, const [
      50, 75, 100, 125, 150, 175, 200, 250, //
    ], centiemes: true),
    if (mode == 'jass') ...[
      pin('mainsure', FontAwesomeIcons.solidThumbsUp, const [
        3, 12, 35, 90, 180, 350, 700, 1200, //
      ]),
      pin('doublepique', null, _exploits, texte: '×2'),
      pin('trio', FontAwesomeIcons.peopleGroup, _exploits),
      pin('maitrevariantes', FontAwesomeIcons.wandMagicSparkles, const [8]),
    ] else ...[
      pin('gratuit', FontAwesomeIcons.gift, _rares),
      pin('ambition', FontAwesomeIcons.stairs, const [
        1000, 1250, 1500, 1750, 2000, 2500, 3000, 4000, //
      ]),
    ],
    pin('toutpuissant', FontAwesomeIcons.dumbbell, const [3]),
    pin('coupdouble', FontAwesomeIcons.checkDouble, const [1]),
    pin('fidelecouleur', FontAwesomeIcons.fillDrip, const [5]),
    pin('courroyale', FontAwesomeIcons.solidChessQueen, const [1]),
    pin('patatechaude', FontAwesomeIcons.arrowRightFromBracket, const [
      1, 5, 15, 40, 80, 160, 320, 600, //
    ]),
    pin('confianceaveugle', FontAwesomeIcons.solidHandshakeSimple, const [
      1, 3, 10, 25, 60, 120, 250, 500, //
    ]),
    pin('sauveur', FontAwesomeIcons.solidLifeRing, _rares),
    pin('dernierpli', FontAwesomeIcons.solidFlag, const [
      5, 20, 60, 150, 300, 600, 1200, 2000, //
    ]),
    pin('toujoursmoi', FontAwesomeIcons.solidUser, const [3]),
    pin('festival', FontAwesomeIcons.music, const [4]),
    pin('metronome', FontAwesomeIcons.drum, const [1]),
    pin('finale', FontAwesomeIcons.masksTheater, const [1]),
    pin('voixequipe', FontAwesomeIcons.microphone, const [10]),
    pin('buursiecle', FontAwesomeIcons.solidChessKing, const [1]),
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
  Pin(
    'malgretout',
    GroupePin.pomme,
    FontAwesomeIcons.bandage,
    _rares,
    modes: {'pomme'},
  ),
  Pin(
    'podium',
    GroupePin.pomme,
    FontAwesomeIcons.rankingStar,
    [1],
    modes: {'pomme'},
  ),
  Pin(
    'vergersauvage',
    GroupePin.pomme,
    FontAwesomeIcons.solidLemon,
    [4],
    modes: {'pomme'},
    pomme: true,
  ),
  Pin(
    'croquelavie',
    GroupePin.pomme,
    FontAwesomeIcons.solidFaceGrinStars,
    [3],
    modes: {'pomme'},
  ),
  Pin(
    'remonteeverger',
    GroupePin.pomme,
    FontAwesomeIcons.arrowUpFromGroundWater,
    [1],
    modes: {'pomme'},
    pomme: true,
  ),
  Pin(
    'aveuglebon',
    GroupePin.pomme,
    FontAwesomeIcons.personWalkingWithCane,
    [1],
    modes: {'pomme'},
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
    pin('donneurchanceux', FontAwesomeIcons.clover, const [
      5, 20, 60, 150, 300, 600, 1200, 2000, //
    ]),
    pin('panierperce', FontAwesomeIcons.basketShopping, const [
      3, 10, 25, 60, 120, 250, 500, 1000, //
    ]),
    pin('sansfaute', FontAwesomeIcons.solidCircleCheck, const [1]),
    pin('tetebrulee', FontAwesomeIcons.fireFlameCurved, const [1]),
    pin('justecompte', FontAwesomeIcons.bullseye, const [1]),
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
  Pin('levetot', GroupePin.secret, FontAwesomeIcons.mugSaucer, _exploits),
  Pin('souslesapin', GroupePin.secret, FontAwesomeIcons.sleigh, [1]),
  Pin('bissextile', GroupePin.secret, FontAwesomeIcons.solidCalendarPlus, [1]),
  Pin('nuitblanche', GroupePin.secret, FontAwesomeIcons.solidEye, [1]),
  Pin('bredouille', GroupePin.secret, FontAwesomeIcons.fish, [
    1, 3, 6, 12, 20, 35, 60, 100, //
  ], modes: {'jass', 'mise'}),
  Pin(
    'zeropointe',
    GroupePin.secret,
    FontAwesomeIcons.solidCircleXmark,
    _exploits,
    modes: {'jass', 'mise'},
  ),
  Pin(
    'tropgourmand',
    GroupePin.secret,
    FontAwesomeIcons.burger,
    [1],
    modes: {'mise'},
  ),
  Pin(
    'dernierclasse',
    GroupePin.secret,
    FontAwesomeIcons.graduationCap,
    [1],
    modes: {'pomme'},
  ),
  Pin(
    'casedepart',
    GroupePin.secret,
    FontAwesomeIcons.arrowRotateLeft,
    _rares,
    modes: {'pomme'},
  ),
  Pin('blindratee', GroupePin.secret, FontAwesomeIcons.solidFaceSadTear, [
    1, 2, 3, 4, 5, 6, 8, 10, //
  ], modes: {'rams'}),
  Pin(
    'poulemouillee',
    GroupePin.secret,
    FontAwesomeIcons.egg,
    [5],
    modes: {'rams'},
  ),
  Pin('reflexe', GroupePin.secret, FontAwesomeIcons.gaugeHigh, [1]),
  Pin('escargot', GroupePin.secret, FontAwesomeIcons.solidHourglassHalf, [1]),
  Pin('saintnicolas', GroupePin.secret, FontAwesomeIcons.candyCane, [1]),
  Pin('carnaval', GroupePin.secret, FontAwesomeIcons.hatWizard, [1]),
  Pin('jeunefederal', GroupePin.secret, FontAwesomeIcons.church, [1]),
  Pin('reveillon', GroupePin.secret, FontAwesomeIcons.wineGlass, [1]),
  Pin('poissonavril', GroupePin.secret, FontAwesomeIcons.fishFins, [1]),
  Pin('mauvaisjour', GroupePin.secret, FontAwesomeIcons.cloudBolt, [5]),
  Pin('bizuteur', GroupePin.secret, FontAwesomeIcons.baby, _rares),
  Pin(
    'cadeauempoisonne',
    GroupePin.secret,
    FontAwesomeIcons.bomb,
    [1, 3, 8, 20, 40, 80, 160, 300],
    modes: {'jass', 'mise'},
  ),
  Pin(
    'doublechibre',
    GroupePin.secret,
    FontAwesomeIcons.anglesRight,
    [1],
    modes: {'jass', 'mise'},
  ),
  Pin(
    'presque',
    GroupePin.secret,
    FontAwesomeIcons.rulerHorizontal,
    _rares,
    modes: {'jass', 'mise'},
  ),
  Pin(
    'noye',
    GroupePin.secret,
    FontAwesomeIcons.water,
    _exploits,
    modes: {'jass', 'mise'},
  ),
  Pin(
    'painsec',
    GroupePin.secret,
    FontAwesomeIcons.breadSlice,
    [5],
    modes: {'jass', 'mise'},
  ),
  Pin(
    'pileobjectif',
    GroupePin.secret,
    FontAwesomeIcons.crosshairs,
    [1],
    modes: {'jass', 'mise'},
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
