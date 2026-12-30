/// ============================================================================
/// app_theme.dart — Thèmes, palettes et styles de boutons.
///
/// Contenu principal :
///  - PaletteTheme.personnalisee() / versMap() / depuisMap() : palette d'un thème.
///  - themePersoActif(), sauvegarderThemesPerso(), chargerThemesPerso() :
///    persistance des thèmes créés par l'utilisateur (Hive `settings_box`).
///  - paletteDe() : palette d'un ThemeApp.
///  - chargerCouleursSysteme() / paletteSysteme() : couleurs d'Android.
///  - couleurAdversaire() : nuance douce de la couleur de l'équipe.
///  - context.couleurAtout / texteAtout : joueur qui fait atout.
///  - construireTheme() : ThemeData complet (couleurs, typographie, boutons).
///  - context.boutons : accès aux styles ThemeBoutons.
/// ============================================================================
library;

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_color_utilities/material_color_utilities.dart'
    show CorePalette, Hct;
import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_typography.dart';
import 'retour_haptique.dart';

// ============================================================
//                    LISTE DES THÈMES
// ============================================================
/// `systeme` suit le téléphone : clair / sombre et couleurs d'Android
/// (voir [paletteSysteme]).
enum ThemeApp {
  systeme,
  clair,
  sombre,
  noir,
  tapis,
  ocean,
  bordeaux,
  sepia,
  violet,
  personnalise, // thèmes créés par l'utilisateur (voir [themesPerso])
}

/// Toutes les couleurs d'un thème. Pour ajouter un thème :
/// 1) ajouter une valeur dans [ThemeApp]
/// 2) ajouter sa palette dans [palettesThemes]
class PaletteTheme {
  final Brightness brightness;
  final Color fond;
  final Color appBar;
  final Color primary;
  final Color outline;
  final Color surfaceContainer;
  final Color surface;
  final Color texte;
  final Color bordure;
  final Color fillBouton;
  final Color ombres;
  final Color tint;
  final Color accent;
  final Color texteAccent;
  final Color danger;
  
  // Nouveaux champs pour les cercles de score
  final Color? cerclePropre;
  final Color? cercleAdverse;
  final Color? cercleFond; // fond (anneau vide) des cercles de score
  final Color? atout; // joueur qui doit faire atout

  const PaletteTheme({
    required this.brightness,
    required this.fond,
    required this.appBar,
    required this.primary,
    required this.outline,
    required this.surfaceContainer,
    required this.surface,
    required this.texte,
    required this.bordure,
    required this.fillBouton,
    required this.ombres,
    required this.tint,
    required this.accent,
    required this.texteAccent,
    this.danger = Colors.red,
    this.cerclePropre,
    this.cercleAdverse,
    this.cercleFond,
    this.atout,
  });

  /// Couleur effective utilisée pour le cercle propre (utilise l'accent par défaut si non spécifié)
  Color get cerclePropreEffectif => cerclePropre ?? accent;

  /// Couleur effective utilisée pour le cercle adverse (nuance du cercle propre si non spécifié)
  Color get cercleAdverseEffectif =>
      cercleAdverse ?? couleurAdversaire(cerclePropreEffectif);

  /// Fond des cercles de score (gris semi-transparent par défaut).
  Color get cercleFondEffectif => cercleFond ?? const Color(0xB24E4E4E);

  /// Couleur du joueur qui fait atout (rose par défaut).
  Color get atoutEffectif => atout ?? AppColors.atout;

  /// Les nuances non fournies ([primary], [surface], [ombres],
  /// [texteAccent]) sont déduites des couleurs choisies.
  factory PaletteTheme.personnalisee({
    required Brightness brightness,
    required Color fond,
    required Color appBar,
    required Color texte,
    required Color boutons,
    required Color accent,
    required Color bordure,
    Color? primary,
    Color? surface,
    Color? ombres,
    Color? texteAccent,
    Color? cerclePropre,
    Color? cercleAdverse,
    Color? cercleFond,
    Color? atout,
  }) {
    return PaletteTheme(
      brightness: brightness,
      fond: fond,
      appBar: appBar,
      primary: primary ?? texte,
      outline: bordure,
      surfaceContainer: boutons,
      surface: surface ?? Color.lerp(fond, boutons, 0.5)!,
      texte: texte,
      bordure: bordure,
      fillBouton: boutons,
      ombres: ombres ?? bordure.withAlpha(70),
      tint: bordure,
      accent: accent,
      texteAccent: texteAccent ?? (accent.computeLuminance() > 0.5 ? Colors.black : Colors.white),
      cerclePropre: cerclePropre,
      cercleAdverse: cercleAdverse,
      cercleFond: cercleFond,
      atout: atout,
    );
  }

