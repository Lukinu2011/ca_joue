/// ============================================================================
/// parametres_test.dart — Page des paramètres, tailles du texte et des icônes.
///
/// Contenu principal :
///  - Un choix pour tous les jeux, puis un seul jeu dans « Avancé ».
///  - Recherche : sans accents, dans les menus fermés.
///  - Pages sans débordement, texte et icônes en petit et en grand.
///  - CAPTURES=/dossier : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/compte_joueur.dart';
import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/recherche.dart';
import 'package:ca_joue/pages/Page_Calendrier.dart';
import 'package:ca_joue/pages/Page_Pins.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/theme/app_dimensions.dart';
import 'package:ca_joue/theme/effets_sonores.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices, pages;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMessageHandler(
          'dev.flutter.pigeon.wakelock_plus_platform_interface'
          '.WakelockPlusApi.toggle',
          (_) async => const StandardMessageCodec().encodeMessage([null]),
        );
    await chargerPolices();
    for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
      await Hive.openBox(b, bytes: Uint8List(0));
    }
    SharedPreferences.setMockInitialValues({});
  });
  tearDownAll(Hive.close);

  Future<void> capture(WidgetTester tester, String nom) async {
    final sortie = Platform.environment['CAPTURES'];
    if (sortie == null) return;
    final zone = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    await tester.runAsync(() async {
      final image = await zone.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$sortie/$nom.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> demarrer(
    WidgetTester tester, {
    Size ecran = const Size(360, 760),
    TailleInterface taille = TailleInterface.moyenne,
    String langue = 'fr',
  }) async {
    await tester.runAsync(() async {
      await Hive.box('settings_box').clear();
      await Hive.box('settings_box').put('languageCode', langue);
      await AffichageJeu.definirTailleTexte(taille);
      await AffichageJeu.definirTailleIcones(taille);
    });
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = ecran;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RepaintBoundary(child: MyApp()));
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  test('Recherche : accents, majuscules et plusieurs mots', () {
    expect(correspond('icone', ['Taille des icônes']), isTrue);
    expect(correspond('ICÔNES taille', ['Taille des icônes']), isTrue);
    expect(correspond('taille pomme', ['Taille des icônes']), isFalse);
    expect(correspond('', ['x']), isTrue);
  });

  testWidgets('Volume des effets sonores', (
    tester,
  ) async {
    final joues = <Son>[];
    Sons.sortie = joues.add;
    addTearDown(() => Sons.sortie = null);
    await demarrer(tester);
    await toucher(tester, find.byIcon(Icons.settings));
    final curseur = find.byType(Slider).first;
    await tester.ensureVisible(curseur);
    await tester.pumpAndSettle();
    expect(Sons.volume, Sons.volumeInitial);
    joues.clear();
    await tester.drag(curseur, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(Sons.volume, Sons.volumeMax);
    expect(joues, [Son.points], reason: 'exemple');
    await capture(tester, 'y0_sons');
    await tester.drag(curseur, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(Sons.volume, 0);
    expect(joues, hasLength(1));
    expect(find.byIcon(Icons.volume_off), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Un choix pour tous, puis jeu par jeu', (tester) async {
    await demarrer(tester);
    await toucher(tester, find.byIcon(Icons.settings));
    await capture(tester, 'y1_parametres');
    await toucher(tester, find.text('Affichage des parties'));
    await toucher(tester, find.text('Affichage des points'));
    await toucher(tester, find.text('Barres').last);
    for (final m in ['jass', 'mise', 'pomme', 'rams']) {
      expect(AffichageJeu.barres(m), isTrue, reason: m);
    }
    await capture(tester, 'y2_affichage');
    // Seulement deux jeux ont ce réglage
    await toucher(tester, find.text("Mode d'affichage"));
    await toucher(tester, find.text('Même sens').last);
    expect(AffichageJeu.disposition('jass'), Disposition.memeSens);
    expect(AffichageJeu.disposition('mise'), Disposition.memeSens);

    await toucher(tester, find.text('Avancé'));
    await toucher(tester, find.text('Mise'));
    await capture(tester, 'y3_avance');
    await toucher(tester, find.text('Affichage des points').last);
    await toucher(tester, find.text('Cercles').last);
    expect(AffichageJeu.barres('mise'), isFalse);
    expect(AffichageJeu.barres('jass'), isTrue);
    await tester.enterText(find.byType(TextField), 'parties affichage points');
    await tester.pumpAndSettle();
    expect(find.text('Selon le jeu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recherche et objectif de base', (tester) async {
    await demarrer(tester);
    await toucher(tester, find.byIcon(Icons.settings));
    await tester.enterText(find.byType(TextField), 'objectif de base');
    await tester.pumpAndSettle();
    await capture(tester, 'y4_recherche');
    // Général, Jass et Mise
    expect(find.text('Objectif de base'), findsNWidgets(3));
    await toucher(tester, find.text('Objectif de base').first);
    await tester.enterText(find.byType(TextFormField).last, '2500');
    await toucher(tester, find.text('Valider'));
    expect(AffichageJeu.objectifBase('jass'), 2500);
    expect(AffichageJeu.objectifBase('mise'), 2500);
    expect(find.text('2500 pts'), findsNWidgets(3));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun réglage trouvé'), findsOneWidget);
  });

  testWidgets('Taille du texte et des icônes', (tester) async {
    await demarrer(tester);
    await toucher(tester, find.byIcon(Icons.settings));
    double hauteur() => tester.getSize(find.text('Langue')).height;
    double icone() => tester.getSize(find.byIcon(Icons.language)).height;
    final (texte, dessin) = (hauteur(), icone());
    await toucher(tester, find.text('Taille du texte'));
    await toucher(tester, find.text('Grande').last);
    expect(hauteur(), greaterThan(texte));
    expect(icone(), dessin);
    await toucher(tester, find.text('Taille des icônes'));
    await toucher(tester, find.text('Petite').last);
    expect(icone(), lessThan(dessin));
    await toucher(tester, find.text('Taille des icônes'));
    await toucher(tester, find.text('Moyenne').last);
    expect(icone(), dessin);
  });

  final compte = CompteJoueur(id: 'a', prenom: 'Marie-Claude', nom: 'Test');
  final toutes = {
    ...pages,
    'calendrier': () => const Page_Calendrier(),
    'pins': () => Page_Pins(compte: compte),
    'pomme_jeu': () => const Page_Pomme_game(
      nompartie: 'Test',
      objectif: '7',
      suiviBlind: true,
      blind: 'invite_1',
      joueurs: [
        {'id': 'invite_1', 'nom': 'Marie-Claude-Bernadette'},
        {'id': 'invite_2', 'nom': 'Jo'},
      ],
    ),
  };
  for (final (taille, ecran, langue) in [
    (TailleInterface.grande, const Size(320, 568), 'fr'),
    (TailleInterface.grande, const Size(360, 760), 'de'),
    (TailleInterface.grande, const Size(800, 1280), 'fr'),
    (TailleInterface.petite, const Size(360, 760), 'fr'),
  ]) {
    final nom = '${taille.name}_${langue}_${ecran.width.toInt()}';
    testWidgets('Sans débordement : $nom', (tester) async {
      await tester.runAsync(() => GestionComptes.sauvegarderCompte(compte));
      await demarrer(tester, ecran: ecran, taille: taille, langue: langue);
      Future<void> verifier(String page) async {
        final erreurs = [];
        for (Object? e; (e = tester.takeException()) != null;) {
          erreurs.add(e);
        }
        await capture(tester, 'z_${nom}_$page');
        expect(erreurs, isEmpty, reason: page);
      }

      await verifier('accueil');
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      await verifier('parametres');
      // Tous les réglages, menus dépliés par la recherche
      await tester.enterText(find.byType(TextField), 'e');
      await tester.pumpAndSettle();
      for (var i = 0; i < 12; i++) {
        await verifier('parametres$i');
        await tester.drag(find.byType(ListView), const Offset(0, -450));
        await tester.pumpAndSettle();
      }
      nav.pop();
      await tester.pumpAndSettle();
      for (final MapEntry(key: page, value: creer) in toutes.entries) {
        nav.push(MaterialPageRoute(builder: (_) => creer()));
        await tester.pumpAndSettle();
        await verifier(page);
        nav.pop();
        await tester.pumpAndSettle();
      }
      expect(AppIconSize.facteur, taille.facteur);
    });
  }
}
