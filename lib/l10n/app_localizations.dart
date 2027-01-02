import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_rm.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('fr', 'CH'),
    Locale('rm')
  ];

  /// No description provided for @apptitre.
  ///
  /// In en, this message translates to:
  /// **'Fancy a game?'**
  String get apptitre;

  /// No description provided for @themeclair.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get themeclair;

  /// No description provided for @themeSombre.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get themeSombre;

  /// No description provided for @acceuil.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get acceuil;

  /// No description provided for @nompartie.
  ///
  /// In en, this message translates to:
  /// **'Game name'**
  String get nompartie;

  /// No description provided for @nouvellepartie.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get nouvellepartie;

  /// No description provided for @nomequipe1.
  ///
  /// In en, this message translates to:
  /// **'Team 1 name'**
  String get nomequipe1;

  /// No description provided for @equipe1.
  ///
  /// In en, this message translates to:
  /// **'Team 1'**
  String get equipe1;

  /// No description provided for @nomequipe2.
  ///
  /// In en, this message translates to:
  /// **'Team 2 name'**
  String get nomequipe2;

  /// No description provided for @equipe2.
  ///
  /// In en, this message translates to:
  /// **'Team 2'**
  String get equipe2;

  /// No description provided for @jass.
  ///
  /// In en, this message translates to:
  /// **'Jass'**
  String get jass;

  /// No description provided for @mise.
  ///
  /// In en, this message translates to:
  /// **'Mise'**
  String get mise;

  /// No description provided for @pomme.
  ///
  /// In en, this message translates to:
  /// **'Pomme'**
  String get pomme;

  /// No description provided for @parametres.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get parametres;

  /// No description provided for @langue.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get langue;

  /// No description provided for @joueurs.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get joueurs;

  /// No description provided for @pts.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get pts;

  /// No description provided for @objectif.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get objectif;

  /// No description provided for @melanger.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get melanger;

  /// No description provided for @melangerlesequipes.
  ///
  /// In en, this message translates to:
  /// **'Shuffle teams'**
  String get melangerlesequipes;

  /// No description provided for @ajouter.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get ajouter;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get invite;

  /// No description provided for @prenom.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get prenom;

  /// No description provided for @nomdelinvite.
  ///
  /// In en, this message translates to:
  /// **'Guest name'**
  String get nomdelinvite;

  /// No description provided for @ajouterunnouveaujoueur.
  ///
  /// In en, this message translates to:
  /// **'Add a new player'**
  String get ajouterunnouveaujoueur;

  /// No description provided for @choisissezunjoueur.
  ///
  /// In en, this message translates to:
  /// **'Choose a player'**
  String get choisissezunjoueur;

  /// No description provided for @aucunjoueurcreepourlemoment.
  ///
  /// In en, this message translates to:
  /// **'No account created yet.'**
  String get aucunjoueurcreepourlemoment;

  /// No description provided for @annuler.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get annuler;

  /// No description provided for @cechampsnepeutpasetrevide.
  ///
  /// In en, this message translates to:
  /// **'This field cannot be empty.'**
  String get cechampsnepeutpasetrevide;

  /// No description provided for @nom.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nom;

  /// No description provided for @supprimer.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get supprimer;

  /// No description provided for @supprimerlejoueur.
  ///
  /// In en, this message translates to:
  /// **'Delete player'**
  String get supprimerlejoueur;

  /// No description provided for @ajouterunjoueur.
  ///
  /// In en, this message translates to:
  /// **'Add a player'**
  String get ajouterunjoueur;

  /// No description provided for @modifierunjoueur.
  ///
  /// In en, this message translates to:
  /// **'Edit a player'**
  String get modifierunjoueur;

  /// No description provided for @commencer.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get commencer;

  /// No description provided for @partiedejass.
  ///
  /// In en, this message translates to:
  /// **'Jass game'**
  String get partiedejass;

  /// No description provided for @sauvegarderlapartie.
  ///
  /// In en, this message translates to:
  /// **'Save game'**
  String get sauvegarderlapartie;

  /// No description provided for @choisissezunnompourvotresauvegarde.
  ///
  /// In en, this message translates to:
  /// **'Choose a name for your save:'**
  String get choisissezunnompourvotresauvegarde;

  /// No description provided for @nomdelasauvegarde.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get nomdelasauvegarde;

  /// No description provided for @lenomdelasauvegardeexistedeja.
  ///
  /// In en, this message translates to:
  /// **'This save name already exists'**
  String get lenomdelasauvegardeexistedeja;

  /// No description provided for @remplacer.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get remplacer;

  /// No description provided for @sauvegarder.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sauvegarder;

  /// No description provided for @partie.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get partie;

  /// No description provided for @chargerunepartie.
  ///
  /// In en, this message translates to:
  /// **'Load a game'**
  String get chargerunepartie;

  /// No description provided for @aucunesauvegardedisponible.
  ///
  /// In en, this message translates to:
  /// **'No save available.'**
  String get aucunesauvegardedisponible;

  /// No description provided for @sauvegardeautomatique.
  ///
  /// In en, this message translates to:
  /// **'Auto-save'**
  String get sauvegardeautomatique;

  /// No description provided for @aucunjoueur.
  ///
  /// In en, this message translates to:
  /// **'No player'**
  String get aucunjoueur;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @charger.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get charger;

  /// No description provided for @partiechargeeavecsucces.
  ///
  /// In en, this message translates to:
  /// **'Game loaded!'**
  String get partiechargeeavecsucces;

  /// No description provided for @erreurlorsdelapplication.
  ///
  /// In en, this message translates to:
  /// **'Error while applying: '**
  String get erreurlorsdelapplication;

  /// No description provided for @findelapartie.
  ///
  /// In en, this message translates to:
  /// **'Game over!'**
  String get findelapartie;

  /// No description provided for @egalite.
  ///
  /// In en, this message translates to:
  /// **'It\'s a draw!'**
  String get egalite;

  /// No description provided for @reveniralacceuil.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get reveniralacceuil;

  /// No description provided for @annulerladerniereaction.
  ///
  /// In en, this message translates to:
  /// **'Undo last action'**
  String get annulerladerniereaction;

  /// No description provided for @voirleresumer.
  ///
  /// In en, this message translates to:
  /// **'View summary'**
  String get voirleresumer;

  /// No description provided for @revenir.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get revenir;

  /// No description provided for @quitterlapartiesanssauvegarder.
  ///
  /// In en, this message translates to:
  /// **'Quit without saving'**
  String get quitterlapartiesanssauvegarder;

  /// No description provided for @etesvoussurdevouloirquitterlapartiesanslasauvegarder.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to quit without saving?'**
  String get etesvoussurdevouloirquitterlapartiesanslasauvegarder;

  /// No description provided for @quitter.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quitter;

  /// No description provided for @historiquedelapartie.
  ///
  /// In en, this message translates to:
  /// **'Game history'**
  String get historiquedelapartie;

  /// No description provided for @repartitiondespoints.
  ///
  /// In en, this message translates to:
  /// **'Points breakdown'**
  String get repartitiondespoints;

  /// No description provided for @plies.
  ///
  /// In en, this message translates to:
  /// **'Tricks'**
  String get plies;

  /// No description provided for @annonces.
  ///
  /// In en, this message translates to:
  /// **'Melds'**
  String get annonces;

  /// No description provided for @aucunpointenregistre.
  ///
  /// In en, this message translates to:
  /// **'No points recorded'**
  String get aucunpointenregistre;

  /// No description provided for @tourn.
  ///
  /// In en, this message translates to:
  /// **'Round '**
  String get tourn;

  /// No description provided for @reveniracetour.
  ///
  /// In en, this message translates to:
  /// **'Go back to this round'**
  String get reveniracetour;

  /// No description provided for @quitterlapartieetsauvegarder.
  ///
  /// In en, this message translates to:
  /// **'Save and quit'**
  String get quitterlapartieetsauvegarder;

  /// No description provided for @invalide.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get invalide;

  /// No description provided for @validerlespoints.
  ///
  /// In en, this message translates to:
  /// **'Confirm points'**
  String get validerlespoints;

  /// No description provided for @valeurnulleouinvalide.
  ///
  /// In en, this message translates to:
  /// **'Empty or invalid value'**
  String get valeurnulleouinvalide;

  /// No description provided for @historique.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historique;

  /// No description provided for @revanche.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get revanche;

  /// No description provided for @configuration.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get configuration;

  /// No description provided for @sauvegarderlaconfiguration.
  ///
  /// In en, this message translates to:
  /// **'Save setup'**
  String get sauvegarderlaconfiguration;

  /// No description provided for @chargeruneconfiguration.
  ///
  /// In en, this message translates to:
  /// **'Load a setup'**
  String get chargeruneconfiguration;

  /// No description provided for @sansnom.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get sansnom;

  /// No description provided for @configurationchargeeavecsucces.
  ///
  /// In en, this message translates to:
  /// **'Setup loaded!'**
  String get configurationchargeeavecsucces;

  /// No description provided for @cejoueurexistedeja.
  ///
  /// In en, this message translates to:
  /// **'This player already exists!'**
  String get cejoueurexistedeja;

  /// No description provided for @victoires.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get victoires;

  /// No description provided for @pointstotal.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get pointstotal;

  /// No description provided for @parties.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get parties;

  /// No description provided for @ratiodevictoire.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get ratiodevictoire;

  /// No description provided for @ratioplie.
  ///
  /// In en, this message translates to:
  /// **'Trick ratio'**
  String get ratioplie;

  /// No description provided for @ratioannonce.
  ///
  /// In en, this message translates to:
  /// **'Meld ratio'**
  String get ratioannonce;

  /// No description provided for @aucunjoueurenregistre.
  ///
  /// In en, this message translates to:
  /// **'No recorded players'**
  String get aucunjoueurenregistre;

  /// No description provided for @nuls.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get nuls;

  /// No description provided for @defaites.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get defaites;

  /// No description provided for @pointdesannonces.
  ///
  /// In en, this message translates to:
  /// **'Meld points'**
  String get pointdesannonces;

  /// No description provided for @pointsdesplies.
  ///
  /// In en, this message translates to:
  /// **'Trick points'**
  String get pointsdesplies;

  /// No description provided for @point.
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get point;

  /// No description provided for @partiedemise.
  ///
  /// In en, this message translates to:
  /// **'Mise game'**
  String get partiedemise;

  /// No description provided for @statistiques.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistiques;

  /// No description provided for @partiedepomme.
  ///
  /// In en, this message translates to:
  /// **'Pomme game'**
  String get partiedepomme;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @activersilesdeuxequipesdepassentlobjectifenmemetempsellessontegaliteespeutimportelescoredesactiversilesdeuxequipesdepassentlobjectifenmemetempslequipeaveclescoreleplushautgagnesilesdeuxequipesdepassentlobjectifaveclememescorealorsilyaegalite.
  ///
  /// In en, this message translates to:
  /// **'On: if both teams pass the target at the same time, it is a draw whatever the score.\n\nOff: if both teams pass the target at the same time, the higher score wins.\nIf both pass it with the same score, it is a draw.'**
  String get activersilesdeuxequipesdepassentlobjectifenmemetempsellessontegaliteespeutimportelescoredesactiversilesdeuxequipesdepassentlobjectifenmemetempslequipeaveclescoreleplushautgagnesilesdeuxequipesdepassentlobjectifaveclememescorealorsilyaegalite;

  /// No description provided for @egalitealobjectif.
  ///
  /// In en, this message translates to:
  /// **'Draw at target'**
  String get egalitealobjectif;

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'Actions played: {n}'**
  String actionsjouees(int n);

  /// No description provided for @ajouteruntheme.
  ///
  /// In en, this message translates to:
  /// **'Add a theme'**
  String get ajouteruntheme;

  /// No description provided for @ajouteruneannonce.
  ///
  /// In en, this message translates to:
  /// **'Add a meld'**
  String get ajouteruneannonce;

  /// No description provided for @annonce.
  ///
  /// In en, this message translates to:
  /// **'Meld'**
  String get annonce;

  /// No description provided for @annoncecent.
  ///
  /// In en, this message translates to:
  /// **'One hundred'**
  String get annoncecent;

  /// No description provided for @annoncecentas.
  ///
  /// In en, this message translates to:
  /// **'Four Aces'**
  String get annoncecentas;

  /// No description provided for @annoncecentcinquantenells.
  ///
  /// In en, this message translates to:
  /// **'Four Nines (150)'**
  String get annoncecentcinquantenells;

  /// No description provided for @annoncecentdames.
  ///
  /// In en, this message translates to:
  /// **'Four Queens'**
  String get annoncecentdames;

  /// No description provided for @annoncecentdix.
  ///
  /// In en, this message translates to:
  /// **'Four Tens'**
  String get annoncecentdix;

  /// No description provided for @annoncecentrois.
  ///
  /// In en, this message translates to:
  /// **'Four Kings'**
  String get annoncecentrois;

  /// No description provided for @annoncecinquante.
  ///
  /// In en, this message translates to:
  /// **'Fifty'**
  String get annoncecinquante;

  /// Paramètres : nom, points, annonce
  ///
  /// In en, this message translates to:
  /// **'{nom} already has a {points} pt meld in this round.\n\n“{annonce}” is equal or higher.\nWhat do you want to do?'**
  String annonceconflitmessage(String nom, int points, String annonce);

  /// No description provided for @annoncedejapresente.
  ///
  /// In en, this message translates to:
  /// **'Meld already declared'**
  String get annoncedejapresente;

  /// No description provided for @annoncedeuxcentsbuurs.
  ///
  /// In en, this message translates to:
  /// **'Four Jacks (200)'**
  String get annoncedeuxcentsbuurs;

  /// No description provided for @annoncematch.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get annoncematch;

  /// No description provided for @annoncepointsspeciaux.
  ///
  /// In en, this message translates to:
  /// **'Meld / special points'**
  String get annoncepointsspeciaux;

  /// No description provided for @annoncestock.
  ///
  /// In en, this message translates to:
  /// **'Stöck'**
  String get annoncestock;

  /// No description provided for @annoncetroiscartes.
  ///
  /// In en, this message translates to:
  /// **'Three cards'**
  String get annoncetroiscartes;

  /// Paramètres : points
  ///
  /// In en, this message translates to:
  /// **'Melds under {points} pts are blocked (the other team\'s meld this round)'**
  String annoncesbloquees(int points);

  /// No description provided for @apercu.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get apercu;

  /// No description provided for @apercuautre.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get apercuautre;

  /// No description provided for @apercubordure.
  ///
  /// In en, this message translates to:
  /// **'Border'**
  String get apercubordure;

  /// No description provided for @apercubouton.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get apercubouton;

  /// No description provided for @apercuchoisi.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get apercuchoisi;

  /// No description provided for @appliquer.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get appliquer;

  /// No description provided for @aucunjoueurcoche.
  ///
  /// In en, this message translates to:
  /// **'No player ticked: all are shown.'**
  String get aucunjoueurcoche;

  /// No description provided for @aucunjoueurdansparties.
  ///
  /// In en, this message translates to:
  /// **'No players in any game.'**
  String get aucunjoueurdansparties;

  /// No description provided for @aucunjoueurtrouve.
  ///
  /// In en, this message translates to:
  /// **'No player found'**
  String get aucunjoueurtrouve;

  /// No description provided for @aucunepartie.
  ///
  /// In en, this message translates to:
  /// **'No games.'**
  String get aucunepartie;

  /// No description provided for @aucunepartieenregistree.
  ///
  /// In en, this message translates to:
  /// **'No recorded games.'**
  String get aucunepartieenregistree;

  /// No description provided for @autoaccent.
  ///
  /// In en, this message translates to:
  /// **'Automatic (accent colour)'**
  String get autoaccent;

  /// No description provided for @autogris.
  ///
  /// In en, this message translates to:
  /// **'Automatic (grey)'**
  String get autogris;

  /// No description provided for @autooppose.
  ///
  /// In en, this message translates to:
  /// **'Automatic (opposite of accent)'**
  String get autooppose;

  /// No description provided for @autresjeux.
  ///
  /// In en, this message translates to:
  /// **'Other games'**
  String get autresjeux;

  /// No description provided for @ramasse36.
  ///
  /// In en, this message translates to:
  /// **'36 pickup'**
  String get ramasse36;

  /// No description provided for @chutecartes.
  ///
  /// In en, this message translates to:
  /// **'Number of cards'**
  String get chutecartes;

  /// No description provided for @chutepoidsboutons.
  ///
  /// In en, this message translates to:
  /// **'Button weight'**
  String get chutepoidsboutons;

  /// No description provided for @chutepoidscartes.
  ///
  /// In en, this message translates to:
  /// **'Card weight'**
  String get chutepoidscartes;

  /// No description provided for @chutepoidsaide.
  ///
  /// In en, this message translates to:
  /// **'A heavy item pushes others harder, but does not fall faster.'**
  String get chutepoidsaide;

  /// No description provided for @chutegravite.
  ///
  /// In en, this message translates to:
  /// **'Gravity'**
  String get chutegravite;

  /// No description provided for @chuterebond.
  ///
  /// In en, this message translates to:
  /// **'Bounce'**
  String get chuterebond;

  /// No description provided for @chutesecousses.
  ///
  /// In en, this message translates to:
  /// **'Shake strength'**
  String get chutesecousses;

  /// No description provided for @chuteimpulsion.
  ///
  /// In en, this message translates to:
  /// **'Impulse strength'**
  String get chuteimpulsion;

  /// No description provided for @chuteimpulsionaide.
  ///
  /// In en, this message translates to:
  /// **'When the button is pressed again during the fall.'**
  String get chuteimpulsionaide;

  /// No description provided for @avant.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get avant;

  /// No description provided for @barreduhaut.
  ///
  /// In en, this message translates to:
  /// **'Top bar'**
  String get barreduhaut;

  /// No description provided for @bordures.
  ///
  /// In en, this message translates to:
  /// **'Borders'**
  String get bordures;

  /// No description provided for @boutonsetcartes.
  ///
  /// In en, this message translates to:
  /// **'Buttons and cards'**
  String get boutonsetcartes;

  /// No description provided for @cacher.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get cacher;

  /// No description provided for @cacherinvites.
  ///
  /// In en, this message translates to:
  /// **'Hide guests'**
  String get cacherinvites;

  /// No description provided for @carre.
  ///
  /// In en, this message translates to:
  /// **'Four of a kind'**
  String get carre;

  /// No description provided for @cercleadversaire.
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s ring'**
  String get cercleadversaire;

  /// No description provided for @cercleequipe.
  ///
  /// In en, this message translates to:
  /// **'Team ring'**
  String get cercleequipe;

  /// No description provided for @choisir.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choisir;

  /// No description provided for @choisirnomconfiguration.
  ///
  /// In en, this message translates to:
  /// **'Choose a name for your setup:'**
  String get choisirnomconfiguration;

  /// No description provided for @classementpommeaide.
  ///
  /// In en, this message translates to:
  /// **'On: when a player reaches the target, the game goes on and they get a place in the ranking. The game ends when only one player has not reached the target.\n\nOff: as soon as a player reaches the target, the victory window opens with a button to play on until the next player finishes. If only one player is left, the game ends immediately.'**
  String get classementpommeaide;

  /// No description provided for @classementpommetitre.
  ///
  /// In en, this message translates to:
  /// **'Pomme ranking'**
  String get classementpommetitre;

  /// No description provided for @codehexadecimal.
  ///
  /// In en, this message translates to:
  /// **'Hex code'**
  String get codehexadecimal;

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Setup “{nom}” saved!'**
  String configurationsauvegardee(String nom);

  /// No description provided for @continuerlapartie.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get continuerlapartie;

  /// No description provided for @continuerquandmeme.
  ///
  /// In en, this message translates to:
  /// **'Continue anyway'**
  String get continuerquandmeme;

  /// No description provided for @couleurpersonnalisee.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get couleurpersonnalisee;

  /// No description provided for @courtbuurs.
  ///
  /// In en, this message translates to:
  /// **'200 Jacks'**
  String get courtbuurs;

  /// No description provided for @courtcentas.
  ///
  /// In en, this message translates to:
  /// **'100 Aces'**
  String get courtcentas;

  /// No description provided for @courtcentdames.
  ///
  /// In en, this message translates to:
  /// **'100 Queens'**
  String get courtcentdames;

  /// No description provided for @courtcentdix.
  ///
  /// In en, this message translates to:
  /// **'100 Tens'**
  String get courtcentdix;

  /// No description provided for @courtcentrois.
  ///
  /// In en, this message translates to:
  /// **'100 Kings'**
  String get courtcentrois;

  /// No description provided for @courtnells.
  ///
  /// In en, this message translates to:
  /// **'150 Nines'**
  String get courtnells;

  /// No description provided for @courttroiscartes.
  ///
  /// In en, this message translates to:
  /// **'3 cards'**
  String get courttroiscartes;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @detailsdesannonces.
  ///
  /// In en, this message translates to:
  /// **'Meld details:'**
  String get detailsdesannonces;

  /// No description provided for @detailsdesplis.
  ///
  /// In en, this message translates to:
  /// **'Trick details:'**
  String get detailsdesplis;

  /// No description provided for @effacer.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get effacer;

  /// No description provided for @egalitecourt.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get egalitecourt;

  /// No description provided for @elementselectionne.
  ///
  /// In en, this message translates to:
  /// **'Selected item'**
  String get elementselectionne;

  /// No description provided for @enregistrer.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get enregistrer;

  /// No description provided for @equipe.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get equipe;

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Team {nom} won the game!'**
  String equipegagne(String nom);

  /// Paramètres : numero
  ///
  /// In en, this message translates to:
  /// **'Team {numero}'**
  String equipenumero(int numero);

  /// No description provided for @erreurhex.
  ///
  /// In en, this message translates to:
  /// **'6 characters (0-9, A-F)'**
  String get erreurhex;

  /// Paramètres : detail
  ///
  /// In en, this message translates to:
  /// **'Save error: {detail}'**
  String erreursauvegardedetail(String detail);

  /// No description provided for @exemplehex.
  ///
  /// In en, this message translates to:
  /// **'Example: 1E88E5 (blue), FFFFFF (white), 000000 (black)'**
  String get exemplehex;

  /// No description provided for @filtrerjoueurs.
  ///
  /// In en, this message translates to:
  /// **'Filter players'**
  String get filtrerjoueurs;

  /// No description provided for @filtrerparties.
  ///
  /// In en, this message translates to:
  /// **'Filter games'**
  String get filtrerparties;

  /// No description provided for @fonddescercles.
  ///
  /// In en, this message translates to:
  /// **'Ring background'**
  String get fonddescercles;

  /// No description provided for @fonddespages.
  ///
  /// In en, this message translates to:
  /// **'Page background'**
  String get fonddespages;

  /// No description provided for @invites.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get invites;

  /// No description provided for @invitesaffiches.
  ///
  /// In en, this message translates to:
  /// **'Guests shown'**
  String get invitesaffiches;

  /// No description provided for @invitescaches.
  ///
  /// In en, this message translates to:
  /// **'Guests hidden'**
  String get invitescaches;

  /// No description provided for @invitesseulement.
  ///
  /// In en, this message translates to:
  /// **'Guests only'**
  String get invitesseulement;

  /// No description provided for @joueur.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get joueur;

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'{nom} won the game!'**
  String joueurgagne(String nom);

  /// No description provided for @joueursupprime.
  ///
  /// In en, this message translates to:
  /// **'Deleted player'**
  String get joueursupprime;

  /// No description provided for @joueurschoisistitre.
  ///
  /// In en, this message translates to:
  /// **'Selected players'**
  String get joueurschoisistitre;

  /// Paramètres : numero
  ///
  /// In en, this message translates to:
  /// **'Team {numero} players'**
  String joueursequipenumero(int numero);

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'Players present ({n})'**
  String joueurspresents(int n);

  /// No description provided for @joueurspresentsaide.
  ///
  /// In en, this message translates to:
  /// **'Games where all ticked players took part'**
  String get joueurspresentsaide;

  /// No description provided for @matchs.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get matchs;

  /// No description provided for @memesibloquee.
  ///
  /// In en, this message translates to:
  /// **'Even if it is blocked'**
  String get memesibloquee;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @modifier.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get modifier;

  /// No description provided for @modifiertheme.
  ///
  /// In en, this message translates to:
  /// **'Edit theme'**
  String get modifiertheme;

  /// No description provided for @montheme.
  ///
  /// In en, this message translates to:
  /// **'My theme'**
  String get montheme;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @nomdutheme.
  ///
  /// In en, this message translates to:
  /// **'Theme name'**
  String get nomdutheme;

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 game} other{{n} games}}'**
  String nombreparties(int n);

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 round} other{{n} rounds}}'**
  String nombretours(int n);

  /// No description provided for @nouveautheme.
  ///
  /// In en, this message translates to:
  /// **'New theme'**
  String get nouveautheme;

  /// Paramètres : nom, place
  ///
  /// In en, this message translates to:
  /// **'{nom} reached the target (place {place})'**
  String objectifatteint(String nom, int place);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @ongletcarre.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get ongletcarre;

  /// No description provided for @onglethex.
  ///
  /// In en, this message translates to:
  /// **'Hex'**
  String get onglethex;

  /// No description provided for @ongletrvb.
  ///
  /// In en, this message translates to:
  /// **'RGB'**
  String get ongletrvb;

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Game “{nom}” saved!'**
  String partiesauvegardee(String nom);

  /// No description provided for @partiesupprimee.
  ///
  /// In en, this message translates to:
  /// **'Game deleted'**
  String get partiesupprimee;

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Game over: {nom} is in the lead'**
  String partietermineeentete(String nom);

  /// No description provided for @partieschoisiesaide.
  ///
  /// In en, this message translates to:
  /// **'Show only these games, or hide them'**
  String get partieschoisiesaide;

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'Selected games ({n})'**
  String partieschoisiestitre(int n);

  /// No description provided for @plis.
  ///
  /// In en, this message translates to:
  /// **'Tricks'**
  String get plis;

  /// No description provided for @plisavecmatchs.
  ///
  /// In en, this message translates to:
  /// **'Tricks incl. matches'**
  String get plisavecmatchs;

  /// No description provided for @plissansmatchs.
  ///
  /// In en, this message translates to:
  /// **'Tricks excl. matches'**
  String get plissansmatchs;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @pointsdesplis.
  ///
  /// In en, this message translates to:
  /// **'Trick points'**
  String get pointsdesplis;

  /// Paramètres : points, pommes
  ///
  /// In en, this message translates to:
  /// **'{points} pts · {pommes} 🍎'**
  String pointsetpommes(int points, int pommes);

  /// No description provided for @pointsnet.
  ///
  /// In en, this message translates to:
  /// **'Net points'**
  String get pointsnet;

  /// No description provided for @pointsspecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get pointsspecial;

  /// No description provided for @pointsspeciaux.
  ///
  /// In en, this message translates to:
  /// **'Special points'**
  String get pointsspeciaux;

  /// No description provided for @pointsspeciauxdetail.
  ///
  /// In en, this message translates to:
  /// **'Custom points for one team only'**
  String get pointsspeciauxdetail;

  /// No description provided for @pointsspeciauxexplication.
  ///
  /// In en, this message translates to:
  /// **'Points added to one team only (type: special).'**
  String get pointsspeciauxexplication;

  /// No description provided for @pommes.
  ///
  /// In en, this message translates to:
  /// **'Apples'**
  String get pommes;

  /// No description provided for @pourcentfrequence.
  ///
  /// In en, this message translates to:
  /// **'% Freq.'**
  String get pourcentfrequence;

  /// No description provided for @quantite.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get quantite;

  /// No description provided for @rechercherjoueur.
  ///
  /// In en, this message translates to:
  /// **'Search for a player'**
  String get rechercherjoueur;

  /// No description provided for @rechercherpartie.
  ///
  /// In en, this message translates to:
  /// **'Search for a game'**
  String get rechercherpartie;

  /// No description provided for @reinitialiser.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reinitialiser;

  /// No description provided for @reinitialisercouleurs.
  ///
  /// In en, this message translates to:
  /// **'Reset colours'**
  String get reinitialisercouleurs;

  /// No description provided for @reprendrelapartie.
  ///
  /// In en, this message translates to:
  /// **'Resume game'**
  String get reprendrelapartie;

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Remove {nom}\'s meld'**
  String retirerannoncede(String nom);

  /// Paramètres : numero
  ///
  /// In en, this message translates to:
  /// **'All actions and rounds recorded after round {numero} will be permanently undone.'**
  String revenirautourmessage(int numero);

  /// Paramètres : numero
  ///
  /// In en, this message translates to:
  /// **'Go back to round {numero}?'**
  String revenirautourtitre(int numero);

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'A save named “{nom}” already exists.\n\nWhat would you like to do?'**
  String sauvegardeexistemessage(String nom);

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Save as “{nom}”'**
  String sauvegardersous(String nom);

  /// No description provided for @seulementinvites.
  ///
  /// In en, this message translates to:
  /// **'Guests only'**
  String get seulementinvites;

  /// No description provided for @speciaux.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get speciaux;

  /// No description provided for @statistiqueglobalejoueur.
  ///
  /// In en, this message translates to:
  /// **'Overall statistics for this player\'s games:'**
  String get statistiqueglobalejoueur;

  /// No description provided for @statistiquesdelapartie.
  ///
  /// In en, this message translates to:
  /// **'Game statistics'**
  String get statistiquesdelapartie;

  /// No description provided for @statistiquesglobales.
  ///
  /// In en, this message translates to:
  /// **'Overall statistics'**
  String get statistiquesglobales;

  /// No description provided for @suite.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get suite;

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove “{nom}” from the player list? This cannot be undone.'**
  String supprimerjoueurmessage(String nom);

  /// No description provided for @supprimerlapartie.
  ///
  /// In en, this message translates to:
  /// **'Delete game'**
  String get supprimerlapartie;

  /// No description provided for @supprimerletheme.
  ///
  /// In en, this message translates to:
  /// **'Delete theme'**
  String get supprimerletheme;

  /// Paramètres : titre, date
  ///
  /// In en, this message translates to:
  /// **'Delete “{titre}” from {date}?\n\nPlayer statistics will be recalculated. This cannot be undone.'**
  String supprimerpartiemessage(String titre, String date);

  /// Paramètres : nom
  ///
  /// In en, this message translates to:
  /// **'Delete the theme “{nom}”?'**
  String supprimerthememessage(String nom);

  /// No description provided for @terminer.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get terminer;

  /// No description provided for @terminerequipesmessage.
  ///
  /// In en, this message translates to:
  /// **'Finish the game now?\n\nThe team with the most points wins. Equal points means a draw.'**
  String get terminerequipesmessage;

  /// No description provided for @terminerlapartie.
  ///
  /// In en, this message translates to:
  /// **'Finish game'**
  String get terminerlapartie;

  /// No description provided for @terminerpommemessage.
  ///
  /// In en, this message translates to:
  /// **'Finish the game now?\n\nRanking: first the players who reached the target (in order), then the others by points.'**
  String get terminerpommemessage;

  /// No description provided for @texteeticones.
  ///
  /// In en, this message translates to:
  /// **'Text and icons'**
  String get texteeticones;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themebordeaux.
  ///
  /// In en, this message translates to:
  /// **'Burgundy'**
  String get themebordeaux;

  /// No description provided for @themenoir.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get themenoir;

  /// Paramètres : numero
  ///
  /// In en, this message translates to:
  /// **'Theme {numero}'**
  String themenumero(int numero);

  /// No description provided for @themeocean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get themeocean;

  /// No description provided for @themepersonnalise.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get themepersonnalise;

  /// No description provided for @themesepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themesepia;

  /// No description provided for @themesysteme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themesysteme;

  /// No description provided for @themetapis.
  ///
  /// In en, this message translates to:
  /// **'Green felt'**
  String get themetapis;

  /// No description provided for @themeviolet.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get themeviolet;

  /// Paramètres : points, pommes
  ///
  /// In en, this message translates to:
  /// **'Total: {points} points, {pommes} 🍎'**
  String totalpointspommes(int points, int pommes);

  /// No description provided for @totalpts.
  ///
  /// In en, this message translates to:
  /// **'Total pts'**
  String get totalpts;

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'Rounds played: {n}'**
  String toursjoues(int n);

  /// No description provided for @tous.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tous;

  /// No description provided for @valider.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get valider;

  /// Paramètres : numero
  ///
  /// In en, this message translates to:
  /// **'Team {numero} wins'**
  String victoireequipe(int numero);

  /// No description provided for @voirseulement.
  ///
  /// In en, this message translates to:
  /// **'Show only'**
  String get voirseulement;

  /// No description provided for @affichagedespoints.
  ///
  /// In en, this message translates to:
  /// **'Score display'**
  String get affichagedespoints;

  /// No description provided for @affichagecercles.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get affichagecercles;

  /// No description provided for @affichagebarres.
  ///
  /// In en, this message translates to:
  /// **'Tally marks'**
  String get affichagebarres;

  /// No description provided for @communjassmise.
  ///
  /// In en, this message translates to:
  /// **'Shared by Jass and Mise'**
  String get communjassmise;

  /// No description provided for @suividelatout.
  ///
  /// In en, this message translates to:
  /// **'Trump tracking'**
  String get suividelatout;

  /// No description provided for @horaire.
  ///
  /// In en, this message translates to:
  /// **'Clockwise'**
  String get horaire;

  /// No description provided for @antihoraire.
  ///
  /// In en, this message translates to:
  /// **'Counterclockwise'**
  String get antihoraire;

  /// No description provided for @changerdequipe.
  ///
  /// In en, this message translates to:
  /// **'Change teams'**
  String get changerdequipe;

  /// No description provided for @toucherdeuxjoueurs.
  ///
  /// In en, this message translates to:
  /// **'Tap two players to swap them.'**
  String get toucherdeuxjoueurs;

  /// No description provided for @quifaitatoutenpremier.
  ///
  /// In en, this message translates to:
  /// **'Who chooses trump first?'**
  String get quifaitatoutenpremier;

  /// No description provided for @faitatout.
  ///
  /// In en, this message translates to:
  /// **'{nom} chooses trump'**
  String faitatout(String nom);

  /// No description provided for @nombredejoueurs.
  ///
  /// In en, this message translates to:
  /// **'Number of players'**
  String get nombredejoueurs;

  /// No description provided for @nombredejoueursjass.
  ///
  /// In en, this message translates to:
  /// **'The teams do not have the same number of players: trump tracking will be off for this game. “Fill up” adds guests to the incomplete team.'**
  String get nombredejoueursjass;

  /// No description provided for @nombredejoueursmise.
  ///
  /// In en, this message translates to:
  /// **'In Mise, one team needs exactly one player more than the other: trump tracking will be off for this game. “Fill up” adds the missing guests.'**
  String get nombredejoueursmise;

  /// No description provided for @continuer.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continuer;

  /// No description provided for @completer.
  ///
  /// In en, this message translates to:
  /// **'Fill up'**
  String get completer;

  /// No description provided for @equipesetatout.
  ///
  /// In en, this message translates to:
  /// **'Teams and trump'**
  String get equipesetatout;

  /// No description provided for @deplacer.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get deplacer;

  /// No description provided for @atout.
  ///
  /// In en, this message translates to:
  /// **'Trump'**
  String get atout;

  /// No description provided for @toucherjoueuratout.
  ///
  /// In en, this message translates to:
  /// **'Tap the player who chooses trump.'**
  String get toucherjoueuratout;

  /// No description provided for @quiafaitatout.
  ///
  /// In en, this message translates to:
  /// **'Who chose trump'**
  String get quiafaitatout;

  /// No description provided for @matcharebours.
  ///
  /// In en, this message translates to:
  /// **'Counter-match'**
  String get matcharebours;

  /// No description provided for @commun.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get commun;

  /// No description provided for @joueursvisibles.
  ///
  /// In en, this message translates to:
  /// **'Visible players'**
  String get joueursvisibles;

  /// No description provided for @joueursvisiblesaide.
  ///
  /// In en, this message translates to:
  /// **'Number of players shown without scrolling in the setup lists.'**
  String get joueursvisiblesaide;

  /// No description provided for @affichernomsjoueurs.
  ///
  /// In en, this message translates to:
  /// **'Player names'**
  String get affichernomsjoueurs;

  /// No description provided for @affichernomsequipes.
  ///
  /// In en, this message translates to:
  /// **'Team names'**
  String get affichernomsequipes;

  /// No description provided for @affichagenomaide.
  ///
  /// In en, this message translates to:
  /// **'Auto: shown only if defined.'**
  String get affichagenomaide;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get active;

  /// No description provided for @desactive.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get desactive;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @affichage.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get affichage;

  /// No description provided for @regles.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get regles;

  /// No description provided for @joueuratout.
  ///
  /// In en, this message translates to:
  /// **'Player choosing trump'**
  String get joueuratout;

  /// No description provided for @autorose.
  ///
  /// In en, this message translates to:
  /// **'Automatic (pink)'**
  String get autorose;

  /// No description provided for @objectifbase.
  ///
  /// In en, this message translates to:
  /// **'Default target'**
  String get objectifbase;

  /// No description provided for @objectifbaseaide.
  ///
  /// In en, this message translates to:
  /// **'Used when the target is left empty.'**
  String get objectifbaseaide;

  /// No description provided for @saisieobjectif.
  ///
  /// In en, this message translates to:
  /// **'Target at launch'**
  String get saisieobjectif;

  /// No description provided for @saisieobjectifaide.
  ///
  /// In en, this message translates to:
  /// **'Auto: asked only if it was not filled in. In Mise, the team with fewer players must always have a target.'**
  String get saisieobjectifaide;

  /// No description provided for @obligatoire.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get obligatoire;

  /// No description provided for @fermer.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get fermer;

  /// No description provided for @suividelatoutaidejass.
  ///
  /// In en, this message translates to:
  /// **'Highlights the player who must choose trump; it changes every round. Both teams need the same number of players.'**
  String get suividelatoutaidejass;

  /// No description provided for @suividelatoutaidemise.
  ///
  /// In en, this message translates to:
  /// **'Highlights the player who must choose trump: always in the team with fewer players, taking turns if there are several. One team needs exactly one player more than the other.'**
  String get suividelatoutaidemise;

  /// No description provided for @atoutpetiteequipe.
  ///
  /// In en, this message translates to:
  /// **'In Mise, the team with fewer players chooses trump.'**
  String get atoutpetiteequipe;

  /// No description provided for @changerlesequipes.
  ///
  /// In en, this message translates to:
  /// **'Change the teams'**
  String get changerlesequipes;

  /// No description provided for @joueursminimumjass.
  ///
  /// In en, this message translates to:
  /// **'Jass needs at least 4 players. “Fill up” adds the missing guests.'**
  String get joueursminimumjass;

  /// No description provided for @joueursminimummise.
  ///
  /// In en, this message translates to:
  /// **'Mise needs at least 3 players. “Fill up” adds the missing guests.'**
  String get joueursminimummise;

  /// No description provided for @continuersanssuivi.
  ///
  /// In en, this message translates to:
  /// **'“Continue” starts the game without trump tracking.'**
  String get continuersanssuivi;

  /// No description provided for @toucherplacelibre.
  ///
  /// In en, this message translates to:
  /// **'Tap a player, then another player or a free seat.'**
  String get toucherplacelibre;

  /// No description provided for @blind.
  ///
  /// In en, this message translates to:
  /// **'Blind'**
  String get blind;

  /// No description provided for @suividelablind.
  ///
  /// In en, this message translates to:
  /// **'Blind tracking'**
  String get suividelablind;

  /// No description provided for @ordreetblind.
  ///
  /// In en, this message translates to:
  /// **'Order and blind'**
  String get ordreetblind;

  /// No description provided for @toucherjoueurblind.
  ///
  /// In en, this message translates to:
  /// **'Tap the player who may take the blind.'**
  String get toucherjoueurblind;

  /// No description provided for @peutprendreblind.
  ///
  /// In en, this message translates to:
  /// **'{nom} may take the blind'**
  String peutprendreblind(String nom);

  /// No description provided for @toursuivant.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get toursuivant;

  /// No description provided for @cartes.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cartes;

  /// No description provided for @cartesaide.
  ///
  /// In en, this message translates to:
  /// **'Symbols on the suit buttons during games.'**
  String get cartesaide;

  /// No description provided for @cartesromandes.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get cartesromandes;

  /// No description provided for @cartesallemandes.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get cartesallemandes;

  /// No description provided for @cartecoeur.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get cartecoeur;

  /// No description provided for @cartecarreau.
  ///
  /// In en, this message translates to:
  /// **'Diamonds'**
  String get cartecarreau;

  /// No description provided for @cartepique.
  ///
  /// In en, this message translates to:
  /// **'Spades'**
  String get cartepique;

  /// No description provided for @cartetrefle.
  ///
  /// In en, this message translates to:
  /// **'Clubs'**
  String get cartetrefle;

  /// No description provided for @carteroses.
  ///
  /// In en, this message translates to:
  /// **'Roses'**
  String get carteroses;

  /// No description provided for @cartegrelots.
  ///
  /// In en, this message translates to:
  /// **'Bells'**
  String get cartegrelots;

  /// No description provided for @carteecussons.
  ///
  /// In en, this message translates to:
  /// **'Shields'**
  String get carteecussons;

  /// No description provided for @carteglands.
  ///
  /// In en, this message translates to:
  /// **'Acorns'**
  String get carteglands;

  /// No description provided for @couleurdebase.
  ///
  /// In en, this message translates to:
  /// **'Base colour of the theme'**
  String get couleurdebase;

  /// No description provided for @remettrecouleurdebase.
  ///
  /// In en, this message translates to:
  /// **'Restore the base colour'**
  String get remettrecouleurdebase;

  /// No description provided for @comptageavance.
  ///
  /// In en, this message translates to:
  /// **'Advanced counting'**
  String get comptageavance;

  /// No description provided for @lettrescartes.
  ///
  /// In en, this message translates to:
  /// **'JQKA'**
  String get lettrescartes;

  /// No description provided for @restedescartes.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restedescartes;

  /// No description provided for @touteslescartes.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get touteslescartes;

  /// No description provided for @dernierpli.
  ///
  /// In en, this message translates to:
  /// **'Last trick +5'**
  String get dernierpli;

  /// No description provided for @cartesrestantes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card left to assign} other{{n} cards left to assign}}'**
  String cartesrestantes(int n);

  /// No description provided for @choisiratout.
  ///
  /// In en, this message translates to:
  /// **'Trump not selected'**
  String get choisiratout;

  /// No description provided for @quidernierpli.
  ///
  /// In en, this message translates to:
  /// **'Who won the last trick?'**
  String get quidernierpli;

  /// No description provided for @comptagetermine.
  ///
  /// In en, this message translates to:
  /// **'All cards are counted'**
  String get comptagetermine;

  /// No description provided for @utiliserpoints.
  ///
  /// In en, this message translates to:
  /// **'Use these points'**
  String get utiliserpoints;

  /// No description provided for @nombrecartes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card} other{{n} cards}}'**
  String nombrecartes(int n);

  /// No description provided for @egalitecomptage.
  ///
  /// In en, this message translates to:
  /// **'Tie: who wins the point?'**
  String get egalitecomptage;

  /// No description provided for @retourhaptique.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get retourhaptique;

  /// No description provided for @retourhaptiqueaide.
  ///
  /// In en, this message translates to:
  /// **'The phone vibrates lightly when you press a button. Touch vibration must also be turned on in the phone\'s settings.'**
  String get retourhaptiqueaide;

  /// No description provided for @effetssonores.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get effetssonores;

  /// No description provided for @effetssonoresaide.
  ///
  /// In en, this message translates to:
  /// **'Volume of the small sounds for buttons, points, announcements, apples and the end of the game. All the way to the left: no sound. They follow the phone\'s sound volume and stay quiet in silent mode.'**
  String get effetssonoresaide;

  /// No description provided for @taillecartes.
  ///
  /// In en, this message translates to:
  /// **'Card size'**
  String get taillecartes;

  /// No description provided for @taillecartesaide.
  ///
  /// In en, this message translates to:
  /// **'In advanced counting.'**
  String get taillecartesaide;

  /// No description provided for @tailleecran.
  ///
  /// In en, this message translates to:
  /// **'Fit screen'**
  String get tailleecran;

  /// No description provided for @taillepetite.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get taillepetite;

  /// No description provided for @taillemoyenne.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get taillemoyenne;

  /// No description provided for @taillegrande.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get taillegrande;

  /// No description provided for @dispositionecran.
  ///
  /// In en, this message translates to:
  /// **'Display mode'**
  String get dispositionecran;

  /// No description provided for @dispositionecranaide.
  ///
  /// In en, this message translates to:
  /// **'Face to face: one half of the screen per team, mirrored. Same direction: the same, but read from one side.'**
  String get dispositionecranaide;

  /// No description provided for @dispositionnormale.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get dispositionnormale;

  /// No description provided for @dispositionfaceaface.
  ///
  /// In en, this message translates to:
  /// **'Face to face'**
  String get dispositionfaceaface;

  /// No description provided for @dispositionmemesens.
  ///
  /// In en, this message translates to:
  /// **'Same direction'**
  String get dispositionmemesens;

  /// No description provided for @atoutobligatoire.
  ///
  /// In en, this message translates to:
  /// **'Trump required'**
  String get atoutobligatoire;

  /// No description provided for @atoutobligatoireaide.
  ///
  /// In en, this message translates to:
  /// **'The trump suit must be chosen before the points of a round can be confirmed.'**
  String get atoutobligatoireaide;

  /// No description provided for @cartesnoncomptees.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card not dealt out, not counted} other{{n} cards not dealt out, not counted}}'**
  String cartesnoncomptees(int n);

  /// No description provided for @restepour.
  ///
  /// In en, this message translates to:
  /// **'The rest goes to {nom}: {points} pts'**
  String restepour(int points, String nom);

  /// No description provided for @cartesimpossibles.
  ///
  /// In en, this message translates to:
  /// **'Impossible number of cards for {nom}'**
  String cartesimpossibles(String nom);

  /// No description provided for @reglesdujeu.
  ///
  /// In en, this message translates to:
  /// **'Rules and variants'**
  String get reglesdujeu;

  /// No description provided for @variantes.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get variantes;

  /// No description provided for @reglesavertissementtitre.
  ///
  /// In en, this message translates to:
  /// **'Your rules come first!'**
  String get reglesavertissementtitre;

  /// No description provided for @reglesavertissement.
  ///
  /// In en, this message translates to:
  /// **'These rules are not set in stone: they change from region to region, family to family and table to table. Don\'t follow them to the letter, play by your own rules instead. Just agree on them before you start.'**
  String get reglesavertissement;

  /// No description provided for @reglebut.
  ///
  /// In en, this message translates to:
  /// **'Aim of the game'**
  String get reglebut;

  /// No description provided for @regledistribution.
  ///
  /// In en, this message translates to:
  /// **'Dealing'**
  String get regledistribution;

  /// No description provided for @reglederoulement.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get reglederoulement;

  /// No description provided for @reglevaleurs.
  ///
  /// In en, this message translates to:
  /// **'Card values'**
  String get reglevaleurs;

  /// No description provided for @regleencheres.
  ///
  /// In en, this message translates to:
  /// **'The bidding'**
  String get regleencheres;

  /// No description provided for @regleblind.
  ///
  /// In en, this message translates to:
  /// **'The blind'**
  String get regleblind;

  /// No description provided for @regleannonces.
  ///
  /// In en, this message translates to:
  /// **'Melds'**
  String get regleannonces;

  /// No description provided for @reglejassbut.
  ///
  /// In en, this message translates to:
  /// **'Two teams of two players, partners facing each other. The first team to reach the target (often 1000 or 2500 points) wins.'**
  String get reglejassbut;

  /// No description provided for @reglejassdistribution.
  ///
  /// In en, this message translates to:
  /// **'36 cards, from 6 to ace: 9 per player, dealt three at a time. One player chooses trump, or passes the choice on to their partner (“schieben”).'**
  String get reglejassdistribution;

  /// No description provided for @reglejassderoulement.
  ///
  /// In en, this message translates to:
  /// **'Play goes anticlockwise. You must follow suit, but you may always play a trump instead. If trump is led and your only trump is the jack, you may keep it. The winner of the trick leads next.'**
  String get reglejassderoulement;

  /// No description provided for @reglevaleurstexte.
  ///
  /// In en, this message translates to:
  /// **'Trump: jack 20, nine (nell) 14, ace 11, ten 10, king 4, queen 3.\nOther suits: ace 11, ten 10, king 4, queen 3, jack 2.\nEverything else is worth 0. Last trick: 5 points. Total per round: 157, or 257 with a match (all tricks).'**
  String get reglevaleurstexte;

  /// No description provided for @regleannoncestexte.
  ///
  /// In en, this message translates to:
  /// **'Run of 3 cards: 20, of 4: 50, of 5: 100. Four of a kind: 100, four nines: 150, four jacks: 200. Only the team with the highest meld scores its melds. The stöck (king and queen of trump) is always worth 20.'**
  String get regleannoncestexte;

  /// No description provided for @variantepiquedouble.
  ///
  /// In en, this message translates to:
  /// **'Double spades'**
  String get variantepiquedouble;

  /// No description provided for @variantepiquedoubletexte.
  ///
  /// In en, this message translates to:
  /// **'When spades (shields) are trump, the tricks and melds of the round count double. Special points are not doubled.'**
  String get variantepiquedoubletexte;

  /// No description provided for @variantenoirsdouble.
  ///
  /// In en, this message translates to:
  /// **'Double spades and clubs'**
  String get variantenoirsdouble;

  /// No description provided for @variantenoirsdoubletexte.
  ///
  /// In en, this message translates to:
  /// **'When spades or clubs are trump, the tricks and melds of the round count double. Hearts and diamonds count once, and so do special points. Common in long games to 2500 points.'**
  String get variantenoirsdoubletexte;

  /// No description provided for @varianteobenabe.
  ///
  /// In en, this message translates to:
  /// **'Obenabe and Undenufe'**
  String get varianteobenabe;

  /// No description provided for @varianteobenabetexte.
  ///
  /// In en, this message translates to:
  /// **'No trump. Obenabe: the ace is the highest card. Undenufe: the order is reversed and the 6 is the highest (it is then often worth 11 instead of the ace). Eights are worth 8 points, the total stays 157. These rounds sometimes count triple.'**
  String get varianteobenabetexte;

  /// No description provided for @varianteslalom.
  ///
  /// In en, this message translates to:
  /// **'Slalom'**
  String get varianteslalom;

  /// No description provided for @varianteslalomtexte.
  ///
  /// In en, this message translates to:
  /// **'No trump: Obenabe and Undenufe alternate with every trick. Whoever chooses says which one comes first.'**
  String get varianteslalomtexte;

  /// No description provided for @variantecoiffeur.
  ///
  /// In en, this message translates to:
  /// **'Coiffeur'**
  String get variantecoiffeur;

  /// No description provided for @variantecoiffeurtexte.
  ///
  /// In en, this message translates to:
  /// **'Each team must play every type of round exactly once: the four suits, Obenabe, Undenufe and sometimes Slalom or a joker. Each type has its own multiplier (for example 1 to 8). The best total wins. It is usually played without melds.'**
  String get variantecoiffeurtexte;

  /// No description provided for @variantedifferentiel.
  ///
  /// In en, this message translates to:
  /// **'Differenzler'**
  String get variantedifferentiel;

  /// No description provided for @variantedifferentieltexte.
  ///
  /// In en, this message translates to:
  /// **'Everyone plays alone, without melds. Trump is drawn at random and each player predicts their points. The gap between prediction and result is written down: the lowest total wins.'**
  String get variantedifferentieltexte;

  /// No description provided for @variantesidi.
  ///
  /// In en, this message translates to:
  /// **'Sidi Barrani'**
  String get variantesidi;

  /// No description provided for @variantesiditexte.
  ///
  /// In en, this message translates to:
  /// **'Teams take turns bidding a number of points and a trump. The highest bid sets trump. If that team reaches the points it announced, it scores them on top of its own points. If not, the other team scores them on top of theirs.'**
  String get variantesiditexte;

  /// No description provided for @variantemolotow.
  ///
  /// In en, this message translates to:
  /// **'Molotow'**
  String get variantemolotow;

  /// No description provided for @variantemolotowtexte.
  ///
  /// In en, this message translates to:
  /// **'Score as few points as possible. Play starts without trump: the first card played by someone who cannot follow suit sets the trump.'**
  String get variantemolotowtexte;

  /// No description provided for @reglemisebut.
  ///
  /// In en, this message translates to:
  /// **'The “king” plays against everyone else. The king wins by reaching the points they bid before the others reach their own target, often 1000 points.'**
  String get reglemisebut;

  /// No description provided for @reglemisedistribution.
  ///
  /// In en, this message translates to:
  /// **'With three players: 10 cards each and 6 in the middle (the stock), 3 of them face up. In later rounds: 12 cards each, no stock.'**
  String get reglemisedistribution;

  /// No description provided for @reglemiseencheres.
  ///
  /// In en, this message translates to:
  /// **'Each player bids the points they expect to make over the whole game, starting at 500 or 550 depending on the table. The highest bidder becomes king: they take the stock, discard as many cards (which count for them) and choose trump.'**
  String get reglemiseencheres;

  /// No description provided for @reglemisederoulement.
  ///
  /// In en, this message translates to:
  /// **'The king leads to the first round. Cards, melds and play are the same as in Jass. From the second round on, trump is the suit of the last card dealt, shown to everyone.'**
  String get reglemisederoulement;

  /// No description provided for @variantemisecinq.
  ///
  /// In en, this message translates to:
  /// **'With five players and a partner'**
  String get variantemisecinq;

  /// No description provided for @variantemisecinqtexte.
  ///
  /// In en, this message translates to:
  /// **'Everyone gets fewer cards. The king names a card they don\'t have: whoever holds it becomes their partner. It is then 2 against 3.'**
  String get variantemisecinqtexte;

  /// No description provided for @variantemisesecret.
  ///
  /// In en, this message translates to:
  /// **'Secret partner'**
  String get variantemisesecret;

  /// No description provided for @variantemisesecrettexte.
  ///
  /// In en, this message translates to:
  /// **'The partner says nothing: they are revealed when they play the named card. The king may also play the first round alone and name the card in the second.'**
  String get variantemisesecrettexte;

  /// No description provided for @variantemiserenoncer.
  ///
  /// In en, this message translates to:
  /// **'Giving up a round'**
  String get variantemiserenoncer;

  /// No description provided for @variantemiserenoncertexte.
  ///
  /// In en, this message translates to:
  /// **'If the king expects to win no trick, they may give up the round: the others score 157 points instead of a possible 257 match. At some tables, giving up costs 257 points.'**
  String get variantemiserenoncertexte;

  /// No description provided for @reglepommebut.
  ///
  /// In en, this message translates to:
  /// **'Everyone plays alone, with 2 to 4 players. The first to reach the target, often 7 points, wins the game.'**
  String get reglepommebut;

  /// No description provided for @reglepommedistribution.
  ///
  /// In en, this message translates to:
  /// **'9 cards per player. The next card is turned over: its suit is trump. Whoever holds the 6 of trump may swap it for that card.'**
  String get reglepommedistribution;

  /// No description provided for @reglepommeblind.
  ///
  /// In en, this message translates to:
  /// **'A small pile of face-down cards. You may swap it for cards of your own, all or nothing, without looking at it first.'**
  String get reglepommeblind;

  /// No description provided for @reglepommepoints.
  ///
  /// In en, this message translates to:
  /// **'The round is played and counted as in Jass. The best player scores 1 point. Anyone below 21 gets an apple, which takes away 1 point.'**
  String get reglepommepoints;

  /// No description provided for @variantepommedeux.
  ///
  /// In en, this message translates to:
  /// **'With two players'**
  String get variantepommedeux;

  /// No description provided for @variantepommedeuxtexte.
  ///
  /// In en, this message translates to:
  /// **'Each player has their own blind of 3 cards. They swap it for 3 cards from their hand or keep their hand.'**
  String get variantepommedeuxtexte;

  /// No description provided for @variantepommetrois.
  ///
  /// In en, this message translates to:
  /// **'With three players, passing allowed'**
  String get variantepommetrois;

  /// No description provided for @variantepommetroistexte.
  ///
  /// In en, this message translates to:
  /// **'One blind for the whole table. In turn, each player takes the blind (and must then play), plays their hand or passes. The two best score 1 point; someone playing alone scores 2. Those who passed cannot get an apple.'**
  String get variantepommetroistexte;

  /// No description provided for @variantepommequatre.
  ///
  /// In en, this message translates to:
  /// **'With four players'**
  String get variantepommequatre;

  /// No description provided for @variantepommequatretexte.
  ///
  /// In en, this message translates to:
  /// **'All cards are dealt, so there is no blind. Trump is the last card, shown to everyone. The two best score 1 point. If the other three get apples, the best scores 2. Common target: 6.'**
  String get variantepommequatretexte;

  /// No description provided for @variantetroispommes.
  ///
  /// In en, this message translates to:
  /// **'Three apples and you lose'**
  String get variantetroispommes;

  /// No description provided for @bonusatoutdouble.
  ///
  /// In en, this message translates to:
  /// **'Double trump'**
  String get bonusatoutdouble;

  /// No description provided for @tourdouble.
  ///
  /// In en, this message translates to:
  /// **'Points ×2'**
  String get tourdouble;

  /// No description provided for @variante.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get variante;

  /// No description provided for @varianteclassique.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get varianteclassique;

  /// No description provided for @varianteclassiquetexte.
  ///
  /// In en, this message translates to:
  /// **'The usual game, no variant.'**
  String get varianteclassiquetexte;

  /// No description provided for @variantecomptee.
  ///
  /// In en, this message translates to:
  /// **'Scored by the app'**
  String get variantecomptee;

  /// No description provided for @variantenoncomptee.
  ///
  /// In en, this message translates to:
  /// **'Apply it yourselves'**
  String get variantenoncomptee;

  /// No description provided for @variantetroispommestexte.
  ///
  /// In en, this message translates to:
  /// **'Whoever gets a third apple loses at once. End the game from the menu when it happens.'**
  String get variantetroispommestexte;

  /// No description provided for @tournontermine.
  ///
  /// In en, this message translates to:
  /// **'Round not finished'**
  String get tournontermine;

  /// No description provided for @tournonterminemessage.
  ///
  /// In en, this message translates to:
  /// **'Melds have already been scored in this round. If you change trump, their points will be recalculated.'**
  String get tournonterminemessage;

  /// No description provided for @regledelavariante.
  ///
  /// In en, this message translates to:
  /// **'Rule of the variant'**
  String get regledelavariante;

  /// No description provided for @rams.
  ///
  /// In en, this message translates to:
  /// **'Ram\'s'**
  String get rams;

  /// No description provided for @partiederams.
  ///
  /// In en, this message translates to:
  /// **'Ram\'s game'**
  String get partiederams;

  /// No description provided for @penalitesanspli.
  ///
  /// In en, this message translates to:
  /// **'Points lost per 🍎'**
  String get penalitesanspli;

  /// No description provided for @passe.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get passe;

  /// No description provided for @passes.
  ///
  /// In en, this message translates to:
  /// **'Passes'**
  String get passes;

  /// No description provided for @plisarepartir.
  ///
  /// In en, this message translates to:
  /// **'Tricks left to assign: {n}'**
  String plisarepartir(int n);

  /// No description provided for @joueursacompleter.
  ///
  /// In en, this message translates to:
  /// **'Fill in every player'**
  String get joueursacompleter;

  /// No description provided for @terminerramsmessage.
  ///
  /// In en, this message translates to:
  /// **'End the game now?\n\nThe player with the most points wins. Equal points is a draw.'**
  String get terminerramsmessage;

  /// No description provided for @regleramsbut.
  ///
  /// In en, this message translates to:
  /// **'Take tricks to reach the target, often 21 points. Everyone plays for themselves, with 2 to 6 players. If several players reach it in the same round, the highest score wins.'**
  String get regleramsbut;

  /// No description provided for @regleramsdistribution.
  ///
  /// In en, this message translates to:
  /// **'32 cards: the 6s are removed. Everyone gets 5 cards, first 3 then 2. The next card is turned up on the pile: its suit is trump. The dealer, if playing, may swap it for one of their cards.'**
  String get regleramsdistribution;

  /// No description provided for @regleramsblindertexte.
  ///
  /// In en, this message translates to:
  /// **'An extra hand of 5 cards, except with 6 players. In turn, starting to the dealer\'s right, each player may swap their whole hand for it. Whoever takes it must play.'**
  String get regleramsblindertexte;

  /// No description provided for @regleramsderoulement.
  ///
  /// In en, this message translates to:
  /// **'Everyone says whether they play or pass. You must follow suit. If you cannot, you must play a trump.'**
  String get regleramsderoulement;

  /// No description provided for @regleramsordre.
  ///
  /// In en, this message translates to:
  /// **'From highest to lowest: ace, king, queen, jack, 10, 9, 8, 7. Trump follows the same order. Often the 7 of diamonds (bells) is also a trump, just below the ace; at some tables it is even the highest.'**
  String get regleramsordre;

  /// No description provided for @regleramspoints.
  ///
  /// In en, this message translates to:
  /// **'Each trick is worth 1 point. Whoever plays without taking a trick gets an apple and loses 5 points (set before the game). Whoever passes neither wins nor loses points. Whoever takes all 5 tricks of a round gets a bird.'**
  String get regleramspoints;

  /// No description provided for @reglescartesordre.
  ///
  /// In en, this message translates to:
  /// **'Card order'**
  String get reglescartesordre;

  /// No description provided for @pommevaut.
  ///
  /// In en, this message translates to:
  /// **'1 🍎 = {n} pts'**
  String pommevaut(int n);

  /// No description provided for @nombrepommes.
  ///
  /// In en, this message translates to:
  /// **'{n} 🍎'**
  String nombrepommes(int n);

  /// No description provided for @carteduplot.
  ///
  /// In en, this message translates to:
  /// **'Pile card'**
  String get carteduplot;

  /// No description provided for @carteduplotaide.
  ///
  /// In en, this message translates to:
  /// **'{nom} may take the card on the pile'**
  String carteduplotaide(String nom);

  /// No description provided for @blindenpremier.
  ///
  /// In en, this message translates to:
  /// **'Blind first'**
  String get blindenpremier;

  /// No description provided for @blindenpremieraide.
  ///
  /// In en, this message translates to:
  /// **'{nom} may take the blind first'**
  String blindenpremieraide(String nom);

  /// No description provided for @blindprise.
  ///
  /// In en, this message translates to:
  /// **'Took blind'**
  String get blindprise;

  /// No description provided for @blindsprises.
  ///
  /// In en, this message translates to:
  /// **'Blinds taken'**
  String get blindsprises;

  /// No description provided for @affichagechiffres.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get affichagechiffres;

  /// No description provided for @quiprendblind.
  ///
  /// In en, this message translates to:
  /// **'Who may take the blind first?'**
  String get quiprendblind;

  /// No description provided for @sansdesignation.
  ///
  /// In en, this message translates to:
  /// **'If nobody is chosen, tracking is off.'**
  String get sansdesignation;

  /// No description provided for @forcerinfos.
  ///
  /// In en, this message translates to:
  /// **'Require non-essential information'**
  String get forcerinfos;

  /// No description provided for @forcerinfosaide.
  ///
  /// In en, this message translates to:
  /// **'Requires the trump suit before confirming a round, and who starts before launching. To choose only one of them, see “Advanced”.'**
  String get forcerinfosaide;

  /// No description provided for @designationobligatoire.
  ///
  /// In en, this message translates to:
  /// **'Choose trump or blind player'**
  String get designationobligatoire;

  /// No description provided for @designationobligatoireaide.
  ///
  /// In en, this message translates to:
  /// **'You must choose who starts (trump or blind) to begin the game. Otherwise you can start without choosing anyone, and tracking is off for that game.'**
  String get designationobligatoireaide;

  /// No description provided for @tousjeux.
  ///
  /// In en, this message translates to:
  /// **'Shared by all games'**
  String get tousjeux;

  /// No description provided for @progression.
  ///
  /// In en, this message translates to:
  /// **'Player progress'**
  String get progression;

  /// No description provided for @progressionaide.
  ///
  /// In en, this message translates to:
  /// **'Progress towards the target, on each player\'s card'**
  String get progressionaide;

  /// No description provided for @progressionbarre.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get progressionbarre;

  /// No description provided for @progressionfond.
  ///
  /// In en, this message translates to:
  /// **'Card background'**
  String get progressionfond;

  /// No description provided for @patate.
  ///
  /// In en, this message translates to:
  /// **'Potato'**
  String get patate;

  /// No description provided for @oiseau.
  ///
  /// In en, this message translates to:
  /// **'Bird'**
  String get oiseau;

  /// No description provided for @tarteauxpommes.
  ///
  /// In en, this message translates to:
  /// **'Apple pie'**
  String get tarteauxpommes;

  /// No description provided for @skinpommes.
  ///
  /// In en, this message translates to:
  /// **'Apple look'**
  String get skinpommes;

  /// No description provided for @skinpommesaide.
  ///
  /// In en, this message translates to:
  /// **'Shared by Pomme and Ram\'s'**
  String get skinpommesaide;

  /// No description provided for @paquetdechips.
  ///
  /// In en, this message translates to:
  /// **'Bag of plain crisps'**
  String get paquetdechips;

  /// No description provided for @tartesetchips.
  ///
  /// In en, this message translates to:
  /// **'Pies and crisps'**
  String get tartesetchips;

  /// No description provided for @tartesetchipsaide.
  ///
  /// In en, this message translates to:
  /// **'With tally marks, groups apples into a pie, or potatoes into a bag of crisps: 10 in Pomme, 5 in Ram\'s. Off: one icon per apple.'**
  String get tartesetchipsaide;

  /// No description provided for @autresparametres.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get autresparametres;

  /// No description provided for @quiaplot.
  ///
  /// In en, this message translates to:
  /// **'Who has the pile card first?'**
  String get quiaplot;

  /// No description provided for @toucherjoueurplot.
  ///
  /// In en, this message translates to:
  /// **'Tap the player who may take the card on the pile.'**
  String get toucherjoueurplot;

  /// No description provided for @ordreetplot.
  ///
  /// In en, this message translates to:
  /// **'Order and pile'**
  String get ordreetplot;

  /// No description provided for @plot.
  ///
  /// In en, this message translates to:
  /// **'Pile'**
  String get plot;

  /// No description provided for @pinhabituenom.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get pinhabituenom;

  /// No description provided for @pinhabitueaide.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get pinhabitueaide;

  /// No description provided for @pinvainqueurnom.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get pinvainqueurnom;

  /// No description provided for @pinvainqueuraide.
  ///
  /// In en, this message translates to:
  /// **'Games won'**
  String get pinvainqueuraide;

  /// No description provided for @pinenfeunom.
  ///
  /// In en, this message translates to:
  /// **'On fire'**
  String get pinenfeunom;

  /// No description provided for @pinenfeuaide.
  ///
  /// In en, this message translates to:
  /// **'Longest winning streak'**
  String get pinenfeuaide;

  /// No description provided for @pinfidelenom.
  ///
  /// In en, this message translates to:
  /// **'Loyal'**
  String get pinfidelenom;

  /// No description provided for @pinfideleaide.
  ///
  /// In en, this message translates to:
  /// **'Different days with a game'**
  String get pinfideleaide;

  /// No description provided for @pincompagnienom.
  ///
  /// In en, this message translates to:
  /// **'Good company'**
  String get pincompagnienom;

  /// No description provided for @pincompagnieaide.
  ///
  /// In en, this message translates to:
  /// **'Different players met'**
  String get pincompagnieaide;

  /// No description provided for @pintoucheatoutnom.
  ///
  /// In en, this message translates to:
  /// **'All-rounder'**
  String get pintoucheatoutnom;

  /// No description provided for @pintoucheatoutaide.
  ///
  /// In en, this message translates to:
  /// **'Games in each of the four games'**
  String get pintoucheatoutaide;

  /// No description provided for @pinbienvenuenom.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get pinbienvenuenom;

  /// No description provided for @pinbienvenueaide.
  ///
  /// In en, this message translates to:
  /// **'Play your first game'**
  String get pinbienvenueaide;

  /// No description provided for @pingrandchelemnom.
  ///
  /// In en, this message translates to:
  /// **'Grand slam'**
  String get pingrandchelemnom;

  /// No description provided for @pingrandchelemaide.
  ///
  /// In en, this message translates to:
  /// **'Win in each of the four games'**
  String get pingrandchelemaide;

  /// No description provided for @pinmarathonnom.
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get pinmarathonnom;

  /// No description provided for @pinmarathonaide.
  ///
  /// In en, this message translates to:
  /// **'Play five games on the same day'**
  String get pinmarathonaide;

  /// No description provided for @pinbonneanneenom.
  ///
  /// In en, this message translates to:
  /// **'Happy New Year'**
  String get pinbonneanneenom;

  /// No description provided for @pinbonneanneeaide.
  ///
  /// In en, this message translates to:
  /// **'Play on 1 January'**
  String get pinbonneanneeaide;

  /// No description provided for @pinexplorateurnom.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get pinexplorateurnom;

  /// No description provided for @pinexplorateuraide.
  ///
  /// In en, this message translates to:
  /// **'Play five different variants'**
  String get pinexplorateuraide;

  /// No description provided for @pinroijassnom.
  ///
  /// In en, this message translates to:
  /// **'King of Jass'**
  String get pinroijassnom;

  /// No description provided for @pinroijassaide.
  ///
  /// In en, this message translates to:
  /// **'Wins at Jass'**
  String get pinroijassaide;

  /// No description provided for @pinmaitreatoutnom.
  ///
  /// In en, this message translates to:
  /// **'Trump master'**
  String get pinmaitreatoutnom;

  /// No description provided for @pinmaitreatoutaide.
  ///
  /// In en, this message translates to:
  /// **'Times the player chose trump'**
  String get pinmaitreatoutaide;

  /// No description provided for @pinecrasantnom.
  ///
  /// In en, this message translates to:
  /// **'Crushing'**
  String get pinecrasantnom;

  /// No description provided for @pinecrasantaide.
  ///
  /// In en, this message translates to:
  /// **'Wins with twice the points'**
  String get pinecrasantaide;

  /// No description provided for @pinparoletenuenom.
  ///
  /// In en, this message translates to:
  /// **'Promise kept'**
  String get pinparoletenuenom;

  /// No description provided for @pinparoletenueaide.
  ///
  /// In en, this message translates to:
  /// **'Wins at Mise'**
  String get pinparoletenueaide;

  /// No description provided for @pingrossemisenom.
  ///
  /// In en, this message translates to:
  /// **'High bid'**
  String get pingrossemisenom;

  /// No description provided for @pingrossemiseaide.
  ///
  /// In en, this message translates to:
  /// **'Wins with the higher target'**
  String get pingrossemiseaide;

  /// No description provided for @pinsurencherenom.
  ///
  /// In en, this message translates to:
  /// **'Raised stakes'**
  String get pinsurencherenom;

  /// No description provided for @pinsurenchereaide.
  ///
  /// In en, this message translates to:
  /// **'Wins by the larger team above the default target'**
  String get pinsurenchereaide;

  /// No description provided for @pinseulcontretousnom.
  ///
  /// In en, this message translates to:
  /// **'Against all odds'**
  String get pinseulcontretousnom;

  /// No description provided for @pinseulcontretousaide.
  ///
  /// In en, this message translates to:
  /// **'Wins with the smaller team'**
  String get pinseulcontretousaide;

  /// No description provided for @pinmoulinnom.
  ///
  /// In en, this message translates to:
  /// **'Points mill'**
  String get pinmoulinnom;

  /// No description provided for @pinmoulinaide.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get pinmoulinaide;

  /// No description provided for @pingrandegueulenom.
  ///
  /// In en, this message translates to:
  /// **'Big mouth'**
  String get pingrandegueulenom;

  /// No description provided for @pingrandegueuleaide.
  ///
  /// In en, this message translates to:
  /// **'Meld points'**
  String get pingrandegueuleaide;

  /// No description provided for @pinramasseurnom.
  ///
  /// In en, this message translates to:
  /// **'Collector'**
  String get pinramasseurnom;

  /// No description provided for @pinramasseuraide.
  ///
  /// In en, this message translates to:
  /// **'Trick points'**
  String get pinramasseuraide;

  /// No description provided for @pinbuursnom.
  ///
  /// In en, this message translates to:
  /// **'Four Jacks'**
  String get pinbuursnom;

  /// No description provided for @pinbuursaide.
  ///
  /// In en, this message translates to:
  /// **'“Four Jacks (200)” melds'**
  String get pinbuursaide;

  /// No description provided for @pinnellsnom.
  ///
  /// In en, this message translates to:
  /// **'Four Nines'**
  String get pinnellsnom;

  /// No description provided for @pinnellsaide.
  ///
  /// In en, this message translates to:
  /// **'“Four Nines (150)” melds'**
  String get pinnellsaide;

  /// No description provided for @pincarrenom.
  ///
  /// In en, this message translates to:
  /// **'Four of a kind'**
  String get pincarrenom;

  /// No description provided for @pincarreaide.
  ///
  /// In en, this message translates to:
  /// **'Four Aces, Kings, Queens or Tens melds'**
  String get pincarreaide;

  /// No description provided for @pinbellesuitenom.
  ///
  /// In en, this message translates to:
  /// **'Nice run'**
  String get pinbellesuitenom;

  /// No description provided for @pinbellesuiteaide.
  ///
  /// In en, this message translates to:
  /// **'Three cards, fifty and one hundred melds'**
  String get pinbellesuiteaide;

  /// No description provided for @pinstocknom.
  ///
  /// In en, this message translates to:
  /// **'Stöck'**
  String get pinstocknom;

  /// No description provided for @pinstockaide.
  ///
  /// In en, this message translates to:
  /// **'Stöck melds'**
  String get pinstockaide;

  /// No description provided for @pinmatchnom.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get pinmatchnom;

  /// No description provided for @pinmatchaide.
  ///
  /// In en, this message translates to:
  /// **'Matches made'**
  String get pinmatchaide;

  /// No description provided for @pinareboursnom.
  ///
  /// In en, this message translates to:
  /// **'Counter-match'**
  String get pinareboursnom;

  /// No description provided for @pinareboursaide.
  ///
  /// In en, this message translates to:
  /// **'Matches on the opponent\'s trump'**
  String get pinareboursaide;

  /// No description provided for @pinbeauparleurnom.
  ///
  /// In en, this message translates to:
  /// **'Smooth talker'**
  String get pinbeauparleurnom;

  /// No description provided for @pinbeauparleuraide.
  ///
  /// In en, this message translates to:
  /// **'Record: % of points from melds in one game'**
  String get pinbeauparleuraide;

  /// No description provided for @pinsansunmotnom.
  ///
  /// In en, this message translates to:
  /// **'Not a word'**
  String get pinsansunmotnom;

  /// No description provided for @pinsansunmotaide.
  ///
  /// In en, this message translates to:
  /// **'Wins without any team meld'**
  String get pinsansunmotaide;

  /// No description provided for @pinduonom.
  ///
  /// In en, this message translates to:
  /// **'Best duo'**
  String get pinduonom;

  /// No description provided for @pinduoaide.
  ///
  /// In en, this message translates to:
  /// **'Wins in a row with the same teammate'**
  String get pinduoaide;

  /// No description provided for @pinjackpotnom.
  ///
  /// In en, this message translates to:
  /// **'Jackpot'**
  String get pinjackpotnom;

  /// No description provided for @pinjackpotaide.
  ///
  /// In en, this message translates to:
  /// **'Four Jacks and four Nines in the same game'**
  String get pinjackpotaide;

  /// No description provided for @pincollectionnom.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get pincollectionnom;

  /// No description provided for @pincollectionaide.
  ///
  /// In en, this message translates to:
  /// **'Declare all six fours of a kind'**
  String get pincollectionaide;

  /// No description provided for @pinremontadanom.
  ///
  /// In en, this message translates to:
  /// **'Comeback'**
  String get pinremontadanom;

  /// No description provided for @pinremontadaaide.
  ///
  /// In en, this message translates to:
  /// **'Win after trailing by 300 points'**
  String get pinremontadaaide;

  /// No description provided for @pinarcencielnom.
  ///
  /// In en, this message translates to:
  /// **'Rainbow'**
  String get pinarcencielnom;

  /// No description provided for @pinarcencielaide.
  ///
  /// In en, this message translates to:
  /// **'Choose trump in all four suits'**
  String get pinarcencielaide;

  /// No description provided for @pingoliathnom.
  ///
  /// In en, this message translates to:
  /// **'David and Goliath'**
  String get pingoliathnom;

  /// No description provided for @pingoliathaide.
  ///
  /// In en, this message translates to:
  /// **'Win with at least twice the target'**
  String get pingoliathaide;

  /// No description provided for @pinroivergernom.
  ///
  /// In en, this message translates to:
  /// **'King of the orchard'**
  String get pinroivergernom;

  /// No description provided for @pinroivergeraide.
  ///
  /// In en, this message translates to:
  /// **'Wins at Pomme'**
  String get pinroivergeraide;

  /// No description provided for @pincroqueurnom.
  ///
  /// In en, this message translates to:
  /// **'Cruncher'**
  String get pincroqueurnom;

  /// No description provided for @pincroqueuraide.
  ///
  /// In en, this message translates to:
  /// **'Points scored'**
  String get pincroqueuraide;

  /// No description provided for @pincueilleurnom.
  ///
  /// In en, this message translates to:
  /// **'Picker'**
  String get pincueilleurnom;

  /// No description provided for @pincueilleuraide.
  ///
  /// In en, this message translates to:
  /// **'🍎 received'**
  String get pincueilleuraide;

  /// No description provided for @pinsanspepinnom.
  ///
  /// In en, this message translates to:
  /// **'Seedless'**
  String get pinsanspepinnom;

  /// No description provided for @pinsanspepinaide.
  ///
  /// In en, this message translates to:
  /// **'Wins without any 🍎'**
  String get pinsanspepinaide;

  /// No description provided for @pinseulvergernom.
  ///
  /// In en, this message translates to:
  /// **'Alone in the orchard'**
  String get pinseulvergernom;

  /// No description provided for @pinseulvergeraide.
  ///
  /// In en, this message translates to:
  /// **'Win with everyone else at 0 or below'**
  String get pinseulvergeraide;

  /// No description provided for @pinroiramsnom.
  ///
  /// In en, this message translates to:
  /// **'King of Ram\'s'**
  String get pinroiramsnom;

  /// No description provided for @pinroiramsaide.
  ///
  /// In en, this message translates to:
  /// **'Wins at Ram\'s'**
  String get pinroiramsaide;

  /// No description provided for @pinchasseurnom.
  ///
  /// In en, this message translates to:
  /// **'Trick hunter'**
  String get pinchasseurnom;

  /// No description provided for @pinchasseuraide.
  ///
  /// In en, this message translates to:
  /// **'Tricks taken'**
  String get pinchasseuraide;

  /// No description provided for @pinoiseleurnom.
  ///
  /// In en, this message translates to:
  /// **'Bird catcher'**
  String get pinoiseleurnom;

  /// No description provided for @pinoiseleuraide.
  ///
  /// In en, this message translates to:
  /// **'🐦: all five tricks of a round'**
  String get pinoiseleuraide;

  /// No description provided for @pintemerairenom.
  ///
  /// In en, this message translates to:
  /// **'Daredevil'**
  String get pintemerairenom;

  /// No description provided for @pintemeraireaide.
  ///
  /// In en, this message translates to:
  /// **'Blinds taken'**
  String get pintemeraireaide;

  /// No description provided for @pinoiseauaveuglenom.
  ///
  /// In en, this message translates to:
  /// **'Blind bird'**
  String get pinoiseauaveuglenom;

  /// No description provided for @pinoiseauaveugleaide.
  ///
  /// In en, this message translates to:
  /// **'🐦 after taking the blind'**
  String get pinoiseauaveugleaide;

  /// No description provided for @pinprudentnom.
  ///
  /// In en, this message translates to:
  /// **'Cautious'**
  String get pinprudentnom;

  /// No description provided for @pinprudentaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds passed'**
  String get pinprudentaide;

  /// No description provided for @pinvolierenom.
  ///
  /// In en, this message translates to:
  /// **'Aviary'**
  String get pinvolierenom;

  /// No description provided for @pinvoliereaide.
  ///
  /// In en, this message translates to:
  /// **'Three 🐦 in the same game'**
  String get pinvoliereaide;

  /// No description provided for @pinnoctambulenom.
  ///
  /// In en, this message translates to:
  /// **'Night owl'**
  String get pinnoctambulenom;

  /// No description provided for @pinnoctambuleaide.
  ///
  /// In en, this message translates to:
  /// **'Games finished between midnight and 5 am'**
  String get pinnoctambuleaide;

  /// No description provided for @pinpremieraoutnom.
  ///
  /// In en, this message translates to:
  /// **'First of August'**
  String get pinpremieraoutnom;

  /// No description provided for @pinpremieraoutaide.
  ///
  /// In en, this message translates to:
  /// **'Games played on the Swiss National Day'**
  String get pinpremieraoutaide;

  /// No description provided for @pinphotofinishnom.
  ///
  /// In en, this message translates to:
  /// **'Photo finish'**
  String get pinphotofinishnom;

  /// No description provided for @pinphotofinishaide.
  ///
  /// In en, this message translates to:
  /// **'Wins by 10 points or fewer'**
  String get pinphotofinishaide;

  /// No description provided for @pincompotenom.
  ///
  /// In en, this message translates to:
  /// **'Apple sauce'**
  String get pincompotenom;

  /// No description provided for @pincompoteaide.
  ///
  /// In en, this message translates to:
  /// **'Games with five 🍎 or more'**
  String get pincompoteaide;

  /// No description provided for @pinsouszeronom.
  ///
  /// In en, this message translates to:
  /// **'Below zero'**
  String get pinsouszeronom;

  /// No description provided for @pinsouszeroaide.
  ///
  /// In en, this message translates to:
  /// **'Games finished with a negative score'**
  String get pinsouszeroaide;

  /// No description provided for @pinsuperjackpotnom.
  ///
  /// In en, this message translates to:
  /// **'Super Jackpot'**
  String get pinsuperjackpotnom;

  /// No description provided for @pinsuperjackpotaide.
  ///
  /// In en, this message translates to:
  /// **'Four Jacks and four Nines in the same round'**
  String get pinsuperjackpotaide;

  /// No description provided for @pindanslespommesnom.
  ///
  /// In en, this message translates to:
  /// **'Down and out'**
  String get pindanslespommesnom;

  /// No description provided for @pindanslespommesaide.
  ///
  /// In en, this message translates to:
  /// **'Finish at minus the target: −7 for a target of 7'**
  String get pindanslespommesaide;

  /// No description provided for @pinroivergerpatate.
  ///
  /// In en, this message translates to:
  /// **'King of the veg patch'**
  String get pinroivergerpatate;

  /// No description provided for @pincroqueurpatate.
  ///
  /// In en, this message translates to:
  /// **'Chip muncher'**
  String get pincroqueurpatate;

  /// No description provided for @pincueilleurpatate.
  ///
  /// In en, this message translates to:
  /// **'Digger'**
  String get pincueilleurpatate;

  /// No description provided for @pinsanspepinpatate.
  ///
  /// In en, this message translates to:
  /// **'No sprouts'**
  String get pinsanspepinpatate;

  /// No description provided for @pinseulvergerpatate.
  ///
  /// In en, this message translates to:
  /// **'Alone in the veg patch'**
  String get pinseulvergerpatate;

  /// No description provided for @pincompotepatate.
  ///
  /// In en, this message translates to:
  /// **'Mash'**
  String get pincompotepatate;

  /// No description provided for @pindanslespommespatate.
  ///
  /// In en, this message translates to:
  /// **'Mashed'**
  String get pindanslespommespatate;

  /// No description provided for @pins.
  ///
  /// In en, this message translates to:
  /// **'Pins'**
  String get pins;

  /// No description provided for @pinsde.
  ///
  /// In en, this message translates to:
  /// **'{nom}\'s pins'**
  String pinsde(String nom);

  /// No description provided for @pinsobtenus.
  ///
  /// In en, this message translates to:
  /// **'{obtenus} of {total} pins'**
  String pinsobtenus(int obtenus, int total);

  /// No description provided for @pinsaide.
  ///
  /// In en, this message translates to:
  /// **'Tap a pin to see its description.'**
  String get pinsaide;

  /// No description provided for @pinsgeneraux.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get pinsgeneraux;

  /// No description provided for @pinssecrets.
  ///
  /// In en, this message translates to:
  /// **'Secret'**
  String get pinssecrets;

  /// No description provided for @pinsecret.
  ///
  /// In en, this message translates to:
  /// **'Secret pin'**
  String get pinsecret;

  /// No description provided for @pinchoisi.
  ///
  /// In en, this message translates to:
  /// **'Shown next to the name'**
  String get pinchoisi;

  /// No description provided for @niveaumaximum.
  ///
  /// In en, this message translates to:
  /// **'Highest level'**
  String get niveaumaximum;

  /// No description provided for @nouveauxpins.
  ///
  /// In en, this message translates to:
  /// **'New pins'**
  String get nouveauxpins;

  /// No description provided for @pinobtenu.
  ///
  /// In en, this message translates to:
  /// **'{pin} earned ({rarete})'**
  String pinobtenu(String pin, String rarete);

  /// No description provided for @pinniveau.
  ///
  /// In en, this message translates to:
  /// **'{pin}: {niveau} level'**
  String pinniveau(String pin, String niveau);

  /// No description provided for @niveaubois.
  ///
  /// In en, this message translates to:
  /// **'wood'**
  String get niveaubois;

  /// No description provided for @niveaualu.
  ///
  /// In en, this message translates to:
  /// **'aluminium'**
  String get niveaualu;

  /// No description provided for @niveaubronze.
  ///
  /// In en, this message translates to:
  /// **'bronze'**
  String get niveaubronze;

  /// No description provided for @niveauargent.
  ///
  /// In en, this message translates to:
  /// **'silver'**
  String get niveauargent;

  /// No description provided for @niveauor.
  ///
  /// In en, this message translates to:
  /// **'gold'**
  String get niveauor;

  /// No description provided for @niveausilicium.
  ///
  /// In en, this message translates to:
  /// **'silicon'**
  String get niveausilicium;

  /// No description provided for @niveaurubis.
  ///
  /// In en, this message translates to:
  /// **'ruby'**
  String get niveaurubis;

  /// No description provided for @niveaudiamant.
  ///
  /// In en, this message translates to:
  /// **'diamond'**
  String get niveaudiamant;

  /// No description provided for @pinsjoueurs.
  ///
  /// In en, this message translates to:
  /// **'Player pins'**
  String get pinsjoueurs;

  /// No description provided for @pinsjoueursaide.
  ///
  /// In en, this message translates to:
  /// **'Pins shown next to the names, with new ones announced on the home page. Off: they can still be seen on the Players page by tapping a player.'**
  String get pinsjoueursaide;

  /// No description provided for @nombrepins.
  ///
  /// In en, this message translates to:
  /// **'Pins next to the name'**
  String get nombrepins;

  /// No description provided for @nombrepinsaide.
  ///
  /// In en, this message translates to:
  /// **'The others are summed up as “+N”'**
  String get nombrepinsaide;

  /// No description provided for @pinportemalheurnom.
  ///
  /// In en, this message translates to:
  /// **'Jinx'**
  String get pinportemalheurnom;

  /// No description provided for @pinportemalheuraide.
  ///
  /// In en, this message translates to:
  /// **'Games lost'**
  String get pinportemalheuraide;

  /// No description provided for @pinventtournenom.
  ///
  /// In en, this message translates to:
  /// **'The tide turns'**
  String get pinventtournenom;

  /// No description provided for @pinventtourneaide.
  ///
  /// In en, this message translates to:
  /// **'Win right after three losses in a row'**
  String get pinventtourneaide;

  /// No description provided for @pinbetenoirenom.
  ///
  /// In en, this message translates to:
  /// **'Nemesis'**
  String get pinbetenoirenom;

  /// No description provided for @pinbetenoireaide.
  ///
  /// In en, this message translates to:
  /// **'Wins against the same opponent'**
  String get pinbetenoireaide;

  /// No description provided for @pingrandetableenom.
  ///
  /// In en, this message translates to:
  /// **'Full table'**
  String get pingrandetableenom;

  /// No description provided for @pingrandetableeaide.
  ///
  /// In en, this message translates to:
  /// **'Games with six or more players'**
  String get pingrandetableeaide;

  /// No description provided for @pintournoinom.
  ///
  /// In en, this message translates to:
  /// **'Tournament'**
  String get pintournoinom;

  /// No description provided for @pintournoiaide.
  ///
  /// In en, this message translates to:
  /// **'Record: wins on the same day'**
  String get pintournoiaide;

  /// No description provided for @pinweekendnom.
  ///
  /// In en, this message translates to:
  /// **'Game weekend'**
  String get pinweekendnom;

  /// No description provided for @pinweekendaide.
  ///
  /// In en, this message translates to:
  /// **'Games played on a Saturday or Sunday'**
  String get pinweekendaide;

  /// No description provided for @pinanciennom.
  ///
  /// In en, this message translates to:
  /// **'Veteran'**
  String get pinanciennom;

  /// No description provided for @pinancienaide.
  ///
  /// In en, this message translates to:
  /// **'Months between the first and the latest game'**
  String get pinancienaide;

  /// No description provided for @pinhoteparfaitnom.
  ///
  /// In en, this message translates to:
  /// **'Perfect host'**
  String get pinhoteparfaitnom;

  /// No description provided for @pinhoteparfaitaide.
  ///
  /// In en, this message translates to:
  /// **'Games played with guests'**
  String get pinhoteparfaitaide;

  /// No description provided for @pinquatresaisonsnom.
  ///
  /// In en, this message translates to:
  /// **'Four seasons'**
  String get pinquatresaisonsnom;

  /// No description provided for @pinquatresaisonsaide.
  ///
  /// In en, this message translates to:
  /// **'Play in spring, summer, autumn and winter'**
  String get pinquatresaisonsaide;

  /// No description provided for @pintouteanneenom.
  ///
  /// In en, this message translates to:
  /// **'All year round'**
  String get pintouteanneenom;

  /// No description provided for @pintouteanneeaide.
  ///
  /// In en, this message translates to:
  /// **'Play in each of the twelve months'**
  String get pintouteanneeaide;

  /// No description provided for @pinleretournom.
  ///
  /// In en, this message translates to:
  /// **'The comeback'**
  String get pinleretournom;

  /// No description provided for @pinleretouraide.
  ///
  /// In en, this message translates to:
  /// **'Play again after six months without a game'**
  String get pinleretouraide;

  /// No description provided for @pinmenucompletnom.
  ///
  /// In en, this message translates to:
  /// **'Full menu'**
  String get pinmenucompletnom;

  /// No description provided for @pinmenucompletaide.
  ///
  /// In en, this message translates to:
  /// **'Play all four games on the same day'**
  String get pinmenucompletaide;

  /// No description provided for @pinpartieexpressnom.
  ///
  /// In en, this message translates to:
  /// **'Express game'**
  String get pinpartieexpressnom;

  /// No description provided for @pinpartieexpressaide.
  ///
  /// In en, this message translates to:
  /// **'Finish a game in under ten minutes, with the usual target or higher'**
  String get pinpartieexpressaide;

  /// No description provided for @pinchampiontitrenom.
  ///
  /// In en, this message translates to:
  /// **'Defending champion'**
  String get pinchampiontitrenom;

  /// No description provided for @pinchampiontitreaide.
  ///
  /// In en, this message translates to:
  /// **'Win a game, then its rematch'**
  String get pinchampiontitreaide;

  /// No description provided for @pinheurerevanchenom.
  ///
  /// In en, this message translates to:
  /// **'Payback time'**
  String get pinheurerevanchenom;

  /// No description provided for @pinheurerevancheaide.
  ///
  /// In en, this message translates to:
  /// **'Lose a game, then win the rematch'**
  String get pinheurerevancheaide;

  /// No description provided for @pinmarathoniennom.
  ///
  /// In en, this message translates to:
  /// **'Long-distance runner'**
  String get pinmarathoniennom;

  /// No description provided for @pinmarathonienaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds played'**
  String get pinmarathonienaide;

  /// No description provided for @pintourdefolienom.
  ///
  /// In en, this message translates to:
  /// **'Crazy round'**
  String get pintourdefolienom;

  /// No description provided for @pintourdefolieaide.
  ///
  /// In en, this message translates to:
  /// **'Record: team points in one round, melds included'**
  String get pintourdefolieaide;

  /// No description provided for @pincoudeacoudenom.
  ///
  /// In en, this message translates to:
  /// **'Neck and neck'**
  String get pincoudeacoudenom;

  /// No description provided for @pincoudeacoudeaide.
  ///
  /// In en, this message translates to:
  /// **'Wins after five or more lead changes'**
  String get pincoudeacoudeaide;

  /// No description provided for @pinatoutpiquenom.
  ///
  /// In en, this message translates to:
  /// **'Spade work'**
  String get pinatoutpiquenom;

  /// No description provided for @pinatoutpiqueaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds played with spades as trump'**
  String get pinatoutpiqueaide;

  /// No description provided for @pinatoutcoeurnom.
  ///
  /// In en, this message translates to:
  /// **'Heartthrob'**
  String get pinatoutcoeurnom;

  /// No description provided for @pinatoutcoeuraide.
  ///
  /// In en, this message translates to:
  /// **'Rounds played with hearts as trump'**
  String get pinatoutcoeuraide;

  /// No description provided for @pinatouttreflenom.
  ///
  /// In en, this message translates to:
  /// **'In clover'**
  String get pinatouttreflenom;

  /// No description provided for @pinatouttrefleaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds played with clubs as trump'**
  String get pinatouttrefleaide;

  /// No description provided for @pinatoutcarreaunom.
  ///
  /// In en, this message translates to:
  /// **'Rough diamond'**
  String get pinatoutcarreaunom;

  /// No description provided for @pinatoutcarreauaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds played with diamonds as trump'**
  String get pinatoutcarreauaide;

  /// No description provided for @pinquatreasnom.
  ///
  /// In en, this message translates to:
  /// **'Four Aces'**
  String get pinquatreasnom;

  /// No description provided for @pinquatreasaide.
  ///
  /// In en, this message translates to:
  /// **'“Four Aces (100)” melds'**
  String get pinquatreasaide;

  /// No description provided for @pinpluieannoncesnom.
  ///
  /// In en, this message translates to:
  /// **'Shower of melds'**
  String get pinpluieannoncesnom;

  /// No description provided for @pinpluieannoncesaide.
  ///
  /// In en, this message translates to:
  /// **'Record: melds per round, in a game of six rounds or more'**
  String get pinpluieannoncesaide;

  /// No description provided for @pinmainsurenom.
  ///
  /// In en, this message translates to:
  /// **'Safe hands'**
  String get pinmainsurenom;

  /// No description provided for @pinmainsureaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds with more trick points than the other team when the player chose trump'**
  String get pinmainsureaide;

  /// No description provided for @pindoublepiquenom.
  ///
  /// In en, this message translates to:
  /// **'Double spades'**
  String get pindoublepiquenom;

  /// No description provided for @pindoublepiqueaide.
  ///
  /// In en, this message translates to:
  /// **'Wins with the double spades variant'**
  String get pindoublepiqueaide;

  /// No description provided for @pintrionom.
  ///
  /// In en, this message translates to:
  /// **'Trio'**
  String get pintrionom;

  /// No description provided for @pintrioaide.
  ///
  /// In en, this message translates to:
  /// **'Wins in a team of three players'**
  String get pintrioaide;

  /// No description provided for @pinmaitrevariantesnom.
  ///
  /// In en, this message translates to:
  /// **'Master of variants'**
  String get pinmaitrevariantesnom;

  /// No description provided for @pinmaitrevariantesaide.
  ///
  /// In en, this message translates to:
  /// **'Win with every Jass variant'**
  String get pinmaitrevariantesaide;

  /// No description provided for @pingratuitnom.
  ///
  /// In en, this message translates to:
  /// **'It\'s free'**
  String get pingratuitnom;

  /// No description provided for @pingratuitaide.
  ///
  /// In en, this message translates to:
  /// **'Wins with the smaller team and half the other target or less'**
  String get pingratuitaide;

  /// No description provided for @pinambitionnom.
  ///
  /// In en, this message translates to:
  /// **'Ambition'**
  String get pinambitionnom;

  /// No description provided for @pinambitionaide.
  ///
  /// In en, this message translates to:
  /// **'Record: highest target achieved in a win'**
  String get pinambitionaide;

  /// No description provided for @pintoutpuissantnom.
  ///
  /// In en, this message translates to:
  /// **'Almighty'**
  String get pintoutpuissantnom;

  /// No description provided for @pintoutpuissantaide.
  ///
  /// In en, this message translates to:
  /// **'Three matches in the same game'**
  String get pintoutpuissantaide;

  /// No description provided for @pincoupdoublenom.
  ///
  /// In en, this message translates to:
  /// **'Double strike'**
  String get pincoupdoublenom;

  /// No description provided for @pincoupdoubleaide.
  ///
  /// In en, this message translates to:
  /// **'Two matches in a row'**
  String get pincoupdoubleaide;

  /// No description provided for @pinfidelecouleurnom.
  ///
  /// In en, this message translates to:
  /// **'True to its suit'**
  String get pinfidelecouleurnom;

  /// No description provided for @pinfidelecouleuraide.
  ///
  /// In en, this message translates to:
  /// **'The team chooses the same trump suit five times in one game'**
  String get pinfidelecouleuraide;

  /// No description provided for @pincourroyalenom.
  ///
  /// In en, this message translates to:
  /// **'Royal court'**
  String get pincourroyalenom;

  /// No description provided for @pincourroyaleaide.
  ///
  /// In en, this message translates to:
  /// **'Four Kings and four Queens in the same game'**
  String get pincourroyaleaide;

  /// No description provided for @pinmalgretoutnom.
  ///
  /// In en, this message translates to:
  /// **'Against all odds'**
  String get pinmalgretoutnom;

  /// No description provided for @pinmalgretoutaide.
  ///
  /// In en, this message translates to:
  /// **'Wins with three 🍎 or more'**
  String get pinmalgretoutaide;

  /// No description provided for @pinpodiumnom.
  ///
  /// In en, this message translates to:
  /// **'Podium'**
  String get pinpodiumnom;

  /// No description provided for @pinpodiumaide.
  ///
  /// In en, this message translates to:
  /// **'Finish in the top three with four or more players'**
  String get pinpodiumaide;

  /// No description provided for @pinvergersauvagenom.
  ///
  /// In en, this message translates to:
  /// **'Wild orchard'**
  String get pinvergersauvagenom;

  /// No description provided for @pinvergersauvageaide.
  ///
  /// In en, this message translates to:
  /// **'Win with every Pomme variant'**
  String get pinvergersauvageaide;

  /// No description provided for @pincroquelavienom.
  ///
  /// In en, this message translates to:
  /// **'Zest for life'**
  String get pincroquelavienom;

  /// No description provided for @pincroquelavieaide.
  ///
  /// In en, this message translates to:
  /// **'Three points in a row without another player scoring'**
  String get pincroquelavieaide;

  /// No description provided for @pinremonteevergernom.
  ///
  /// In en, this message translates to:
  /// **'Back up the tree'**
  String get pinremonteevergernom;

  /// No description provided for @pinremonteevergeraide.
  ///
  /// In en, this message translates to:
  /// **'Win after dropping below zero'**
  String get pinremonteevergeraide;

  /// No description provided for @pinaveuglebonnom.
  ///
  /// In en, this message translates to:
  /// **'Blind but good'**
  String get pinaveuglebonnom;

  /// No description provided for @pinaveuglebonaide.
  ///
  /// In en, this message translates to:
  /// **'Take the blind and score a point in the same round'**
  String get pinaveuglebonaide;

  /// No description provided for @pindonneurchanceuxnom.
  ///
  /// In en, this message translates to:
  /// **'Lucky dealer'**
  String get pindonneurchanceuxnom;

  /// No description provided for @pindonneurchanceuxaide.
  ///
  /// In en, this message translates to:
  /// **'Tricks taken while holding the pile card'**
  String get pindonneurchanceuxaide;

  /// No description provided for @pinpanierpercenom.
  ///
  /// In en, this message translates to:
  /// **'Leaky basket'**
  String get pinpanierpercenom;

  /// No description provided for @pinpanierperceaide.
  ///
  /// In en, this message translates to:
  /// **'🍎 received at Ram\'s'**
  String get pinpanierperceaide;

  /// No description provided for @pinsansfautenom.
  ///
  /// In en, this message translates to:
  /// **'Flawless'**
  String get pinsansfautenom;

  /// No description provided for @pinsansfauteaide.
  ///
  /// In en, this message translates to:
  /// **'Win without any 🍎'**
  String get pinsansfauteaide;

  /// No description provided for @pintetebruleenom.
  ///
  /// In en, this message translates to:
  /// **'Daredevil'**
  String get pintetebruleenom;

  /// No description provided for @pintetebruleeaide.
  ///
  /// In en, this message translates to:
  /// **'Win without ever passing'**
  String get pintetebruleeaide;

  /// No description provided for @pinjustecomptenom.
  ///
  /// In en, this message translates to:
  /// **'Spot on'**
  String get pinjustecomptenom;

  /// No description provided for @pinjustecompteaide.
  ///
  /// In en, this message translates to:
  /// **'Win with exactly the target'**
  String get pinjustecompteaide;

  /// No description provided for @pinlevetotnom.
  ///
  /// In en, this message translates to:
  /// **'Early bird'**
  String get pinlevetotnom;

  /// No description provided for @pinlevetotaide.
  ///
  /// In en, this message translates to:
  /// **'Games finished between 5 and 8 am'**
  String get pinlevetotaide;

  /// No description provided for @pinsouslesapinnom.
  ///
  /// In en, this message translates to:
  /// **'Under the tree'**
  String get pinsouslesapinnom;

  /// No description provided for @pinsouslesapinaide.
  ///
  /// In en, this message translates to:
  /// **'Play on 24 or 25 December'**
  String get pinsouslesapinaide;

  /// No description provided for @pinbissextilenom.
  ///
  /// In en, this message translates to:
  /// **'Leap day'**
  String get pinbissextilenom;

  /// No description provided for @pinbissextileaide.
  ///
  /// In en, this message translates to:
  /// **'Play on 29 February'**
  String get pinbissextileaide;

  /// No description provided for @pinnuitblanchenom.
  ///
  /// In en, this message translates to:
  /// **'Sleepless night'**
  String get pinnuitblanchenom;

  /// No description provided for @pinnuitblancheaide.
  ///
  /// In en, this message translates to:
  /// **'Play a game lasting over three hours'**
  String get pinnuitblancheaide;

  /// No description provided for @pinbredouillenom.
  ///
  /// In en, this message translates to:
  /// **'Empty-handed'**
  String get pinbredouillenom;

  /// No description provided for @pinbredouilleaide.
  ///
  /// In en, this message translates to:
  /// **'Matches conceded'**
  String get pinbredouilleaide;

  /// No description provided for @pinzeropointenom.
  ///
  /// In en, this message translates to:
  /// **'Big fat zero'**
  String get pinzeropointenom;

  /// No description provided for @pinzeropointeaide.
  ///
  /// In en, this message translates to:
  /// **'Losses without any team meld'**
  String get pinzeropointeaide;

  /// No description provided for @pintropgourmandnom.
  ///
  /// In en, this message translates to:
  /// **'Too greedy'**
  String get pintropgourmandnom;

  /// No description provided for @pintropgourmandaide.
  ///
  /// In en, this message translates to:
  /// **'Miss your own target'**
  String get pintropgourmandaide;

  /// No description provided for @pindernierclassenom.
  ///
  /// In en, this message translates to:
  /// **'Bottom of the class'**
  String get pindernierclassenom;

  /// No description provided for @pindernierclasseaide.
  ///
  /// In en, this message translates to:
  /// **'Finish last'**
  String get pindernierclasseaide;

  /// No description provided for @pincasedepartnom.
  ///
  /// In en, this message translates to:
  /// **'Back to square one'**
  String get pincasedepartnom;

  /// No description provided for @pincasedepartaide.
  ///
  /// In en, this message translates to:
  /// **'Finish with exactly zero points'**
  String get pincasedepartaide;

  /// No description provided for @pinblindrateenom.
  ///
  /// In en, this message translates to:
  /// **'Blind fail'**
  String get pinblindrateenom;

  /// No description provided for @pinblindrateeaide.
  ///
  /// In en, this message translates to:
  /// **'Games with four or more blinds taken, all without a single trick'**
  String get pinblindrateeaide;

  /// No description provided for @pinpoulemouilleenom.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get pinpoulemouilleenom;

  /// No description provided for @pinpoulemouilleeaide.
  ///
  /// In en, this message translates to:
  /// **'Pass five rounds in a row'**
  String get pinpoulemouilleeaide;

  /// No description provided for @pinvergersauvagepatate.
  ///
  /// In en, this message translates to:
  /// **'Wild veg patch'**
  String get pinvergersauvagepatate;

  /// No description provided for @pinremonteevergerpatate.
  ///
  /// In en, this message translates to:
  /// **'Back out of the ground'**
  String get pinremonteevergerpatate;

  /// No description provided for @chibrer.
  ///
  /// In en, this message translates to:
  /// **'Pass on'**
  String get chibrer;

  /// No description provided for @chibreraide.
  ///
  /// In en, this message translates to:
  /// **'Let the teammate choose trump'**
  String get chibreraide;

  /// No description provided for @chibrepar.
  ///
  /// In en, this message translates to:
  /// **'passed on by {noms}'**
  String chibrepar(String noms);

  /// No description provided for @quiaprisblind.
  ///
  /// In en, this message translates to:
  /// **'Who took the blind?'**
  String get quiaprisblind;

  /// No description provided for @personne.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get personne;

  /// No description provided for @blindprisepersonne.
  ///
  /// In en, this message translates to:
  /// **'Blind: nobody'**
  String get blindprisepersonne;

  /// No description provided for @blindprisepar.
  ///
  /// In en, this message translates to:
  /// **'Blind taken: {noms}'**
  String blindprisepar(String noms);

  /// No description provided for @blindobligatoire.
  ///
  /// In en, this message translates to:
  /// **'Blind required'**
  String get blindobligatoire;

  /// No description provided for @blindobligatoireaide.
  ///
  /// In en, this message translates to:
  /// **'You must say who took the blind, or nobody, before going to the next round. Only when the blind is tracked.'**
  String get blindobligatoireaide;

  /// No description provided for @revanchede.
  ///
  /// In en, this message translates to:
  /// **'Rematch of “{partie}” ({date})'**
  String revanchede(String partie, String date);

  /// No description provided for @revanchesupprimee.
  ///
  /// In en, this message translates to:
  /// **'Rematch of a deleted game'**
  String get revanchesupprimee;

  /// No description provided for @dureepartie.
  ///
  /// In en, this message translates to:
  /// **'Duration: {duree}'**
  String dureepartie(String duree);

  /// No description provided for @pinpatatechaudenom.
  ///
  /// In en, this message translates to:
  /// **'Hot potato'**
  String get pinpatatechaudenom;

  /// No description provided for @pinpatatechaudeaide.
  ///
  /// In en, this message translates to:
  /// **'Times the player passed on trump'**
  String get pinpatatechaudeaide;

  /// No description provided for @pincadeauempoisonnenom.
  ///
  /// In en, this message translates to:
  /// **'Poisoned gift'**
  String get pincadeauempoisonnenom;

  /// No description provided for @pincadeauempoisonneaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds lost after passing on trump'**
  String get pincadeauempoisonneaide;

  /// No description provided for @pinconfianceaveuglenom.
  ///
  /// In en, this message translates to:
  /// **'Blind trust'**
  String get pinconfianceaveuglenom;

  /// No description provided for @pinconfianceaveugleaide.
  ///
  /// In en, this message translates to:
  /// **'Rounds won after passing on trump'**
  String get pinconfianceaveugleaide;

  /// No description provided for @pinsauveurnom.
  ///
  /// In en, this message translates to:
  /// **'Saviour'**
  String get pinsauveurnom;

  /// No description provided for @pinsauveuraide.
  ///
  /// In en, this message translates to:
  /// **'Matches made after trump was passed on to the player'**
  String get pinsauveuraide;

  /// No description provided for @pintoujoursmoinom.
  ///
  /// In en, this message translates to:
  /// **'Always me'**
  String get pintoujoursmoinom;

  /// No description provided for @pintoujoursmoiaide.
  ///
  /// In en, this message translates to:
  /// **'Win while choosing every trump of the team, at least three times'**
  String get pintoujoursmoiaide;

  /// No description provided for @pindoublechibrenom.
  ///
  /// In en, this message translates to:
  /// **'Double pass'**
  String get pindoublechibrenom;

  /// No description provided for @pindoublechibreaide.
  ///
  /// In en, this message translates to:
  /// **'Pass on trump in a round where the team passes twice'**
  String get pindoublechibreaide;

  /// No description provided for @pinjamaisdeuxnom.
  ///
  /// In en, this message translates to:
  /// **'Third time lucky'**
  String get pinjamaisdeuxnom;

  /// No description provided for @pinjamaisdeuxaide.
  ///
  /// In en, this message translates to:
  /// **'Win a game and both of its rematches'**
  String get pinjamaisdeuxaide;

  /// No description provided for @pinencoreunenom.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get pinencoreunenom;

  /// No description provided for @pinencoreuneaide.
  ///
  /// In en, this message translates to:
  /// **'Five rematches in a row on the same evening'**
  String get pinencoreuneaide;

  /// No description provided for @pinrancuniernom.
  ///
  /// In en, this message translates to:
  /// **'Grudge holder'**
  String get pinrancuniernom;

  /// No description provided for @pinrancunieraide.
  ///
  /// In en, this message translates to:
  /// **'Games that are rematches'**
  String get pinrancunieraide;

  /// No description provided for @pinretournementnom.
  ///
  /// In en, this message translates to:
  /// **'Turnaround'**
  String get pinretournementnom;

  /// No description provided for @pinretournementaide.
  ///
  /// In en, this message translates to:
  /// **'Lose two games, then win the second rematch'**
  String get pinretournementaide;

  /// No description provided for @pinvainqueureclairnom.
  ///
  /// In en, this message translates to:
  /// **'Lightning winner'**
  String get pinvainqueureclairnom;

  /// No description provided for @pinvainqueureclairaide.
  ///
  /// In en, this message translates to:
  /// **'Express games won'**
  String get pinvainqueureclairaide;

  /// No description provided for @pinreflexenom.
  ///
  /// In en, this message translates to:
  /// **'Quick reflexes'**
  String get pinreflexenom;

  /// No description provided for @pinreflexeaide.
  ///
  /// In en, this message translates to:
  /// **'A round in under 30 seconds'**
  String get pinreflexeaide;

  /// No description provided for @pinescargotnom.
  ///
  /// In en, this message translates to:
  /// **'Snail'**
  String get pinescargotnom;

  /// No description provided for @pinescargotaide.
  ///
  /// In en, this message translates to:
  /// **'A round lasting over twenty minutes without leaving the game'**
  String get pinescargotaide;

  /// No description provided for @pinpausefonduenom.
  ///
  /// In en, this message translates to:
  /// **'Fondue break'**
  String get pinpausefonduenom;

  /// No description provided for @pinpausefondueaide.
  ///
  /// In en, this message translates to:
  /// **'Games resumed after more than an hour'**
  String get pinpausefondueaide;

  /// No description provided for @pinfeuilletonnom.
  ///
  /// In en, this message translates to:
  /// **'Serial'**
  String get pinfeuilletonnom;

  /// No description provided for @pinfeuilletonaide.
  ///
  /// In en, this message translates to:
  /// **'Finish a game started the day before or earlier'**
  String get pinfeuilletonaide;

  /// No description provided for @pincentheuresnom.
  ///
  /// In en, this message translates to:
  /// **'Hundred hours'**
  String get pincentheuresnom;

  /// No description provided for @pincentheuresaide.
  ///
  /// In en, this message translates to:
  /// **'Total hours played'**
  String get pincentheuresaide;

  /// No description provided for @pinsaintnicolasnom.
  ///
  /// In en, this message translates to:
  /// **'Saint Nicholas'**
  String get pinsaintnicolasnom;

  /// No description provided for @pinsaintnicolasaide.
  ///
  /// In en, this message translates to:
  /// **'Play on 6 December'**
  String get pinsaintnicolasaide;

  /// No description provided for @pincarnavalnom.
  ///
  /// In en, this message translates to:
  /// **'Carnival'**
  String get pincarnavalnom;

  /// No description provided for @pincarnavalaide.
  ///
  /// In en, this message translates to:
  /// **'Play on Shrove Tuesday'**
  String get pincarnavalaide;

  /// No description provided for @pinjeunefederalnom.
  ///
  /// In en, this message translates to:
  /// **'Federal fast'**
  String get pinjeunefederalnom;

  /// No description provided for @pinjeunefederalaide.
  ///
  /// In en, this message translates to:
  /// **'Play on the third Sunday of September'**
  String get pinjeunefederalaide;

  /// No description provided for @pinreveillonnom.
  ///
  /// In en, this message translates to:
  /// **'New Year\'s Eve'**
  String get pinreveillonnom;

  /// No description provided for @pinreveillonaide.
  ///
  /// In en, this message translates to:
  /// **'Game started on 31 December and finished on 1 January'**
  String get pinreveillonaide;

  /// No description provided for @pinpoissonavrilnom.
  ///
  /// In en, this message translates to:
  /// **'April fool'**
  String get pinpoissonavrilnom;

  /// No description provided for @pinpoissonavrilaide.
  ///
  /// In en, this message translates to:
  /// **'Play on 1 April'**
  String get pinpoissonavrilaide;

  /// No description provided for @pininseparablesnom.
  ///
  /// In en, this message translates to:
  /// **'Inseparable'**
  String get pininseparablesnom;

  /// No description provided for @pininseparablesaide.
  ///
  /// In en, this message translates to:
  /// **'Games on the same team as the same player'**
  String get pininseparablesaide;

  /// No description provided for @pinfreresennemisnom.
  ///
  /// In en, this message translates to:
  /// **'Frenemies'**
  String get pinfreresennemisnom;

  /// No description provided for @pinfreresennemisaide.
  ///
  /// In en, this message translates to:
  /// **'Win with a player, then against them, on the same day'**
  String get pinfreresennemisaide;

  /// No description provided for @pintourdetablenom.
  ///
  /// In en, this message translates to:
  /// **'Round the table'**
  String get pintourdetablenom;

  /// No description provided for @pintourdetableaide.
  ///
  /// In en, this message translates to:
  /// **'Win with five different teammates'**
  String get pintourdetableaide;

  /// No description provided for @pinbizuteurnom.
  ///
  /// In en, this message translates to:
  /// **'Initiation'**
  String get pinbizuteurnom;

  /// No description provided for @pinbizuteuraide.
  ///
  /// In en, this message translates to:
  /// **'Wins against a player in their very first game'**
  String get pinbizuteuraide;

  /// No description provided for @pinpresquenom.
  ///
  /// In en, this message translates to:
  /// **'So close'**
  String get pinpresquenom;

  /// No description provided for @pinpresqueaide.
  ///
  /// In en, this message translates to:
  /// **'Losses by 10 points or fewer'**
  String get pinpresqueaide;

  /// No description provided for @pinnoyenom.
  ///
  /// In en, this message translates to:
  /// **'Drowned'**
  String get pinnoyenom;

  /// No description provided for @pinnoyeaide.
  ///
  /// In en, this message translates to:
  /// **'Losses with less than half the opponent\'s points'**
  String get pinnoyeaide;

  /// No description provided for @pinpainsecnom.
  ///
  /// In en, this message translates to:
  /// **'Dry bread'**
  String get pinpainsecnom;

  /// No description provided for @pinpainsecaide.
  ///
  /// In en, this message translates to:
  /// **'Five rounds in a row under 40 trick points'**
  String get pinpainsecaide;

  /// No description provided for @pinmauvaisjournom.
  ///
  /// In en, this message translates to:
  /// **'Bad day'**
  String get pinmauvaisjournom;

  /// No description provided for @pinmauvaisjouraide.
  ///
  /// In en, this message translates to:
  /// **'Five losses on the same day'**
  String get pinmauvaisjouraide;

  /// No description provided for @pinfestivalnom.
  ///
  /// In en, this message translates to:
  /// **'Festival'**
  String get pinfestivalnom;

  /// No description provided for @pinfestivalaide.
  ///
  /// In en, this message translates to:
  /// **'Four team melds in the same round'**
  String get pinfestivalaide;

  /// No description provided for @pinmetronomenom.
  ///
  /// In en, this message translates to:
  /// **'Metronome'**
  String get pinmetronomenom;

  /// No description provided for @pinmetronomeaide.
  ///
  /// In en, this message translates to:
  /// **'Win every round of a game, at least five'**
  String get pinmetronomeaide;

  /// No description provided for @pinfinalenom.
  ///
  /// In en, this message translates to:
  /// **'Grand finale'**
  String get pinfinalenom;

  /// No description provided for @pinfinaleaide.
  ///
  /// In en, this message translates to:
  /// **'Win the game with a match'**
  String get pinfinaleaide;

  /// No description provided for @pinpileobjectifnom.
  ///
  /// In en, this message translates to:
  /// **'Right on target'**
  String get pinpileobjectifnom;

  /// No description provided for @pinpileobjectifaide.
  ///
  /// In en, this message translates to:
  /// **'Finish with exactly the target'**
  String get pinpileobjectifaide;

  /// No description provided for @pinvoixequipenom.
  ///
  /// In en, this message translates to:
  /// **'Voice of the team'**
  String get pinvoixequipenom;

  /// No description provided for @pinvoixequipeaide.
  ///
  /// In en, this message translates to:
  /// **'Ten melds declared by the player'**
  String get pinvoixequipeaide;

  /// No description provided for @pinbuursieclenom.
  ///
  /// In en, this message translates to:
  /// **'Jacks of the century'**
  String get pinbuursieclenom;

  /// No description provided for @pinbuursiecleaide.
  ///
  /// In en, this message translates to:
  /// **'Hold all four Jacks'**
  String get pinbuursiecleaide;

  /// No description provided for @pindernierplinom.
  ///
  /// In en, this message translates to:
  /// **'Last trick'**
  String get pindernierplinom;

  /// No description provided for @pindernierpliaide.
  ///
  /// In en, this message translates to:
  /// **'Last tricks won by the team'**
  String get pindernierpliaide;

  /// No description provided for @pinglobetrotteurnom.
  ///
  /// In en, this message translates to:
  /// **'Globetrotter'**
  String get pinglobetrotteurnom;

  /// No description provided for @pinglobetrotteuraide.
  ///
  /// In en, this message translates to:
  /// **'Places where the player has played, with place recording on'**
  String get pinglobetrotteuraide;

  /// No description provided for @raretecommun.
  ///
  /// In en, this message translates to:
  /// **'common'**
  String get raretecommun;

  /// No description provided for @rareterare.
  ///
  /// In en, this message translates to:
  /// **'rare'**
  String get rareterare;

  /// No description provided for @rareteepique.
  ///
  /// In en, this message translates to:
  /// **'epic'**
  String get rareteepique;

  /// No description provided for @raretelegendaire.
  ///
  /// In en, this message translates to:
  /// **'legendary'**
  String get raretelegendaire;

  /// No description provided for @poisson.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get poisson;

  /// No description provided for @poissondavril.
  ///
  /// In en, this message translates to:
  /// **'April fool!'**
  String get poissondavril;

  /// No description provided for @passer.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get passer;

  /// No description provided for @quiannonce.
  ///
  /// In en, this message translates to:
  /// **'Who declared it?'**
  String get quiannonce;

  /// No description provided for @dernierplide.
  ///
  /// In en, this message translates to:
  /// **'Last trick: {nom}'**
  String dernierplide(String nom);

  /// No description provided for @demandenoms.
  ///
  /// In en, this message translates to:
  /// **'Melds and last trick'**
  String get demandenoms;

  /// No description provided for @demandenomsaide.
  ///
  /// In en, this message translates to:
  /// **'Ask which player declared a meld, and show a “Last trick” button for each team.'**
  String get demandenomsaide;

  /// No description provided for @jamais.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get jamais;

  /// No description provided for @facultatif.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get facultatif;

  /// No description provided for @cartedesparties.
  ///
  /// In en, this message translates to:
  /// **'Map of games'**
  String get cartedesparties;

  /// No description provided for @enregistrerlieux.
  ///
  /// In en, this message translates to:
  /// **'Record where games are played'**
  String get enregistrerlieux;

  /// No description provided for @enregistrerlieuxaide.
  ///
  /// In en, this message translates to:
  /// **'The position is kept with the game, for the map (in the statistics) and the Globetrotter pin. Internet is only used to show the map, provided by OpenStreetMap.'**
  String get enregistrerlieuxaide;

  /// No description provided for @positionrefusee.
  ///
  /// In en, this message translates to:
  /// **'Position denied: allow it for the app in the phone settings.'**
  String get positionrefusee;

  /// No description provided for @positioneteinte.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s location is off: turn it on, then try again.'**
  String get positioneteinte;

  /// No description provided for @aucunlieu.
  ///
  /// In en, this message translates to:
  /// **'No places yet. The next finished game will appear here.'**
  String get aucunlieu;

  /// No description provided for @aucunlieudesactive.
  ///
  /// In en, this message translates to:
  /// **'No places yet. Turn on “Record where games are played” in the settings, under “Advanced”.'**
  String get aucunlieudesactive;

  /// No description provided for @lieunumero.
  ///
  /// In en, this message translates to:
  /// **'Place {numero}'**
  String lieunumero(int numero);

  /// No description provided for @nomdulieu.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get nomdulieu;

  /// No description provided for @voirparties.
  ///
  /// In en, this message translates to:
  /// **'See the games'**
  String get voirparties;

  /// No description provided for @trierpar.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get trierpar;

  /// No description provided for @croissant.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get croissant;

  /// No description provided for @decroissant.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get decroissant;

  /// No description provided for @periode.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periode;

  /// No description provided for @toutesdates.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get toutesdates;

  /// No description provided for @jour.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get jour;

  /// No description provided for @semaine.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get semaine;

  /// No description provided for @mois.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get mois;

  /// No description provided for @annee.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get annee;

  /// No description provided for @periodeprecedente.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get periodeprecedente;

  /// No description provided for @periodesuivante.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get periodesuivante;

  /// No description provided for @lieu.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get lieu;

  /// No description provided for @touslieux.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get touslieux;

  /// No description provided for @patates.
  ///
  /// In en, this message translates to:
  /// **'Potatoes'**
  String get patates;

  /// No description provided for @poissons.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get poissons;

  /// No description provided for @aucuneaveccesfiltres.
  ///
  /// In en, this message translates to:
  /// **'Nothing for this period or place.'**
  String get aucuneaveccesfiltres;

  /// No description provided for @toutafficher.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get toutafficher;

  /// No description provided for @resultatvictoire.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get resultatvictoire;

  /// No description provided for @resultatdefaite.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get resultatdefaite;

  /// No description provided for @resultatnul.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get resultatnul;

  /// No description provided for @ratiode.
  ///
  /// In en, this message translates to:
  /// **'{nom} ratio'**
  String ratiode(String nom);

  /// No description provided for @graphique.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get graphique;

  /// No description provided for @graphiquedespoints.
  ///
  /// In en, this message translates to:
  /// **'Points chart'**
  String get graphiquedespoints;

  /// No description provided for @unitegraphique.
  ///
  /// In en, this message translates to:
  /// **'Chart unit'**
  String get unitegraphique;

  /// No description provided for @unitegraphiqueaide.
  ///
  /// In en, this message translates to:
  /// **'Time: points are placed by playing time. Actions: one step per action, no matter how long it took. Older games without times stay in actions.'**
  String get unitegraphiqueaide;

  /// No description provided for @unitetemps.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get unitetemps;

  /// No description provided for @uniteactions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get uniteactions;

  /// No description provided for @scoreactuel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreactuel;

  /// No description provided for @dernierplibouton.
  ///
  /// In en, this message translates to:
  /// **'Last trick'**
  String get dernierplibouton;

  /// No description provided for @choisirdernierpli.
  ///
  /// In en, this message translates to:
  /// **'Choose the last trick'**
  String get choisirdernierpli;

  /// No description provided for @invitesansnom.
  ///
  /// In en, this message translates to:
  /// **'Unnamed guest'**
  String get invitesansnom;

  /// No description provided for @inviteavecnom.
  ///
  /// In en, this message translates to:
  /// **'Guest with a name'**
  String get inviteavecnom;

  /// No description provided for @choisirjoueurs.
  ///
  /// In en, this message translates to:
  /// **'Choose players'**
  String get choisirjoueurs;

  /// No description provided for @moins.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get moins;

  /// No description provided for @plus.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get plus;

  /// No description provided for @completertable.
  ///
  /// In en, this message translates to:
  /// **'At least {n} players are needed. “Fill up” adds unnamed guests up to this number:'**
  String completertable(int n);

  /// No description provided for @actionnumero.
  ///
  /// In en, this message translates to:
  /// **'Action {n}'**
  String actionnumero(int n);

  /// No description provided for @partiesparjour.
  ///
  /// In en, this message translates to:
  /// **'Games per day'**
  String get partiesparjour;

  /// No description provided for @toucherunnom.
  ///
  /// In en, this message translates to:
  /// **'Tap a name to see only that one'**
  String get toucherunnom;

  /// No description provided for @retoucherlenom.
  ///
  /// In en, this message translates to:
  /// **'Tap it again to see them all'**
  String get retoucherlenom;

  /// No description provided for @toucherunjour.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see the details'**
  String get toucherunjour;

  /// No description provided for @partiesdujour.
  ///
  /// In en, this message translates to:
  /// **'{jour}: {parties}'**
  String partiesdujour(String jour, String parties);

  /// No description provided for @rechercherreglage.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get rechercherreglage;

  /// No description provided for @aucunreglage.
  ///
  /// In en, this message translates to:
  /// **'No settings found'**
  String get aucunreglage;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @avance.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get avance;

  /// No description provided for @jeuparjeu.
  ///
  /// In en, this message translates to:
  /// **'Game by game'**
  String get jeuparjeu;

  /// No description provided for @selonlejeu.
  ///
  /// In en, this message translates to:
  /// **'Depends on the game'**
  String get selonlejeu;

  /// No description provided for @selonlejeuaide.
  ///
  /// In en, this message translates to:
  /// **'This choice applies to every game that has this setting. To set each game separately, see “Advanced”.'**
  String get selonlejeuaide;

  /// No description provided for @affichagedesparties.
  ///
  /// In en, this message translates to:
  /// **'Game display'**
  String get affichagedesparties;

  /// No description provided for @cerclesouchiffres.
  ///
  /// In en, this message translates to:
  /// **'Circles or numbers'**
  String get cerclesouchiffres;

  /// No description provided for @tailletexte.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get tailletexte;

  /// No description provided for @tailletexteaide.
  ///
  /// In en, this message translates to:
  /// **'For the whole app, on top of the size set on the phone.'**
  String get tailletexteaide;

  /// No description provided for @tailleicones.
  ///
  /// In en, this message translates to:
  /// **'Icon size'**
  String get tailleicones;

  /// No description provided for @tailleiconesaide.
  ///
  /// In en, this message translates to:
  /// **'For the whole app, except playing cards and pins.'**
  String get tailleiconesaide;

  /// No description provided for @rechercherpin.
  ///
  /// In en, this message translates to:
  /// **'Search pins'**
  String get rechercherpin;

  /// No description provided for @aucunpin.
  ///
  /// In en, this message translates to:
  /// **'No pins found'**
  String get aucunpin;

  /// No description provided for @afficherpin.
  ///
  /// In en, this message translates to:
  /// **'Show next to the name'**
  String get afficherpin;

  /// No description provided for @retirerpin.
  ///
  /// In en, this message translates to:
  /// **'Stop showing first'**
  String get retirerpin;

  /// No description provided for @barresannulees.
  ///
  /// In en, this message translates to:
  /// **'Cancelled points in red'**
  String get barresannulees;

  /// No description provided for @barresannuleesaide.
  ///
  /// In en, this message translates to:
  /// **'With the bars display: bars that don\'t count because of apples are red, or brown with potatoes.'**
  String get barresannuleesaide;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'fr', 'rm'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'fr': {
  switch (locale.countryCode) {
    case 'CH': return AppLocalizationsFrCh();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
    case 'rm': return AppLocalizationsRm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
