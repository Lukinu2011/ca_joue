/// ============================================================================
/// effets_sonores_test.dart — Un son par action, fichiers et réglage du volume.
/// ============================================================================
library;

import 'dart:io';

import 'package:ca_joue/l10n/l10n_ext.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/theme/app_theme.dart';
import 'package:ca_joue/theme/effets_sonores.dart';
import 'package:ca_joue/widgets/couleurs_cartes.dart';
import 'package:ca_joue/widgets/page_partie.dart';
import 'package:ca_joue/widgets/pomme/carte_joueur.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show pages;

void main() {
  late Directory dossier;
  final joues = <Son>[];

  setUpAll(() async {
    dossier = Directory.systemTemp.createTempSync('sons_test');
    Hive.init(dossier.path);
    await Hive.openBox('settings_box');
  });
  setUp(() {
    joues.clear();
    Sons.sortie = joues.add;
  });
  tearDownAll(() async {
    Sons.sortie = null;
    await Hive.close();
    dossier.deleteSync(recursive: true);
  });

  test('Chaque son a son fichier', () {
    final fichiers = {
      for (final f in Directory('assets/sons').listSync())
        f.uri.pathSegments.last,
    };
    expect(fichiers, {for (final son in Son.values) '${son.name}.wav'});
    // Même ordre que la table du script, pour s'y retrouver
    final table = RegExp(r"^    '(\w+)':", multiLine: true)
        .allMatches(File('outils/sons.py').readAsStringSync())
        .map((m) => m[1]);
    expect(table, Son.values.map((s) => s.name));
  });

  testWidgets('Le son le plus important remplace celui du bouton', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: construireTheme(palettesThemes[ThemeApp.clair]!),
        home: Scaffold(
          body: Column(
            children: [
              TextButton(onPressed: () {}, child: const Text('Simple')),
              TextButton(
                onPressed: () {
                  Sons.jouer(Son.victoire);
                  Sons.jouer(Son.pli);
                },
                child: const Text('Gagner'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Simple'));
    await tester.pumpAndSettle();
    expect(joues, [Son.bouton]);

    await tester.tap(find.text('Gagner'));
    await tester.pumpAndSettle();
    expect(joues, [Son.bouton, Son.victoire]);

    await tester.runAsync(() => Sons.definirVolume(0));
    await tester.tap(find.text('Simple'));
    await tester.pumpAndSettle();
    expect(joues, hasLength(2), reason: 'volume à zéro');
  });

  testWidgets('Pomme : un son par action', (tester) async {
    await tester.runAsync(() => Sons.definirVolume(50));
    SharedPreferences.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface'
      '.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage([null]),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: construireTheme(palettesThemes[ThemeApp.clair]!),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Page_Pomme_game(
          nompartie: 'Test',
          objectif: '2',
          joueurs: [
            {'id': 'invite_1', 'nom': 'Jo'},
            {'id': 'invite_2', 'nom': 'Lou'},
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final carte = tester.widgetList<CarteJoueurPomme>(
      find.byType(CarteJoueurPomme),
    );
    Future<void> faire(VoidCallback action) async {
      action();
      await tester.pumpAndSettle();
    }

    await faire(carte.first.onPoint);
    await faire(carte.first.onPomme);
    await faire(carte.first.onPoint);
    await faire(carte.first.onPoint); // objectif atteint
    expect(joues, [Son.pointPomme, Son.pomme, Son.pointPomme, Son.victoire]);
  });

  testWidgets('On ne quitte pas une partie par le bord ni par retour', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface'
      '.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage([null]),
    );
    await tester.runAsync(() => Sons.definirVolume(50));
    await tester.pumpWidget(
      MaterialApp(
        theme: construireTheme(palettesThemes[ThemeApp.clair]!),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SizedBox(),
      ),
    );
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    Future<void> glisser() async {
      final doigt = await tester.startGesture(const Offset(5, 300));
      for (var i = 0; i < 10; i++) {
        await doigt.moveBy(const Offset(60, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await doigt.up();
      await tester.pumpAndSettle();
    }

    Future<void> retour() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    // Le même geste quitte bien une page ordinaire
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();
    await glisser();
    expect(find.byType(Scaffold), findsNothing);

    for (final nom in ['jass_jeu', 'rams_jeu', 'pomme_jeu']) {
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              pages[nom]?.call() ??
              const Page_Pomme_game(
                nompartie: 'Test',
                objectif: '7',
                joueurs: [
                  {'id': 'invite_1', 'nom': 'Jo'},
                  {'id': 'invite_2', 'nom': 'Lou'},
                ],
              ),
        ),
      );
      await tester.pumpAndSettle();
      final page = find.byType(PagePartie);
      await glisser(); // ouvre l'historique
      expect(page, findsOneWidget, reason: nom);
      await retour(); // le ferme
      expect(find.byType(Drawer), findsNothing, reason: nom);
      await retour();
      expect(page, findsOneWidget, reason: nom);

      joues.clear();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(joues, [Son.menuPartie], reason: nom);
      await retour(); // ferme le menu
      expect(page, findsOneWidget, reason: nom);
      if (nom == 'jass_jeu') {
        joues.clear();
        await tester.tap(find.byType(SymboleCouleur).first);
        await tester.pumpAndSettle();
        expect(joues, [Son.atout]);
        await tester.tap(find.text('Graphique'));
        await tester.pumpAndSettle();
        expect(joues, [Son.atout, Son.graphique]);
        nav.pop();
        await tester.pumpAndSettle();
      }
      nav.popUntil((r) => r.isFirst); // comme « Quitter »
      await tester.pumpAndSettle();
      expect(page, findsNothing, reason: nom);
    }
  });
}
