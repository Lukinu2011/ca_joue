/// ============================================================================
/// textes_pins.dart — Noms et explications traduits des pins.
///
/// Contenu principal :
///  - nomPin() : nom du pin, selon l'apparence (pommes ou patates).
///  - aidePin() : ce qu'il faut faire ; à afficher avec TextePomme.
///  - nomNiveau() / nomGroupe() : bois à diamant, et groupes de la page.
///  - annonceNiveau() : « Les Buurs : niveau or ».
/// ============================================================================
library;

import '../l10n/l10n_ext.dart';
import 'affichage_jeu.dart';
import 'pins.dart';

String nomPin(AppLocalizations l, Pin pin) {
  if (pin.pomme && AffichageJeu.skinPomme == SkinPomme.patate) {
    return _nomPatate(l, pin.cle);
  }
  return switch (pin.cle) {
    'habitue' => l.pinhabituenom,
    'vainqueur' => l.pinvainqueurnom,
    'enfeu' => l.pinenfeunom,
    'fidele' => l.pinfidelenom,
    'compagnie' => l.pincompagnienom,
    'toucheatout' => l.pintoucheatoutnom,
    'bienvenue' => l.pinbienvenuenom,
    'grandchelem' => l.pingrandchelemnom,
    'marathon' => l.pinmarathonnom,
    'bonneannee' => l.pinbonneanneenom,
    'explorateur' => l.pinexplorateurnom,
    'roijass' => l.pinroijassnom,
    'maitreatout' => l.pinmaitreatoutnom,
    'ecrasant' => l.pinecrasantnom,
    'paroletenue' => l.pinparoletenuenom,
    'grossemise' => l.pingrossemisenom,
    'surenchere' => l.pinsurencherenom,
    'seulcontretous' => l.pinseulcontretousnom,
    'moulin' => l.pinmoulinnom,
    'grandegueule' => l.pingrandegueulenom,
    'ramasseur' => l.pinramasseurnom,
    'buurs' => l.pinbuursnom,
    'nells' => l.pinnellsnom,
    'carre' => l.pincarrenom,
    'bellesuite' => l.pinbellesuitenom,
    'stock' => l.pinstocknom,
    'match' => l.pinmatchnom,
    'arebours' => l.pinareboursnom,
    'beauparleur' => l.pinbeauparleurnom,
    'sansunmot' => l.pinsansunmotnom,
    'duo' => l.pinduonom,
    'jackpot' => l.pinjackpotnom,
    'collection' => l.pincollectionnom,
    'remontada' => l.pinremontadanom,
    'arcenciel' => l.pinarcencielnom,
    'goliath' => l.pingoliathnom,
    'roiverger' => l.pinroivergernom,
    'croqueur' => l.pincroqueurnom,
    'cueilleur' => l.pincueilleurnom,
    'sanspepin' => l.pinsanspepinnom,
    'seulverger' => l.pinseulvergernom,
    'roirams' => l.pinroiramsnom,
    'chasseur' => l.pinchasseurnom,
    'oiseleur' => l.pinoiseleurnom,
    'temeraire' => l.pintemerairenom,
    'oiseauaveugle' => l.pinoiseauaveuglenom,
    'prudent' => l.pinprudentnom,
    'voliere' => l.pinvolierenom,
    'noctambule' => l.pinnoctambulenom,
    'premieraout' => l.pinpremieraoutnom,
    'photofinish' => l.pinphotofinishnom,
    'compote' => l.pincompotenom,
    'souszero' => l.pinsouszeronom,
    'superjackpot' => l.pinsuperjackpotnom,
    'danslespommes' => l.pindanslespommesnom,
    _ => pin.cle,
  };
}

String _nomPatate(AppLocalizations l, String cle) => switch (cle) {
  'roiverger' => l.pinroivergerpatate,
  'croqueur' => l.pincroqueurpatate,
  'cueilleur' => l.pincueilleurpatate,
  'sanspepin' => l.pinsanspepinpatate,
  'seulverger' => l.pinseulvergerpatate,
  'compote' => l.pincompotepatate,
  'danslespommes' => l.pindanslespommespatate,
  _ => cle,
};