  Map<String, dynamic> versMap() => {
    'sombre': brightness == Brightness.dark,
    'fond': fond.toARGB32(),
    'appBar': appBar.toARGB32(),
    'texte': texte.toARGB32(),
    'boutons': surfaceContainer.toARGB32(),
    'accent': accent.toARGB32(),
    'bordure': bordure.toARGB32(),
    'primary': primary.toARGB32(),
    'surface': surface.toARGB32(),
    'ombres': ombres.toARGB32(),
    'texteAccent': texteAccent.toARGB32(),
    if (cerclePropre != null) 'cerclePropre': cerclePropre!.toARGB32(),
    if (cercleAdverse != null) 'cercleAdverse': cercleAdverse!.toARGB32(),
    if (cercleFond != null) 'cercleFond': cercleFond!.toARGB32(),
    if (atout != null) 'atout': atout!.toARGB32(),
  };

  static PaletteTheme depuisMap(Map<dynamic, dynamic> m) {
    Color c(String cle, Color defaut) =>
        m[cle] is int ? Color(m[cle] as int) : defaut;
    // Absentes des thèmes créés avant la copie du thème utilisé
    Color? facultative(String cle) =>
        m[cle] is int ? Color(m[cle] as int) : null;
    final d = palettesThemes[ThemeApp.violet]!; // couleurs manquantes
    return PaletteTheme.personnalisee(
      brightness: (m['sombre'] ?? true) == true ? Brightness.dark : Brightness.light,
      fond: c('fond', d.fond),
      appBar: c('appBar', d.appBar),
      texte: c('texte', d.texte),
      boutons: c('boutons', d.surfaceContainer),
      accent: c('accent', d.accent),
      bordure: c('bordure', d.bordure),
      primary: facultative('primary'),
      surface: facultative('surface'),
      ombres: facultative('ombres'),
      texteAccent: facultative('texteAccent'),
      cerclePropre: m['cerclePropre'] is int ? Color(m['cerclePropre'] as int) : null,
      cercleAdverse: m['cercleAdverse'] is int ? Color(m['cercleAdverse'] as int) : null,
      cercleFond: m['cercleFond'] is int ? Color(m['cercleFond'] as int) : null,
      atout: m['atout'] is int ? Color(m['atout'] as int) : null,
    );
  }
}

