/// ============================================================================
/// rams_test.dart — Partie de Ram's.
///
/// Contenu principal :
///  - Calcul : plis, pénalité, passe, places à égalité.
///  - Partie : saisie d'un tour, annulation, sauvegarde, fin, statistiques.
///  - CAPTURES=/dossier dans l'environnement : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/rams.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/pages/rams/Page_Rams_game.dart';
import 'package:ca_joue/pages/rams/Page_Rams_setup.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/widgets/jeu_equipes/saisie.dart';
import 'package:ca_joue/widgets/rams/carte_joueur_rams.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices;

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

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
          'dev.flutter.pigeon.wakelock_plus_platform_interface'
          '.WakelockPlusApi.toggle',
          (_) async => const StandardMessageCodec().encodeMessage([null]),
        );
    await chargerPolices();
    for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
      await Hive.openBox(b, bytes: Uint8List(0));
    }
    await Hive.box('settings_box').put('languageCode', 'fr');
  });
  tearDownAll(Hive.close);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> ouvrir(WidgetTester tester, Widget page) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 760);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(child: const MyApp()));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute(builder: (_) => page));
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  Finder choix(String nom, String valeur) => find.descendant(
    of: find.descendant(
      of: find.widgetWithText(CarteJoueurRams, nom),
      matching: find.byType(ChoixPlis),
    ),
    matching: find.text(valeur),
  );

  int score(WidgetTester tester, String nom) => tester
      .widget<CarteJoueurRams>(find.widgetWithText(CarteJoueurRams, nom))
      .score;

  bool validable(WidgetTester tester) =>
      tester.widget<BoutonValider>(find.byType(BoutonValider)).actif;

  Future<void> tour(WidgetTester tester, Map<String, String> plis) async {
    for (final MapEntry(key: nom, value: valeur) in plis.entries) {
      await toucher(tester, choix(nom, valeur));
    }
    await toucher(tester, find.text('Valider les points'));
  }

  test('Calcul des points', () {
    const scores = ScoresRams(
      tours: [
        [3, 2, 0, null],
        [2, 3, null, 0],
      ],
      nbJoueurs: 4,
      penalite: 5,
    );
    expect([for (var j = 0; j < 4; j++) scores.score(j)], [5, 5, -5, -5]);
    expect([for (var j = 0; j < 4; j++) scores.place(j)], [1, 1, 3, 3]);
    expect([scores.rams(2), scores.passes(2)], [1, 1]);
    expect([scores.resultat(0), scores.resultat(2)], ['nul', 'defaite']);
    expect(scores.atteint(5), isTrue);
    expect(scores.atteint(6), isFalse);
  });

  testWidgets('Partie complète', (tester) async {
    await ouvrir(tester, const Page_Rams_setup());
    final dynamic setup = tester.state(find.byType(Page_Rams_setup));
    setup.appliquerConfiguration({
      'nompartie': 'Vendredi',
      'objectif': '6',
      'penalite': '3',
      'joueur': [
        for (final n in ['Anna', 'Bob', 'Carl']) {'id': 'invite_$n', 'nom': n},
      ],
    });
    await tester.pump(const Duration(seconds: 6)); // message affiché
    await tester.pumpAndSettle();
    await capture(tester, 'r1_setup');
    await toucher(tester, find.text('Commencer'));
    expect(find.byType(Page_Rams_game), findsOneWidget);

    expect(validable(tester), isFalse);
    await toucher(tester, choix('Anna', '4'));
    expect(find.text('Plis à répartir : 1'), findsOneWidget);
    await toucher(tester, choix('Bob', '2')); // plus que 1 pli : refusé
    expect(find.text('Plis à répartir : 1'), findsOneWidget);
    await toucher(tester, choix('Bob', '1'));
    expect(validable(tester), isFalse, reason: 'Carl : passe ou rams ?');
    expect(find.text('Indiquez chaque joueur'), findsOneWidget);
    await toucher(tester, choix('Carl', '0'));
    await capture(tester, 'r2_saisie');
    await toucher(tester, find.text('Valider les points'));
    expect(
      [for (final n in ['Anna', 'Bob', 'Carl']) score(tester, n)],
      [4, 1, -3],
    );
    await capture(tester, 'r3_partie');

    // Annuler remet le tour dans la saisie
    await toucher(tester, find.byIcon(Icons.menu));
    await toucher(tester, find.text('Annuler la dernière action'));
    expect(score(tester, 'Anna'), 0);
    expect(validable(tester), isTrue);
    await toucher(tester, find.text('Valider les points'));

    await toucher(tester, find.text('Historique'));
    expect(find.text("Ram's : -3 pts"), findsOneWidget);
    await capture(tester, 'r4_historique');
    await tester.tapAt(const Offset(355, 300));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final sauvegarde = jsonDecode(prefs.getString('rams_auto_save')!) as Map;
    expect(sauvegarde['tours'], [
      [4, 1, 0],
    ]);

    await tour(tester, {'Anna': '3', 'Bob': '2', 'Carl': 'Passe'});
    expect(find.text('Anna a remporté la partie !'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capture(tester, 'r5_fin');
    await toucher(tester, find.text("Revenir à l'accueil"));
    expect(prefs.getString('rams_auto_save'), isNull);

    final partie = GestionComptes.recupererToutesLesParties().single;
    expect(partie.mode, 'rams');
    expect(partie.toursRams, [
      [4, 1, 0],
      [3, 2, null],
    ]);
    expect(partie.pointsTotaux, 7);
    final anna = partie.statPour('invite_Anna')!;
    expect([anna.resultat, anna.pointsPlies, anna.nbPlis], ['victoire', 7, 7]);
    final carl = partie.statPour('invite_Carl')!;
    expect(
      [carl.resultat, carl.pointsPlies, carl.rams, carl.passes],
      ['defaite', -3, 1, 1],
    );
    final invites = GestionComptes.recupererTousLesJoueursAvecStats();
    expect(invites.every((j) => j.partiesJass.isEmpty), isTrue);
    expect(invites.fold(0, (s, j) => s + j.nbPartiesRams), 3);
  });

  testWidgets('Statistiques', (tester) async {
    await Hive.box('parties_box').clear();
    await GestionComptes.enregistrerPartie(
      const PartieEnregistree(
        mode: 'rams',
        id: '1',
        dateInt: 1,
        nom: 'Vendredi',
        objectif: 6,
        joueursRams: [
          JoueurPartie(id: 'invite_a', nom: 'Anna'),
          JoueurPartie(id: 'invite_b', nom: 'Bob'),
        ],
        toursRams: [
          [5, 0],
          [2, 3],
        ],
      ),
    );
    await ouvrir(tester, const Page_Statistiques());
    expect(find.text('Vendredi'), findsNothing, reason: 'pas dans le Jass');
    await toucher(tester, find.text("Ram's"));
    await capture(tester, 'r6_stats_joueurs');
    await toucher(tester, find.text('Parties').first);
    expect(tester.takeException(), isNull);
    final titre = find.text('Vendredi');
    if (titre.evaluate().isNotEmpty) await toucher(tester, titre);
    await capture(tester, 'r7_stats_parties');
    expect(find.text('7 pts · 0 rams'), findsOneWidget);
    expect(find.text('-2 pts · 1 rams'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Charger une partie, égalité', (tester) async {
    SharedPreferences.setMockInitialValues({
      'rams_auto_save': jsonEncode({
        'nompartie': 'Lundi',
        'objectif': 5,
        'penalite': 5,
        'joueurs': [
          {'id': 'invite_a', 'nom': 'Anna'},
          {'id': 'invite_b', 'nom': 'Bob'},
        ],
        'tours': [
          [3, 2],
        ],
      }),
    });
    await ouvrir(
      tester,
      const Page_Rams_game(
        nompartie: '',
        objectif: '',
        penalite: '',
        joueurs: [],
        ouvrirchargementauto: true,
      ),
    );
    await toucher(tester, find.text('Charger'));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect([score(tester, 'Anna'), score(tester, 'Bob')], [3, 2]);
    await tour(tester, {'Anna': '2', 'Bob': '3'});
    expect(find.text('Égalité ! Anna, Bob'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capture(tester, 'r8_egalite');
  });
}
