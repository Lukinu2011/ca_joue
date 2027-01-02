/// ============================================================================
/// main.dart — Démarrage de l'application et réglages globaux.
///
/// Contenu principal :
///  - main() : ouvre les boîtes Hive, charge les réglages, les couleurs
///    d'Android et les sons, lance MyApp.
///  - cacherBarresSysteme() : plein écran sur téléphone.
///  - chargerClassementPomme() / changerClassementPomme() : règle Pomme.
///  - _MyAppState._chargerParametres() : thème, langue, règle d'égalité.
///  - _MyAppState._changerTheme() / _changerLangue() / _changerderegledefin().
///
/// Les thèmes sont dans theme/app_theme.dart (réexporté ici).
/// ============================================================================
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/services.dart';

import 'pages/Page_Acceuil.dart';
import 'theme/app_theme.dart';
import 'models/affichage_jeu.dart';
import 'theme/app_dimensions.dart';
import 'theme/effets_sonores.dart';
import 'widgets/mise_a_echelle.dart';

export 'theme/app_theme.dart';

bool egaliteraobjectif = false;

/// Orientations autorisées dans toute l'application.
const orientationsApp = [
  DeviceOrientation.portraitUp,
  DeviceOrientation.portraitDown,
];

/// Barres du téléphone (heure, navigation) cachées ; un glissement depuis le
/// bord les montre quelques secondes. Sans effet sur ordinateur.
Future<void> cacherBarresSysteme() =>
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

/// Pomme : true = classement (la partie continue jusqu'à ce qu'il ne reste
/// qu'un joueur en jeu), false = fenêtre de victoire avec bouton "continuer".
final ValueNotifier<bool> classementPomme = ValueNotifier(false);

void chargerClassementPomme() {
  classementPomme.value =
      Hive.box('settings_box').get('classementPomme', defaultValue: false) ==
      true;
}

Future<void> changerClassementPomme(bool valeur) async {
  classementPomme.value = valeur;
  await Hive.box('settings_box').put('classementPomme', valeur);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('comptes_box');
  await Hive.openBox('parties_box');
  await Hive.openBox('settings_box');
  chargerThemesPerso();
  chargerClassementPomme();
  await chargerCouleursSysteme();

  await SystemChrome.setPreferredOrientations(orientationsApp);
  await cacherBarresSysteme();
  unawaited(Sons.preparer()); // ne retarde pas l'ouverture

  runApp(const MyApp());
}

class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'rm';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    return GlobalMaterialLocalizations.delegate.load(const Locale('fr'));
  }

  @override
  bool shouldReload(FallbackMaterialLocalizationsDelegate old) => false;
}

// ============================================================
//                         APPLICATION
// ============================================================
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late Box _settingsBox;
  ThemeApp _theme = ThemeApp.systeme;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settingsBox = Hive.box('settings_box');
    _chargerParametres();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Android remet les barres quand on revient d'une autre application.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) cacherBarresSysteme();
  }

  void _chargerParametres() {
    // Charger le thème (avec compatibilité de l'ancien réglage clair/sombre)
    String? nomTheme = _settingsBox.get('themeApp');
    if (nomTheme == null) {
      final String? ancien = _settingsBox.get('themeMode');
      nomTheme = ancien == 'light'
          ? 'clair'
          : (ancien == 'dark' ? 'sombre' : 'systeme');
    }
    _theme = ThemeApp.values.firstWhere(
      (e) => e.name == nomTheme,
      orElse: () => ThemeApp.systeme,
    );

    // Charger la langue
    String? codeLangue = _settingsBox.get('languageCode');
    if (codeLangue != null) {
      if (codeLangue.contains('_')) {
        var parties = codeLangue.split('_');
        _locale = Locale(parties[0], parties[1]);
      } else {
        _locale = Locale(codeLangue);
      }
    }

    // Charger la régle
    egaliteraobjectif = _settingsBox.get(
      'egaliteraobjectif',
      defaultValue: false,
    );
  }

  void _changerTheme(ThemeApp nouveauTheme) {
    setState(() {
      _theme = nouveauTheme;
      _settingsBox.put('themeApp', nouveauTheme.name);
    });
  }

  void _changerLangue(String codeLangue) {
    setState(() {
      if (codeLangue.contains('_')) {
        var parties = codeLangue.split('_');
        _locale = Locale(parties[0], parties[1]);
      } else {
        _locale = Locale(codeLangue);
      }
      _settingsBox.put('languageCode', codeLangue);
    });
  }

  void _changerderegledefin(bool nouvelleValeur) {
    setState(() {
      egaliteraobjectif = nouvelleValeur;
      _settingsBox.put('egaliteraobjectif', nouvelleValeur);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool suitLeSysteme = _theme == ThemeApp.systeme;

    // Reconstruit l'app quand un thème personnalisé change
    return ListenableBuilder(
      listenable: Listenable.merge([
        themesPerso,
        idThemePersoActif,
        AffichageJeu.taillesChange,
      ]),
      builder: (context, child) {
        AppIconSize.facteur = AffichageJeu.tailleIcones.facteur;
        final ThemeData? themeChoisi = suitLeSysteme
            ? null
            : construireTheme(paletteDe(_theme)!);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          // Même mise en page sur petit téléphone et sur tablette
          builder: (context, page) => MiseAEchelle(
            facteurTexte: AffichageJeu.tailleTexte.facteur,
            child: DropdownButtonHideUnderline(child: page!),
          ),
          locale: _locale,
          localizationsDelegates: [
            AppLocalizations.localizationsDelegates[0],
            AppLocalizations.localizationsDelegates[1],
            AppLocalizations.localizationsDelegates[2],

            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            const FallbackMaterialLocalizationsDelegate(),
          ],
          supportedLocales: AppLocalizations.supportedLocales,

          // Couleurs du téléphone : clair + sombre ; sinon le thème choisi
          theme:
              themeChoisi ?? construireTheme(paletteSysteme(Brightness.light)),
          darkTheme:
              themeChoisi ?? construireTheme(paletteSysteme(Brightness.dark)),
          themeMode: suitLeSysteme ? ThemeMode.system : ThemeMode.light,

          home: Page_Acceuil(
            onThemeChanged: _changerTheme,
            actuelTheme: _theme,
            onLanguageChanged: _changerLangue,
            actuelLocale: _locale,
            egaliteraobjectif: egaliteraobjectif,
            onEgaliterAObjectifChanged: _changerderegledefin,
          ),
        );
      },
    );
  }
}