// ------------------------------------------------------------------
// Pour changer les couleurs des cercles de score (Jass / Mise) et de la
// barre de progression (Pomme) d'un thème, modifie dans sa palette :
//   cerclePropre  : cercle de l'équipe (et barre de progression de la Pomme)
//   cercleAdverse : cercle de l'équipe adverse (absent partout : nuance de
//                   cerclePropre, voir couleurAdversaire)
//   cercleFond    : fond (anneau vide) des cercles de score
//   atout         : joueur qui doit faire atout (rose si absent)
// Si cerclePropre est supprimé, c'est l'accent du thème.
// ------------------------------------------------------------------
const Map<ThemeApp, PaletteTheme> palettesThemes = {
  ThemeApp.clair: PaletteTheme(
    brightness: Brightness.light,
    fond: Colors.white,
    appBar: Color.fromARGB(255, 235, 235, 235),
    primary: Color(0xFF2E2E2E),
    outline: Color(0xFF000000),
    surfaceContainer: Color(0xFFEAEAEA),
    surface: Color(0xFFE0E0E0),
    texte: Color(0xFF2D2D2D),
    bordure: Color(0xFF000000),
    fillBouton: Color(0xFFEAEAEA),
    ombres: Color.fromARGB(65, 0, 0, 0),
    tint: Color(0xFF000000),
    accent: Colors.green,
    texteAccent: Colors.white,
    cerclePropre: Color.fromARGB(255, 14, 224, 21), // cercle de l'équipe + barre Pomme
    cercleFond: Color(0xB24E4E4E), // fond des cercles de score
  ),
  ThemeApp.sombre: PaletteTheme(
    brightness: Brightness.dark,
    fond: Color(0xFF212121),
    appBar: Color(0xFF191919),
    primary: Color(0xFFF7F7F7),
    outline: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFF222222),
    surface: Color(0xFF131313),
    texte: Color(0xFFF7F7F7),
    bordure: Color(0xFFFFFFFF),
    fillBouton: Color(0xFF222222),
    ombres: Color(0xFFC6C6C6),
    tint: Color(0xFFFFFFFF),
    accent: Colors.green,
    texteAccent: Colors.white,
    cerclePropre: Color.fromARGB(255, 14, 224, 21), // cercle de l'équipe + barre Pomme
    cercleFond: Color(0xB24E4E4E), // fond des cercles de score
  ),
  // Noir pur (économise la batterie sur écran OLED)
  ThemeApp.noir: PaletteTheme(
    brightness: Brightness.dark,
    fond: Color(0xFF000000),
    appBar: Color(0xFF000000),
    primary: Color(0xFFF2F2F2),
    outline: Color(0xFFBDBDBD),
    surfaceContainer: Color(0xFF141414),
    surface: Color(0xFF0A0A0A),
    texte: Color(0xFFF2F2F2),
    bordure: Color(0xFFBDBDBD),
    fillBouton: Color(0xFF141414),
    ombres: Color(0xFF8A8A8A),
    tint: Color(0xFFBDBDBD),
    accent: Color(0xFF43A047),
    texteAccent: Colors.white,
    cerclePropre: Color.fromARGB(255, 14, 224, 21), // cercle de l'équipe + barre Pomme
    cercleFond: Color(0xB24E4E4E), // fond des cercles de score
  ),
  // Vert tapis de jeu
  ThemeApp.tapis: PaletteTheme(
    brightness: Brightness.dark,
    fond: Color(0xFF0F2E1D),
    appBar: Color(0xFF0A2216),
    primary: Color(0xFFE8F5E9),
    outline: Color(0xFFA5D6A7),
    surfaceContainer: Color(0xFF1B4D32),
    surface: Color(0xFF143A26),
    texte: Color(0xFFE8F5E9),
    bordure: Color(0xFFA5D6A7),
    fillBouton: Color(0xFF1B4D32),
    ombres: Color(0xFF6FBF8B),
    tint: Color(0xFFA5D6A7),
    accent: Color.fromARGB(255, 21, 126, 7),
    texteAccent: Colors.black,
    cerclePropre: Color(0xFF157E07), // cercle de l'équipe + barre Pomme
    cercleFond: Color(0xB24E4E4E), // fond des cercles de score
  ),
  ThemeApp.ocean: PaletteTheme(
    brightness: Brightness.light,
    fond: Color(0xFFEAF3FB),
    appBar: Color(0xFF90B8DC),
    primary: Color(0xFF0D3B66),
    outline: Color(0xFF0D3B66),
    surfaceContainer: Color(0xFFD0E4F5),
    surface: Color(0xFFBBD7EF),
    texte: Color(0xFF0B2E4F),
    bordure: Color(0xFF0D3B66),
    fillBouton: Color(0xFFD0E4F5),
    ombres: Color.fromARGB(70, 13, 59, 102),
    tint: Color(0xFF0D3B66),
    accent: Color(0xFF1565C0),
    texteAccent: Colors.white,
    cerclePropre: Color(0xFF1565C0), // cercle de l'équipe + barre Pomme
    cercleFond: Color(0xB24E4E4E), // fond des cercles de score
  ),
  ThemeApp.bordeaux: PaletteTheme(
    brightness: Brightness.dark,
    fond: Color(0xFF2A0F14),
    appBar: Color(0xFF1F0A0E),
    primary: Color(0xFFFBE9EA),
    outline: Color(0xFFE57373),
    surfaceContainer: Color(0xFF4A1A22),
    surface: Color(0xFF38141A),
    texte: Color(0xFFFBE9EA),
    bordure: Color(0xFFE57373),
    fillBouton: Color(0xFF4A1A22),
    ombres: Color(0xFFD98A93),
    tint: Color(0xFFE57373),
    accent: Color(0xFFC2185B),
    texteAccent: Colors.white,
    cerclePropre: Color(0xFFC2185B), // cercle de l'équipe + barre Pomme
    cercleFond: Color(0xB24E4E4E), // fond des cercles de score
  ),
  ThemeApp.sepia: PaletteTheme(
    brightness: Brightness.light,
    fond: Color(0xFFF5ECD9),
    appBar: Color(0xFFD9C7A3),
    primary: Color(0xFF4A3524),
    outline: Color(0xFF4A3524),
    surfaceContainer: Color(0xFFE8D9BC),
    surface: Color(0xFFDCCBA8),
    texte: Color(0xFF3B2A1B),
    bordure: Color(0xFF4A3524),
    fillBouton: Color(0xFFE8D9BC),
    ombres: Color.fromARGB(70, 74, 53, 36),
    tint: Color(0xFF4A3524),
    accent: Color(0xFF8D6E3F),
    texteAccent: Colors.white,
    cerclePropre: Color(0xFF8D6E3F), // cercle de l'équipe + barre Pomme
    cercleFond: Color(0xB24E4E4E), // fond des cercles de score
  ),
  ThemeApp.violet: PaletteTheme(
    brightness: Brightness.dark,
    fond: Color(0xFF1E1B2E),
    appBar: Color(0xFF15121F),
    primary: Color(0xFFF1EEFA),
    outline: Color(0xFFB39DDB),
    surfaceContainer: Color(0xFF332E4D),
    surface: Color(0xFF29253E),
    texte: Color(0xFFF1EEFA),
    bordure: Color(0xFFB39DDB),
    fillBouton: Color(0xFF332E4D),
    ombres: Color(0x46B39DDB),
    tint: Color(0xFFB39DDB),
    accent: Color(0xFF7E57C2),
    texteAccent: Colors.white,
  ),
};

