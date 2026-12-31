# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Flutter app (Dart package `ca_joue`, Android id `com.example.jassapp`) for keeping score in four Swiss card games: **Jass**, **Mise**, **Pomme** and **Ram's**. No backend. Everything works offline except the map tiles of `Page_Carte` (OpenStreetMap). Identifiers, comments and commit-style notes are in French; follow that.

**Before any change in `lib/`, apply the `regles-noteapp` skill** (`.claude/skills/regles-noteapp/SKILL.md`): file layout, visual rules, translations, checks and changelog. Pages, navigation, dialogs and storage keys are listed in `docs/PAGES_AND_NAVIGATION.md`.

## Commands

```bash
flutter pub get
flutter run                       # add -d <device>, e.g. -d chrome, -d linux
flutter analyze
flutter test                      # test/adaptation_ecran_test.dart: pages at 5 screen sizes
flutter test test/foo_test.dart --plain-name "test name"   # single test
flutter gen-l10n                  # after editing lib/l10n/*.arb
flutter build apk
dart run flutter_launcher_icons   # regenerate icons from assets/icon/app_icon.png
```

## After every task: push to Git

Once a task that changed files is finished and its checks pass, publish it without being asked:

1. `git status` and `git diff --stat`: review what will be sent. **The repository is public** (`Lukinu2011/ca_joue`): never commit keystores, tokens, `.env` files, personal data or temporary files.
2. `git add -A`, then commit with a short message in French saying what changed.
3. `git pull --rebase`, then `git push` (branch `main`). Never force-push.
4. Tell the user the commit was pushed. If tests fail, the push is refused or a rebase conflicts, don't push: explain the problem instead.

## Architecture

Navigation is plain `Navigator.push`: `Page_Acceuil` → `Page_<Game>_setup` → `Page_<Game>_game`. Mise and Ram's are reached through `Page_Autres_Jeux_Selection`. There is no state-management library: pages are `StatefulWidget`s. App-wide state is held in globals (`egaliteraobjectif` and `classementPomme` in `lib/main.dart`, `themesPerso` and `idThemePersoActif` in `lib/theme/app_theme.dart`) or passed as callbacks from `MyApp` through `Page_Acceuil` to `Page_Parametre`.

### Two persistence layers

- **Hive** (boxes opened in `main()`), storing plain maps via `toMap`/`fromMap`, no type adapters:
  - `comptes_box`: player accounts (`CompteJoueur`)
  - `parties_box`: finished games (`PartieEnregistree`)
  - `settings_box`: theme, language, rules, custom themes, per-mode display settings (`models/affichage_jeu.dart`)
- **SharedPreferences**, storing JSON strings: in-progress games (autosave and named saves) and setup configurations. Keys are prefixed per game (e.g. `jass_auto_save`, `jass_save_<name>`), with different names for Pomme; the full list is in `docs/PAGES_AND_NAVIGATION.md`.

Existing user data must stay readable: `fromMap` factories supply defaults for missing keys and handle older formats (e.g. `joueursEquipe1` id lists in `PartieEnregistree`).

### Statistics are derived, not stored

When a game ends, the game page saves one full `PartieEnregistree` through `GestionComptes.enregistrerPartie`. Per-player `PartieStat`s are computed on read by `PartieEnregistree.statPour`.

- `CompteJoueur.partiesJass/Mise/Pomme` as persisted hold only legacy stats from before this design.
- `GestionComptes.*AvecStats()` methods return accounts with derived stats merged in, for display only. Never pass those objects to `sauvegarderCompte`, or the stats get duplicated. To edit an account, use `trouverJoueurParId` / `recupererTousLesComptes`.
- Guests have ids starting with `invite_` and no account; statistics group them by lowercase name.

### Pins (player rewards)

187 pins defined in `lib/models/pins.dart`, computed from saved games in `lib/calcul_pins.dart` and kept in memory: a new game is added incrementally, and everything is recomputed only when `GestionComptes.revisionParties` changes otherwise (deletion). Only the player's choice of displayed pins is stored (`CompteJoueur.pinsChoisis`); pin ids are stored data, don't rename them. `PinsJoueur` shows them next to a name, filtered by game mode; guests have none. Player selection and setup screens deliberately show no pins (too slow on weak phones). Pins without levels need a rarity in `raretesPins`. Rematch pins compare with the previous game through `revancheDe`.