String aidePin(AppLocalizations l, Pin pin) => switch (pin.cle) {
  'habitue' => l.pinhabitueaide,
  'vainqueur' => l.pinvainqueuraide,
  'enfeu' => l.pinenfeuaide,
  'fidele' => l.pinfideleaide,
  'compagnie' => l.pincompagnieaide,
  'toucheatout' => l.pintoucheatoutaide,
  'bienvenue' => l.pinbienvenueaide,
  'grandchelem' => l.pingrandchelemaide,
  'marathon' => l.pinmarathonaide,
  'bonneannee' => l.pinbonneanneeaide,
  'explorateur' => l.pinexplorateuraide,
  'roijass' => l.pinroijassaide,
  'maitreatout' => l.pinmaitreatoutaide,
  'ecrasant' => l.pinecrasantaide,
  'paroletenue' => l.pinparoletenueaide,
  'grossemise' => l.pingrossemiseaide,
  'surenchere' => l.pinsurenchereaide,
  'seulcontretous' => l.pinseulcontretousaide,
  'moulin' => l.pinmoulinaide,
  'grandegueule' => l.pingrandegueuleaide,
  'ramasseur' => l.pinramasseuraide,
  'buurs' => l.pinbuursaide,
  'nells' => l.pinnellsaide,
  'carre' => l.pincarreaide,
  'bellesuite' => l.pinbellesuiteaide,
  'stock' => l.pinstockaide,
  'match' => l.pinmatchaide,
  'arebours' => l.pinareboursaide,
  'beauparleur' => l.pinbeauparleuraide,
  'sansunmot' => l.pinsansunmotaide,
  'duo' => l.pinduoaide,
  'jackpot' => l.pinjackpotaide,
  'collection' => l.pincollectionaide,
  'remontada' => l.pinremontadaaide,
  'arcenciel' => l.pinarcencielaide,
  'goliath' => l.pingoliathaide,
  'roiverger' => l.pinroivergeraide,
  'croqueur' => l.pincroqueuraide,
  'cueilleur' => l.pincueilleuraide,
  'sanspepin' => l.pinsanspepinaide,
  'seulverger' => l.pinseulvergeraide,
  'roirams' => l.pinroiramsaide,
  'chasseur' => l.pinchasseuraide,
  'oiseleur' => l.pinoiseleuraide,
  'temeraire' => l.pintemeraireaide,
  'oiseauaveugle' => l.pinoiseauaveugleaide,
  'prudent' => l.pinprudentaide,
  'voliere' => l.pinvoliereaide,
  'noctambule' => l.pinnoctambuleaide,
  'premieraout' => l.pinpremieraoutaide,
  'photofinish' => l.pinphotofinishaide,
  'compote' => l.pincompoteaide,
  'souszero' => l.pinsouszeroaide,
  'superjackpot' => l.pinsuperjackpotaide,
  'danslespommes' => l.pindanslespommesaide,
  _ => '',
};

String nomNiveau(AppLocalizations l, NiveauPin niveau) => switch (niveau) {
  NiveauPin.bois => l.niveaubois,
  NiveauPin.alu => l.niveaualu,
  NiveauPin.bronze => l.niveaubronze,
  NiveauPin.argent => l.niveauargent,
  NiveauPin.or => l.niveauor,
  NiveauPin.silicium => l.niveausilicium,
  NiveauPin.rubis => l.niveaurubis,
  NiveauPin.diamant => l.niveaudiamant,
};

String nomGroupe(AppLocalizations l, GroupePin groupe) => switch (groupe) {
  GroupePin.general => l.pinsgeneraux,
  GroupePin.jass => l.jass,
  GroupePin.mise => l.mise,
  GroupePin.pomme => l.pomme,
  GroupePin.rams => l.rams,
  GroupePin.secret => l.pinssecrets,
};

String annonceNiveau(AppLocalizations l, PinObtenu o) => switch (o.niveau) {
  final niveau? => l.pinniveau(nomPin(l, o.pin), nomNiveau(l, niveau)),
  null => l.pinobtenu(nomPin(l, o.pin)),
};