// ============================================================
//              THÈMES PERSONNALISÉS (créés par l'utilisateur)
// ============================================================
class ThemePerso {
  final String id;
  final String nom;
  final PaletteTheme palette;

  const ThemePerso({
    required this.id,
    required this.nom,
    required this.palette,
  });

  Map<String, dynamic> toMap() => {'id': id, 'nom': nom, ...palette.versMap()};

  factory ThemePerso.fromMap(Map<dynamic, dynamic> m) => ThemePerso(
    id: m['id']?.toString() ?? '',
    nom: m['nom']?.toString() ?? 'Mon thème',
    palette: PaletteTheme.depuisMap(m),
  );
}

/// Liste des thèmes créés (on remplace toujours la liste entière).
final ValueNotifier<List<ThemePerso>> themesPerso = ValueNotifier([]);

/// Id du thème personnalisé utilisé quand le thème est `ThemeApp.personnalise`.
final ValueNotifier<String?> idThemePersoActif = ValueNotifier(null);

ThemePerso? themePersoActif() {
  for (final t in themesPerso.value) {
    if (t.id == idThemePersoActif.value) return t;
  }
  return null;
}

Future<void> sauvegarderThemesPerso() async {
  final box = Hive.box('settings_box');
  await box.put(
    'themesPerso',
    themesPerso.value.map((t) => t.toMap()).toList(),
  );
  await box.put('themePersoActif', idThemePersoActif.value);
}

