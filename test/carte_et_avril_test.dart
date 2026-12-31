/// ============================================================================
/// carte_et_avril_test.dart — Carte des parties, 1er avril et questions « qui ? ».
///
/// Contenu principal :
///  - Carte : repères, liste, nom d'un lieu, page vide ; sans internet.
///  - Position : seulement si le réglage est activé.
///  - 1er avril : poissons sur l'accueil et à la place des pommes.
///  - Jass : qui annonce, dernier pli par équipe (trois réglages).
/// ============================================================================
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/calcul_pins.dart';
import 'package:ca_joue/compte_joueur.dart';
import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/localisation.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/lieu.dart';
import 'package:ca_joue/models/pins.dart';
import 'package:ca_joue/models/premier_avril.dart';
import 'package:ca_joue/pages/Page_Carte.dart';
import 'package:ca_joue/pages/Page_Parametre.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/pages/jass/Page_Jass_game.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/widgets/jeu_equipes/choix_joueur.dart';
import 'package:ca_joue/widgets/jeu_equipes/saisie.dart';
import 'package:ca_joue/widgets/medaille_pin.dart';
import 'package:ca_joue/widgets/poissons_avril.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices, ecrans;

/// Un carré transparent : pas d'internet dans les tests.
class _TuilesVides extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates c, TileLayer options) => MemoryImage(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    ),
  );
}

List<Map<String, String>> joueurs(String noms) => [
  for (final n in noms.split(' ')) {'id': n.toLowerCase(), 'nom': n},
];

