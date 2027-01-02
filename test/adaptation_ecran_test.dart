/// ============================================================================
/// adaptation_ecran_test.dart — Les pages tiennent sur toutes les tailles.
///
/// Contenu principal :
///  - ouvre les pages principales sur plusieurs écrans et dans deux langues ;
///    un débordement fait échouer le test.
///  - les curseurs de « Ramasse 36 » se règlent et se réinitialisent.
///  - CAPTURES=/dossier dans l'environnement : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/l10n/l10n_ext.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/reglage_chute.dart';
import 'package:ca_joue/pages/Page_Autres_Jeux_Selection.dart';
import 'package:ca_joue/pages/Page_Regles.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/pages/Page_compte.dart';
import 'package:ca_joue/pages/jass/Page_Jass_game.dart';
import 'package:ca_joue/pages/jass/Page_Jass_setup.dart';
import 'package:ca_joue/pages/mise/Page_Mise_setup.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_setup.dart';
import 'package:ca_joue/pages/rams/Page_Rams_game.dart';
import 'package:ca_joue/pages/rams/Page_Rams_setup.dart';
import 'package:ca_joue/widgets/reglages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const ecrans = [
  Size(320, 568),
  Size(360, 640),
  Size(360, 760),
  Size(412, 915),
  Size(800, 1280),
];

final Map<String, Widget Function()> pages = {
  'autres': () => const Page_Autres_Jeux_Selection(),
  'jass_setup': () => const Page_Jass_setup(),
  'mise_setup': () => const Page_Mise_setup(),
  'pomme_setup': () => const Page_Pomme_setup(),
  'rams_setup': () => const Page_Rams_setup(),
  'rams_jeu': () => const Page_Rams_game(
    nompartie: 'Test',
    objectif: '',
    penalite: '',
    joueurs: [
      {'id': 'invite_1', 'nom': 'Alexandre'},
      {'id': 'invite_2', 'nom': 'Marie-Claude-Bernadette'},
      {'id': 'invite_3', 'nom': 'Jo'},
      {'id': 'invite_4', 'nom': 'Bob'},
      {'id': 'invite_5', 'nom': 'Carl'},
    ],
    donneur: 'invite_2',
  ),
  'jass_jeu': () => const Page_Jass_game(
    nompartie: 'Test',
    objectif: '1000',
    nomequipe1: 'Les Montagnards',
    nomequipe2: 'Les Vaudois',
    joueurequipe1: [
      {'id': 'invite_1', 'nom': 'Alexandre'},
      {'id': 'invite_2', 'nom': 'Marie-Claude'},
    ],
    joueurequipe2: [
      {'id': 'invite_3', 'nom': 'Bernadette'},
      {'id': 'invite_4', 'nom': 'Jo'},
    ],
  ),
  for (final m in ['jass', 'mise', 'pomme', 'rams'])
    'regles_$m': () => Page_Regles(mode: m),
  'stats': () => const Page_Statistiques(),
  'joueurs': () => const Page_Compte(),
};

Future<void> chargerPolices() async {
  final dossier =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> lire(String f) async =>
      ByteData.sublistView(await File('$dossier/$f').readAsBytes());
  final roboto = FontLoader('Roboto');
  for (final g in ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(lire('Roboto-$g.ttf'));
  }
  await roboto.load();
  final paquets =
      jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
          as Map;
  final icones = (paquets['packages'] as List).firstWhere(
    (p) => p['name'] == 'font_awesome_flutter',
  );
  final police = File.fromUri(
    Uri.parse(
      '${icones['rootUri']}/lib/fonts/Font-Awesome-7-Free-Solid-900.otf',
    ),
  );
  await (FontLoader('packages/font_awesome_flutter/FontAwesomeSolid')..addFont(
        police.readAsBytes().then(ByteData.sublistView),
      ))
      .load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(lire('MaterialIcons-Regular.otf'))).load();
}

void main() {
  setUpAll(() async {
    // Écran allumé : pas de téléphone dans les tests, réponse vide
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
          'dev.flutter.pigeon.wakelock_plus_platform_interface'
          '.WakelockPlusApi.toggle',
          (_) async => const StandardMessageCodec().encodeMessage([null]),
        );
    await chargerPolices();
    // En mémoire : aucune écriture sur le disque
    for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
      await Hive.openBox(b, bytes: Uint8List(0));
    }
    SharedPreferences.setMockInitialValues({});
  });
  tearDownAll(Hive.close);

  for (final langue in ['fr', 'de']) {
    for (final ecran in ecrans) {
      final nom = '${langue}_${ecran.width.toInt()}x${ecran.height.toInt()}';
      testWidgets('Pages sans débordement : $nom', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = ecran;
        addTearDown(tester.view.reset);
        await tester.runAsync(
          () => Hive.box('settings_box').put('languageCode', langue),
        );
        await tester.pumpWidget(RepaintBoundary(child: const MyApp()));
        await tester.pumpAndSettle();

        Future<void> verifier(String page) async {
          final erreurs = [];
          for (Object? e; (e = tester.takeException()) != null;) {
            erreurs.add(e);
          }
          final sortie = Platform.environment['CAPTURES'];
          if (sortie != null) {
            final zone = tester.renderObject<RenderRepaintBoundary>(
              find.byType(RepaintBoundary).first,
            );
            await tester.runAsync(() async {
              final image = await zone.toImage();
              final png = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              File(
                '$sortie/${nom}_$page.png',
              ).writeAsBytesSync(png!.buffer.asUint8List());
            });
          }
          expect(erreurs, isEmpty, reason: page);
        }

        await verifier('accueil');
        await tester.tap(find.byIcon(Icons.settings));
        await tester.pumpAndSettle();
        await verifier('parametres');
        final nav = tester.state<NavigatorState>(find.byType(Navigator));
        nav.pop();
        await tester.pumpAndSettle();
        for (final MapEntry(key: page, value: creer) in pages.entries) {
          nav.push(MaterialPageRoute(builder: (_) => creer()));
          await tester.pumpAndSettle();
          await verifier(page);
          nav.pop();
          await tester.pumpAndSettle();
        }
      });
    }
  }

  for (final langue in ['fr', 'de']) {
    testWidgets('Réglages de Ramasse 36 : $langue', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      await tester.runAsync(
        () => Hive.box('settings_box').put('languageCode', langue),
      );
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      final l = tester.element(find.byType(Scaffold).last).l10n;
      Future<void> montrer(Finder f) async {
        await tester.scrollUntilVisible(
          f,
          100,
          // Pas le champ de recherche, qui défile aussi
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
      }

      // Le premier curseur de la page règle le volume des sons
      final curseur = find.descendant(
        of: find.widgetWithText(LigneCurseur, l.chutecartes),
        matching: find.byType(Slider),
      );

      await montrer(find.text(l.ramasse36));
      await tester.tap(find.text(l.ramasse36));
      await tester.pumpAndSettle();
      await montrer(curseur);
      await tester.drag(curseur, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(ReglageChute.cartes.valeur, 0);
      final sortie = Platform.environment['CAPTURES'];
      if (sortie != null) {
        final zone = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        await tester.runAsync(() async {
          final image = await zone.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$sortie/${langue}_reglages_chute.png',
          ).writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      await montrer(find.text(l.reinitialiser));
      await tester.tap(find.text(l.reinitialiser));
      await tester.pumpAndSettle();
      expect(ReglageChute.cartes.valeur, 36);
      expect(tester.takeException(), isNull);
    });
  }
}