void chargerThemesPerso() {
  final box = Hive.box('settings_box');
  final brut = box.get('themesPerso');
  if (brut is List) {
    themesPerso.value = brut
        .map((e) => ThemePerso.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }
  idThemePersoActif.value = box.get('themePersoActif');
}

// ============================================================
//              COULEURS DU SYSTÈME (Android 12 et plus)
// ============================================================
/// Couleurs d'Android (fond d'écran ou choix de l'utilisateur) ; null si le
/// téléphone n'en fournit pas.
({PaletteTheme clair, PaletteTheme sombre})? couleursSysteme;

/// À appeler au démarrage. Android relance l'app quand ces couleurs changent.
Future<void> chargerCouleursSysteme() async {
  try {
    final c = await DynamicColorPlugin.getCorePalette();
    couleursSysteme = c == null ? null : palettesAndroid(c);
  } on PlatformException {
    couleursSysteme = null;
  }
}

/// Le nombre est la clarté de la nuance : 0 = noir, 100 = blanc.
({PaletteTheme clair, PaletteTheme sombre}) palettesAndroid(CorePalette c) => (
  clair: PaletteTheme.personnalisee(
    brightness: Brightness.light,
    fond: Color(c.neutral.get(99)),
    appBar: Color(c.primary.get(90)),
    texte: Color(c.neutral.get(10)),
    primary: Color(c.primary.get(20)),
    boutons: Color(c.secondary.get(90)),
    accent: Color(c.primary.get(40)),
    texteAccent: Color(c.primary.get(100)),
    bordure: Color(c.primary.get(40)),
    cercleFond: Color(c.neutralVariant.get(90)),
  ),
  sombre: PaletteTheme.personnalisee(
    brightness: Brightness.dark,
    fond: Color(c.neutral.get(10)),
    appBar: Color(c.secondary.get(20)),
    texte: Color(c.neutral.get(90)),
    primary: Color(c.primary.get(90)),
    boutons: Color(c.secondary.get(30)),
    accent: Color(c.primary.get(80)),
    texteAccent: Color(c.primary.get(20)),
    bordure: Color(c.primary.get(80)),
    cercleFond: Color(c.neutralVariant.get(30)),
  ),
);

/// Palette du thème « Système » ; sans couleurs Android, thème clair ou sombre.
PaletteTheme paletteSysteme(Brightness b) => b == Brightness.dark
    ? couleursSysteme?.sombre ?? palettesThemes[ThemeApp.sombre]!
    : couleursSysteme?.clair ?? palettesThemes[ThemeApp.clair]!;

/// Palette d'un thème (null pour `systeme`).
PaletteTheme? paletteDe(ThemeApp t) {
  if (t == ThemeApp.personnalise) {
    return themePersoActif()?.palette ?? palettesThemes[ThemeApp.clair];
  }
  return palettesThemes[t];
}

// ============================================================
//              COULEURS PERSONNALISÉES (extension)
// ============================================================
class ThemeCouleurs extends ThemeExtension<ThemeCouleurs> {
  final Color? couleurBordureCustom;
  final Color? couleurfillbuttoncustom;
  final Color? couleurshadowscustom;
  final Color? couleurprogressioncustom; // progression de l'équipe / du joueur
  final Color? couleurprogressionadversairecustom; // progression de l'adversaire
  final Color? couleurprogressionfondcustom; // fond des cercles de score
  final Color? couleuratoutcustom; // joueur qui doit faire atout

  const ThemeCouleurs({
    required this.couleurBordureCustom,
    required this.couleurfillbuttoncustom,
    required this.couleurshadowscustom,
    this.couleurprogressioncustom,
    this.couleurprogressionadversairecustom,
    this.couleurprogressionfondcustom,
    this.couleuratoutcustom,
  });

  @override
  ThemeExtension<ThemeCouleurs> copyWith({
    Color? couleurBordureCustom,
    Color? couleurfillbuttoncustom,
    Color? couleurshadowscustom,
    Color? couleurprogressioncustom,
    Color? couleurprogressionadversairecustom,
    Color? couleurprogressionfondcustom,
    Color? couleuratoutcustom,
  }) {
    return ThemeCouleurs(
      couleurBordureCustom: couleurBordureCustom ?? this.couleurBordureCustom,
      couleurfillbuttoncustom:
          couleurfillbuttoncustom ?? this.couleurfillbuttoncustom,
      couleurshadowscustom: couleurshadowscustom ?? this.couleurshadowscustom,
      couleurprogressioncustom:
          couleurprogressioncustom ?? this.couleurprogressioncustom,
      couleurprogressionadversairecustom:
          couleurprogressionadversairecustom ??
          this.couleurprogressionadversairecustom,
      couleurprogressionfondcustom:
          couleurprogressionfondcustom ?? this.couleurprogressionfondcustom,
      couleuratoutcustom: couleuratoutcustom ?? this.couleuratoutcustom,
    );
  }

  @override
  ThemeExtension<ThemeCouleurs> lerp(
    ThemeExtension<ThemeCouleurs>? other,
    double extension,
  ) {
    if (other is! ThemeCouleurs) return this;

    return ThemeCouleurs(
      couleurBordureCustom: Color.lerp(
        couleurBordureCustom,
        other.couleurBordureCustom,
        extension,
      ),
      couleurfillbuttoncustom: Color.lerp(
        couleurfillbuttoncustom,
        other.couleurfillbuttoncustom,
        extension,
      ),
      couleurshadowscustom: Color.lerp(
        couleurshadowscustom,
        other.couleurshadowscustom,
        extension,
      ),
      couleurprogressioncustom: Color.lerp(
        couleurprogressioncustom,
        other.couleurprogressioncustom,
        extension,
      ),
      couleurprogressionadversairecustom: Color.lerp(
        couleurprogressionadversairecustom,
        other.couleurprogressionadversairecustom,
        extension,
      ),
      couleurprogressionfondcustom: Color.lerp(
        couleurprogressionfondcustom,
        other.couleurprogressionfondcustom,
        extension,
      ),
      couleuratoutcustom: Color.lerp(
        couleuratoutcustom,
        other.couleuratoutcustom,
        extension,
      ),
    );
  }
}

/// Couleurs du joueur qui fait atout dans le thème actif.
extension CouleursAtoutContext on BuildContext {
  Color get couleurAtout =>
      Theme.of(this).extension<ThemeCouleurs>()?.couleuratoutcustom ??
      AppColors.atout;

  /// Étiquette du plot : toujours loin de la teinte de [couleurAtout], qui
  /// sert à la blind.
  Color get couleurPlot {
    double teinte(Color c) => HSVColor.fromColor(c).hue;
    final ecart = (teinte(couleurAtout) - teinte(AppColors.plot)).abs();
    final proche = ecart < 45 || ecart > 315;
    return proche ? AppColors.plotSecours : AppColors.plot;
  }

  /// Noir ou blanc, selon ce qui se lit le mieux sur [couleurAtout].
  Color get texteAtout => couleurAtout.computeLuminance() > 0.5
      ? AppColors.noir
      : AppColors.surAccent;
}

// ============================================================
//        STYLES DE BOUTONS PERSONNALISÉS (extension)
// ============================================================
/// Tous les styles de boutons de l'application sont définis ici.
/// Dans une page : `context.boutons.menu`, `context.boutons.suppression`...
/// Les tailles qui dépendent de l'écran restent dans les pages et se
/// combinent avec `.merge(ElevatedButton.styleFrom(minimumSize: ...))`.
class ThemeBoutons extends ThemeExtension<ThemeBoutons> {
  final ButtonStyle menu; // gros boutons de l'accueil
  final ButtonStyle annonce; // boutons d'annonces (Jass / Mise)
  final ButtonStyle ajouter; // boutons "ajouter un joueur"
  final ButtonStyle plat; // bouton sans ombre (ex: "Charger")
  final ButtonStyle transparent; // bouton sans fond (ex: "Historique")
  final ButtonStyle suppression; // action destructive (rouge)
  final ButtonStyle valider; // validation d'un formulaire
  final ButtonStyle validerPoints; // validation des points (vert, arrondi)
  final ButtonStyle iconeCarree; // IconButton à coins arrondis

  const ThemeBoutons({
    required this.menu,
    required this.annonce,
    required this.ajouter,
    required this.plat,
    required this.transparent,
    required this.suppression,
    required this.valider,
    required this.validerPoints,
    required this.iconeCarree,
  });

  factory ThemeBoutons.depuis(PaletteTheme p) {
    RoundedRectangleBorder arrondi(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

    return ThemeBoutons(
      menu: ElevatedButton.styleFrom(elevation: 10, shape: arrondi(14)),
      annonce: ElevatedButton.styleFrom(
        elevation: 10,
        backgroundColor: p.surfaceContainer,
        shape: arrondi(12),
      ),
      ajouter: ElevatedButton.styleFrom(elevation: 3, shape: arrondi(6)),
      plat: ElevatedButton.styleFrom(elevation: 0),
      transparent: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: Colors.transparent,
        animationDuration: Duration.zero,
      ),
      suppression: FilledButton.styleFrom(
        backgroundColor: p.danger,
        foregroundColor: Colors.white,
      ),
      valider: FilledButton.styleFrom(backgroundColor: p.fillBouton),
      validerPoints: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 48, 179, 8),
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
      ),
      iconeCarree: IconButton.styleFrom(shape: arrondi(10)),
    );
  }

  @override
  ThemeExtension<ThemeBoutons> copyWith({
    ButtonStyle? menu,
    ButtonStyle? annonce,
    ButtonStyle? ajouter,
    ButtonStyle? plat,
    ButtonStyle? transparent,
    ButtonStyle? suppression,
    ButtonStyle? valider,
    ButtonStyle? validerPoints,
    ButtonStyle? iconeCarree,
  }) {
    return ThemeBoutons(
      menu: menu ?? this.menu,
      annonce: annonce ?? this.annonce,
      ajouter: ajouter ?? this.ajouter,
      plat: plat ?? this.plat,
      transparent: transparent ?? this.transparent,
      suppression: suppression ?? this.suppression,
      valider: valider ?? this.valider,
      validerPoints: validerPoints ?? this.validerPoints,
      iconeCarree: iconeCarree ?? this.iconeCarree,
    );
  }

  @override
  ThemeExtension<ThemeBoutons> lerp(
    ThemeExtension<ThemeBoutons>? other,
    double t,
  ) {
    if (other is! ThemeBoutons) return this;
    return t < 0.5 ? this : other;
  }
}