Widget jass() => Page_Jass_game(
  nompartie: '',
  objectif: '1000',
  nomequipe1: 'Rouges',
  nomequipe2: 'Bleus',
  joueurequipe1: joueurs('Anna Bob'),
  joueurequipe2: joueurs('Carl Dora'),
);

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
    Page_Carte.tuiles = _TuilesVides();
  });
  tearDownAll(Hive.close);
  tearDown(() {
    PremierAvril.horloge = DateTime.now;
    Localisation.chercher = () async => null;
  });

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
    Future<void> Function()? donnees,
  }) async {
    await tester.runAsync(() async {
      for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
        await Hive.box(b).clear();
      }
      GestionComptes.revisionParties++;
      await Hive.box('settings_box').put('languageCode', 'fr');
      await donnees?.call();
    });
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = ecran;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RepaintBoundary(child: MyApp()));
    await tester.pump(const Duration(seconds: 1));
  }

  void ouvrir(WidgetTester tester, Widget page) => tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(MaterialPageRoute(builder: (_) => page));

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  Future<void> parties() async {
    for (final (i, lieu) in const [
      Lieu(46.5191, 6.6335),
      Lieu(46.5192, 6.6335),
      Lieu(46.9480, 7.4474),
    ].indexed) {
      await GestionComptes.enregistrerPartie(
        PartieEnregistree(
          mode: 'jass',
          id: '$i',
          dateInt: DateTime(2026, 6, 1, 12, i).millisecondsSinceEpoch,
          objectif: 1000,
          nom: 'Soirée $i',
          lieu: lieu,
          equipe1: const [JoueurPartie(id: 'a')],
          equipe2: const [JoueurPartie(id: 'b')],
        ),
      );
    }
    CalculPins.prendreNouveaux();
  }

  for (final ecran in ecrans) {
    testWidgets('Carte sans débordement : $ecran', (tester) async {
      await demarrer(tester, ecran: ecran, donnees: parties);
      ouvrir(tester, const Page_Statistiques());
      await tester.pumpAndSettle();
      await toucher(tester, find.byIcon(Icons.map));
      expect(find.text('2 parties'), findsOneWidget);
      expect(find.text('1 partie'), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);
      if (ecran.width == 360) await capture(tester, 'k1_carte');

      await toucher(tester, find.byIcon(Icons.list).first);
      expect(find.textContaining('Soirée 1'), findsOneWidget);
      expect(find.textContaining('Soirée 2'), findsNothing);
      if (ecran.width == 360) await capture(tester, 'k2_lieu');
      await toucher(tester, find.byIcon(Icons.edit));
      await tester.enterText(find.byType(TextField).last, 'Chez Anna');
      await tester.runAsync(() async {
        await tester.tap(find.text('Valider'));
        await Future<void>.delayed(const Duration(milliseconds: 40));
      });
      await tester.pumpAndSettle();
      expect(find.text('Chez Anna'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Carte vide : dit comment l\'activer', (tester) async {
    await demarrer(tester);
    ouvrir(tester, const Page_Carte());
    await tester.pumpAndSettle();
    expect(find.textContaining('Enregistrer le lieu'), findsOneWidget);
  });

  test('Position : seulement si activée', () async {
    await Hive.box('settings_box').clear();
    var recherches = 0;
    Localisation.chercher = () async {
      recherches++;
      return const Lieu(46, 7);
    };
    Localisation.preparer();
    expect(await Localisation.lire(), isNull);
    expect(recherches, 0);
    await Hive.box('settings_box').put('enregistrerLieux', true);
    Localisation.preparer();
    expect((await Localisation.lire())!.latitude, 46);
    await Localisation.lire(); // revanche : même position
    expect(recherches, 1);
    Localisation.chercher = () async => throw Exception('panne');
    Localisation.preparer();
    expect(await Localisation.lire(), isNull);
    await Localisation.desactiver();
    expect(await Localisation.lire(), isNull);
  });

  testWidgets('Position lente, double appui : une seule partie', (
    tester,
  ) async {
    await demarrer(
      tester,
      donnees: () => Hive.box('settings_box').put('enregistrerLieux', true),
    );
    await tester.runAsync(
      () => AffichageJeu.definirDemandeNoms(DemandeNoms.jamais),
    );
    Localisation.chercher = () => Future.delayed(
      const Duration(milliseconds: 300),
      () => const Lieu(46.5, 6.6),
    );
    ouvrir(tester, jass());
    await tester.pumpAndSettle(const Duration(milliseconds: 20));
    final dynamic etat = tester.state(find.byType(Page_Jass_game));
    expect(etat.mounted, isTrue);
    await tester.enterText(find.byType(ChampPoints).first, '100');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BoutonValider));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await toucher(tester, find.textContaining('Terminer').last);
    await toucher(tester, find.text('Terminer').last);
    Localisation.preparer();
    final accueil = find.text("Revenir à l'accueil");
    await tester.ensureVisible(accueil);
    await tester.tap(accueil);
    await tester.tap(accueil);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pumpAndSettle();
    final partie = GestionComptes.recupererToutesLesParties().single;
    expect(partie.lieu!.latitude, 46.5);
  });

  testWidgets('1er avril : poissons, seulement ce jour-là', (tester) async {
    PremierAvril.horloge = () => DateTime(2027, 4, 1, 12);
    await demarrer(tester);
    final poissons = find.descendant(
      of: find.byType(PoissonsAvril),
      matching: find.byWidgetPredicate(
        (w) => w is FaIcon && w.semanticLabel == null,
      ),
    );
    expect(poissons, findsNWidgets(6));
    await capture(tester, 'v1_accueil');
    // Les boutons restent utilisables
    await tester.tap(find.text('Joueurs'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Rechercher un joueur'), findsNothing); // aucun compte
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump(const Duration(seconds: 1));

    ouvrir(
      tester,
      Page_Pomme_game(
        nompartie: '',
        objectif: '7',
        joueurs: joueurs('Anna Bob'),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Poisson'), findsNWidgets(2));
    await capture(tester, 'v2_pomme');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Les autres jours : rien', (tester) async {
    PremierAvril.horloge = () => DateTime(2027, 4, 2);
    await demarrer(tester);
    await tester.pumpAndSettle(); // aucune animation en cours
    expect(find.byIcon(FontAwesomeIcons.fish.data), findsNothing);
  });

  Future<Map> partieAuto() async => jsonDecode(
        (await SharedPreferences.getInstance()).getString('jass_auto_save')!,
      )
      as Map;

  Future<void> points(WidgetTester tester, String p) async {
    await tester.enterText(find.byType(ChampPoints).first, p);
    await tester.pumpAndSettle();
    await toucher(tester, find.byType(BoutonValider));
  }

  testWidgets('Qui annonce et dernier pli, écran normal', (tester) async {
    await demarrer(tester);
    ouvrir(tester, jass());
    await tester.pumpAndSettle();
    await toucher(tester, find.widgetWithText(ElevatedButton, 'Annonces').first);
    await toucher(tester, find.textContaining('Stöck').last);
    expect(find.text('Qui a annoncé ?'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Carl'), findsNothing);
    await capture(tester, 'q1_annonce');
    await toucher(tester, find.widgetWithText(FilledButton, 'Bob'));
    expect(find.byType(AlertDialog), findsNothing);

    // Un bouton par équipe, sans fenêtre
    await toucher(tester, find.text('Dernier pli').last);
    await capture(tester, 'q2_pli');
    await points(tester, '100');
    expect(find.byType(AlertDialog), findsNothing);
    var h = (await partieAuto())['historique'] as List;
    expect(h.first['annoncePar'], 'bob');
    expect(h.last['dernierPli'], 2);

    // Match : à l'équipe qui a tout fait ; facultatif : on peut valider sans
    await points(tester, '257');
    await points(tester, '80');
    h = (await partieAuto())['historique'] as List;
    expect(h[2]['dernierPli'], 1);
    expect(h[3].containsKey('dernierPli'), isFalse);

    // Annuler remet l'équipe choisie
    await toucher(tester, find.byIcon(Icons.menu));
    await toucher(tester, find.text('Annuler la dernière action'));

    // Obligatoire : il faut choisir avant de valider
    await tester.runAsync(
      () => AffichageJeu.definirDemandeNoms(DemandeNoms.obligatoire),
    );
    await tester.enterText(find.byType(ChampPoints).first, '80');
    await tester.pumpAndSettle();
    expect(find.text('Choisissez le dernier pli'), findsOneWidget);
    await toucher(tester, find.text('Dernier pli').first);
    await toucher(tester, find.byType(BoutonValider));
    h = (await partieAuto())['historique'] as List;
    expect(h.length, 4);
    expect(h.last['dernierPli'], 1);

    await toucher(tester, find.text('Historique'));
    await toucher(tester, find.textContaining('Tour n°1'));
    expect(find.textContaining('· Bob'), findsOneWidget);
    expect(find.textContaining('Dernier pli : Bleus'), findsOneWidget);
    await capture(tester, 'q3_historique');
  });

  for (final ecran in ecrans) {
    testWidgets('Qui annonce, face à face : $ecran', (tester) async {
      await demarrer(
        tester,
        ecran: ecran,
        donnees: () =>
            AffichageJeu.definirDisposition('jass', Disposition.faceAFace),
      );
      ouvrir(tester, jass());
      await tester.pumpAndSettle();
      await toucher(
        tester,
        find.widgetWithText(ElevatedButton, 'Annonces').last,
      );
      await toucher(tester, find.textContaining('Cinquante').first);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(ListeJoueursAChoisir), findsOneWidget);
      if (ecran == ecrans.first) await capture(tester, 'q4_face');
      await toucher(tester, find.widgetWithText(FilledButton, 'Anna'));
      expect(find.byType(ListeJoueursAChoisir), findsNothing);
      final h = (await partieAuto())['historique'] as List;
      expect(h.single['annoncePar'], 'anna');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Raretés et réglages', (tester) async {
    await demarrer(
      tester,
      donnees: () => GestionComptes.sauvegarderCompte(
        CompteJoueur(id: 'a', prenom: 'Anna', nom: ''),
      ),
    );
    ouvrir(
      tester,
      Scaffold(
        body: Wrap(
          children: [
            for (final r in RaretePin.values)
              for (final p
                  in pinsDisponibles.where((p) => p.rarete == r).take(4))
                MedaillePin(pin: p, taille: 84),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'x1_raretes');
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    ouvrir(
      tester,
      Page_Parametre(
        onThemeChanged: (_) {},
        actuelTheme: ThemeApp.clair,
        onLanguageChanged: (_) {},
        actuelLocale: const Locale('fr'),
        egaliteraobjectif: false,
        onEgaliterAObjectifChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Carte des parties'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await toucher(tester, find.text('Carte des parties'));
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('Enregistrer le lieu des parties'), findsOneWidget);
    await capture(tester, 'x2_reglage');
    expect(tester.takeException(), isNull);
  });
}
