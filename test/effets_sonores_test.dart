/// ============================================================================
/// effets_sonores_test.dart — Un son par action, fichiers et réglage du volume.
/// ============================================================================
library;

import 'dart:io';

import 'package:ca_joue/l10n/l10n_ext.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/theme/app_theme.dart';
import 'package:ca_joue/theme/effets_sonores.dart';
import 'package:ca_joue/widgets/pomme/carte_joueur.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    for (final son in Son.values) {
      expect(File('assets/sons/${son.name}.wav').existsSync(), isTrue);
    }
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
                  Sons.jouer(Son.points);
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
    expect(joues, [Son.points, Son.pomme, Son.points, Son.victoire]);
  });
}