/// Raccourci : `context.boutons.menu`
extension BoutonsContext on BuildContext {
  ThemeBoutons get boutons => Theme.of(this).extension<ThemeBoutons>()!;
}

// ============================================================
//                 CONSTRUCTION D'UN THÈME
// ============================================================
/// Couleur de l'adversaire dans les cercles de score : même teinte que
/// l'équipe, moins vive, et nettement plus claire (ou plus foncée si la
/// couleur de l'équipe est déjà claire) pour que l'écart reste visible.
Color couleurAdversaire(Color equipe) {
  // Hct : clarté (`tone`, 0 à 100) telle que l'œil la perçoit
  final c = Hct.fromInt(equipe.toARGB32());
  final clarte = c.tone < 62 ? c.tone + 32 : c.tone - 34;
  return Color(Hct.from(c.hue, c.chroma * 0.6, clarte).toInt());
}

ThemeData construireTheme(PaletteTheme p) {
  final ColorScheme schema = p.brightness == Brightness.light
      ? ColorScheme.light(
          primary: p.primary,
          outline: p.outline,
          surfaceContainer: p.surfaceContainer,
          surface: p.surface,
        )
      : ColorScheme.dark(
          primary: p.primary,
          outline: p.outline,
          surfaceContainer: p.surfaceContainer,
          surface: p.surface,
        );

  final formeBouton = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.lg),
  );

  return ThemeData(
    brightness: p.brightness,
    scaffoldBackgroundColor: p.fond,
    appBarTheme: AppBarTheme(backgroundColor: p.appBar),
    colorScheme: schema,
    splashFactory: const EncreHaptique(), // vibration des boutons
    fontFamily: AppTypography.police,
    textTheme: AppTypography.textTheme.copyWith(
      bodyMedium: AppTypography.body.copyWith(color: p.texte),
    ),
    cardTheme: CardThemeData(surfaceTintColor: p.tint),

    // --- Styles par défaut des boutons ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.surfaceContainer,
        foregroundColor: p.primary,
        elevation: 4,
        shape: formeBouton,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.fond,
        shape: formeBouton,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.primary),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.primary,
        side: BorderSide(color: p.bordure),
        shape: formeBouton,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: p.accent,
        selectedForegroundColor: p.texteAccent,
      ),
    ),
    chipTheme: ChipThemeData(
      selectedColor: p.accent,
      backgroundColor: p.fond,
      labelStyle: AppTypography.caption.copyWith(color: p.texte),
    ),

    

    extensions: [
      ThemeCouleurs(
        couleurBordureCustom: p.bordure,
        couleurfillbuttoncustom: p.fillBouton,
        couleurshadowscustom: p.ombres,
        couleurprogressioncustom: p.cerclePropreEffectif, 
        couleurprogressionadversairecustom: p.cercleAdverseEffectif,
        couleurprogressionfondcustom: p.cercleFondEffectif,
        couleuratoutcustom: p.atoutEffectif,
      ),
      ThemeBoutons.depuis(p),
    ],
  );
}