### Places and April 1st

`Localisation` (`lib/localisation.dart`) looks for the position when a game page opens, only if the user turned the setting on (off by default), and never blocks saving a game for more than 3 seconds. Positions are personal data: never put real ones in tests or docs. `PremierAvril` only changes what is displayed.

### Scoring rules live in two places

The winner is decided live in `EtatJeuEquipes._verifierVictoire` (Jass, Mise) and `Page_Pomme_game` (`verifierVictoire`), and again in `PartieEnregistree.statPourEquipe` / `statPourJoueurPomme`. Change both together. In Mise, each team has its own target and the winner is whoever exceeds theirs by the most, unless the game was ended manually (`finManuelle`), in which case raw points decide. The `egaliteraobjectif` rule (both teams reaching the target is a draw) is applied only in `EtatJeuEquipes`. It is saved with the game (`egaliteObjectif`), but statistics don't use it yet.

Ram's is the exception: the game and the statistics both use `ScoresRams` (`models/rams.dart`).

Announcement counts match on the exact French `description` strings defined in `lib/models/annonces.dart` (`'Trois cartes'`, `'Stöck'`, `'Deux cents les Buurs'`, …). These are stored data keys: don't translate or rename them without updating `statPourEquipe` and handling saved games.

### Jass and Mise share their code

`Page_Jass_game` / `Page_Mise_game` and their setup pages are thin subclasses (~100 lines) of the shared states in `lib/pages/commun/` (`EtatJeuEquipes`, `EtatConfigEquipes`, itself built on `etat_config_partie.dart`; Pomme and Ram's setups use `etat_config_table.dart`, also built on it). Shared widgets are in `lib/widgets/jeu_equipes/`. Make changes there; express intended differences through abstract members such as `objectifsSepares`.

`ModeJeu` is declared in both `partie_stat.dart` and `Page_Statistique.dart`; `PartieEnregistree.mode` is a string to avoid that conflict.

### Theming

All in `lib/theme/`. To add a theme, add a value to `ThemeApp` and a `PaletteTheme` to `palettesThemes` in `app_theme.dart`; `construireTheme` turns a palette into `ThemeData`. Colors that follow the theme come from `colorScheme` and the `ThemeCouleurs` extension; every other color is a named constant in `app_colors.dart`. Button styles come from `ThemeBoutons` (`context.boutons.menu`, …).

### Screen sizes

`MiseAEchelle` (`lib/widgets/mise_a_echelle.dart`, installed in `MaterialApp.builder`) lays the whole app out for a 360x760 reference and scales it to the screen. Design for that size; don't add per-page scaling. It also guarantees a safety margin at the top and bottom (`AppSizes.bordSecurite`) on phones, where the system bars are hidden (`cacherBarresSysteme`); wrap every page body in `SafeArea`. `localToGlobal` without `ancestor` returns unscaled screen coordinates, so pass the overlay as `ancestor`.

### Localization

ARB files in `lib/l10n` cover `fr`, `fr_CH` (a joke variant of French), `en`, `de` and `rm` (Romansh); add each key to all five. A key missing from `rm` shows up in English. The generated `app_localizations*.dart` files sit alongside them, so don't edit those by hand. Flutter has no Material strings for `rm`, so `FallbackMaterialLocalizationsDelegate` in `main.dart` serves the French ones.

The config file is misnamed `l10n.yalm`, so Flutter ignores it and uses its defaults (template `app_en.arb`, not `app_fr.arb`). It also contains an invalid line (`output-calss:`), so fix its contents before renaming it.

## Other docs

`AGENT.md` is a French project overview that is partly outdated: it predates `parties_box`/`PartieEnregistree`, SharedPreferences saves and the multi-theme system. `docs/AI_DESIGN_AND_CODE_RULES.md` is obsolete, replaced by the `regles-noteapp` skill. Trust the code over both.
