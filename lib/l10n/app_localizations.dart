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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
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

  /// No description provided for @jasssetup.
  ///
  /// In en, this message translates to:
  /// **'Jass setup'**
  String get jasssetup;

  /// No description provided for @misesetup.
  ///
  /// In en, this message translates to:
  /// **'Mise setup'**
  String get misesetup;

  /// No description provided for @pommesetup.
  ///
  /// In en, this message translates to:
  /// **'Pomme setup'**
  String get pommesetup;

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

  /// No description provided for @statistique.
  ///
  /// In en, this message translates to:
  /// **'Statistic'**
  String get statistique;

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

  /// No description provided for @ajouteruninvite.
  ///
  /// In en, this message translates to:
  /// **'Add a guest'**
  String get ajouteruninvite;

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

  /// No description provided for @etesvoussurdevouloirsupprimer.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete'**
  String get etesvoussurdevouloirsupprimer;

  /// No description provided for @delalistedesjoueurcetteactionestirreversible.
  ///
  /// In en, this message translates to:
  /// **'from the player list? This cannot be undone.'**
  String get delalistedesjoueurcetteactionestirreversible;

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

  /// No description provided for @joueursequipe.
  ///
  /// In en, this message translates to:
  /// **'Team players'**
  String get joueursequipe;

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

  /// No description provided for @unesauvegardenommee.
  ///
  /// In en, this message translates to:
  /// **'A save named'**
  String get unesauvegardenommee;

  /// No description provided for @existedeja.
  ///
  /// In en, this message translates to:
  /// **'already exists.'**
  String get existedeja;

  /// No description provided for @quesouhaitezvousfaire.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do?'**
  String get quesouhaitezvousfaire;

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

  /// No description provided for @sauvegardee.
  ///
  /// In en, this message translates to:
  /// **'saved!'**
  String get sauvegardee;

  /// No description provided for @erreurdesauvegarde.
  ///
  /// In en, this message translates to:
  /// **'Save error:'**
  String get erreurdesauvegarde;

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

  /// No description provided for @afiniavec.
  ///
  /// In en, this message translates to:
  /// **' finished with '**
  String get afiniavec;

  /// No description provided for @et.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get et;

  /// No description provided for @lequipe.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get lequipe;

  /// No description provided for @aremportelapartie.
  ///
  /// In en, this message translates to:
  /// **'won the game!'**
  String get aremportelapartie;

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

  /// No description provided for @revenirautourn.
  ///
  /// In en, this message translates to:
  /// **'Go back to round '**
  String get revenirautourn;

  /// No description provided for @touteslesactionsettoursenregistresapresletourn.
  ///
  /// In en, this message translates to:
  /// **'All actions and rounds recorded after round '**
  String get touteslesactionsettoursenregistresapresletourn;

  /// No description provided for @serontannulesdefinitivement.
  ///
  /// In en, this message translates to:
  /// **'will be permanently undone'**
  String get serontannulesdefinitivement;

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

  /// No description provided for @obj.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get obj;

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

  /// No description provided for @choisissezunnompourvotreconfiguration.
  ///
  /// In en, this message translates to:
  /// **'Choose a name for your setup'**
  String get choisissezunnompourvotreconfiguration;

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

  /// No description provided for @moyennedepoint.
  ///
  /// In en, this message translates to:
  /// **'Average points'**
  String get moyennedepoint;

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

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'Filter games ({n})'**
  String filtrerpartiesnombre(int n);

  /// Paramètres : n
  ///
  /// In en, this message translates to:
  /// **'Filters ({n})'**
  String filtresnombre(int n);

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

  /// Paramètres : id
  ///
  /// In en, this message translates to:
  /// **'Date ID: {id}'**
  String identifiantdate(String id);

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
  /// **'{points} pts · {pommes} apples'**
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

  /// No description provided for @ratiopommes.
  ///
  /// In en, this message translates to:
  /// **'Apple ratio'**
  String get ratiopommes;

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
  /// **'Total: {points} points, {pommes} apples'**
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

  /// No description provided for @modefaceaface.
  ///
  /// In en, this message translates to:
  /// **'Face-to-face mode'**
  String get modefaceaface;

  /// No description provided for @modefaceafaceaide.
  ///
  /// In en, this message translates to:
  /// **'One team at the top and the other at the bottom, mirrored. Put the phone in the middle of the table.'**
  String get modefaceafaceaide;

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

  /// No description provided for @pointsavecbarres.
  ///
  /// In en, this message translates to:
  /// **'Score as tally marks'**
  String get pointsavecbarres;

  /// No description provided for @ajouterlespoints.
  ///
  /// In en, this message translates to:
  /// **'Add points'**
  String get ajouterlespoints;

  /// No description provided for @retourner.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get retourner;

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
  /// **'Highlights the player who must choose trump; it changes every round. One team needs exactly one player more than the other.'**
  String get suividelatoutaidemise;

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

  /// No description provided for @suividelablindaide.
  ///
  /// In en, this message translates to:
  /// **'Highlights the player who may take the blind. Auto: on with 2 or 3 players, off from 4 players.'**
  String get suividelablindaide;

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
  /// **'Choose trump'**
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
