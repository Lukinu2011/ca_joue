/// ============================================================================
/// graphique_et_invites_test.dart — Graphique des points, invités génériques et
/// lancement de la Pomme et du Ram's sans joueurs.
///
/// Contenu principal :
///  - CourbePoints : cumul, heures, pauses, anciennes parties, courbe lisse.
///  - Graphique : ouvert depuis chaque jeu et les statistiques, au toucher.
///  - Invités : numéros libres ; « Compléter » au lancement.
///  - CAPTURES=/dossier : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/l10n/l10n_ext.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/chronometre.dart';
import 'package:ca_joue/models/courbe_points.dart';
import 'package:ca_joue/models/invites.dart';
import 'package:ca_joue/models/rams.dart';
import 'package:ca_joue/pages/Page_Graphique.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/pages/jass/Page_Jass_game.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_setup.dart';
import 'package:ca_joue/pages/rams/Page_Rams_game.dart';
import 'package:ca_joue/pages/rams/Page_Rams_setup.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/widgets/graphique_points.dart';
import 'package:ca_joue/widgets/jeu_equipes/saisie.dart';
import 'package:ca_joue/widgets/jeu_equipes/table_joueurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices, ecrans;

EvenementPoints ev(double a, double b, [int? heure]) =>
    (gains: {0: a, 1: b}, heure: heure);

List<Map<String, String>> joueurs(String noms) => [
  for (final n in noms.split(' ')) {'id': n.toLowerCase(), 'nom': n},
];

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
  });
  tearDownAll(Hive.close);
  tearDown(() => Chronometre.horloge = DateTime.now);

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

  Future<void> ouvrir(
    WidgetTester tester,
    Widget page, {
    Size ecran = const Size(360, 760),
    ThemeApp? theme,
    Future<void> Function()? donnees,
  }) async {
    await tester.runAsync(() async {
      for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
        await Hive.box(b).clear();
      }
      GestionComptes.revisionParties++;
      await Hive.box('settings_box').put('languageCode', 'fr');
      if (theme != null) {
        await Hive.box('settings_box').put('themeApp', theme.name);
      }
      await donnees?.call();
    });
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = ecran;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RepaintBoundary(child: MyApp()));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute(builder: (_) => page));
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  // ================= CALCUL =================
  test('Scores cumulés selon les heures, sans les pauses', () {
    final c = CourbePoints(
      noms: ['A', 'B'],
      evenements: [
        ev(100, 57, 60),
        ev(20, 0, 60), // même moment
        ev(0, 157, 300),
        ev(157, 0, 7300), // après une pause de 300 à 7200
      ],
      pauses: [(300, 7200)],
    );
    expect(c.parHeure, isTrue);
    expect(c.x, [0, 60, 300, 400]);
    expect(c.scores, [
      [0, 120, 120, 277],
      [0, 57, 214, 214],
    ]);
    expect(c.plusProche(200), 2);
    expect(c.plusProche(-50), 0);

    // Par actions : même les actions du même moment sont séparées
    final a = c.parActions;
    expect(a.parHeure, isFalse);
    expect(a.x, [0, 1, 2, 3, 4]);
    expect(a.scores.first, [0, 100, 120, 120, 277]);
    expect(c.seule(1).parActions.scores, [
      [0, 57, 57, 214, 214],
    ]);
  });

  test('Ancienne partie sans heures : une action par pas', () {
    final c = CourbePoints(noms: ['A', 'B'], evenements: [ev(1, 2), ev(3, 4)]);
    expect(c.parHeure, isFalse);
    expect(c.x, [0, 1, 2]);
    expect(CourbePoints(noms: ['A'], evenements: []).vide, isTrue);
  });

  test('Courbe lisse : jamais plus haut ni plus bas que les scores', () {
    final hasard = Random(3);
    for (var essai = 0; essai < 200; essai++) {
      final x = [0.0], y = [0.0];
      for (var i = 0; i < 12; i++) {
        x.add(x.last + 0.1 + hasard.nextDouble() * 100);
        y.add(y.last + hasard.nextInt(260) - 60);
      }
      final m = CourbePoints.tangentes(x, y);
      for (var i = 0; i < x.length - 1; i++) {
        final h = x[i + 1] - x[i];
        final p1 = y[i] + m[i] * h / 3, p2 = y[i + 1] - m[i + 1] * h / 3;
        for (var t = 0.0; t <= 1; t += 0.05) {
          final u = 1 - t;
          final v =
              u * u * u * y[i] +
              3 * u * u * t * p1 +
              3 * u * t * t * p2 +
              t * t * t * y[i + 1];
          expect(v, greaterThanOrEqualTo(min(y[i], y[i + 1]) - 1e-6));
          expect(v, lessThanOrEqualTo(max(y[i], y[i + 1]) + 1e-6));
        }
      }
    }
  });

  test('Graduations rondes', () {
    expect(CourbePoints.graduations(0, 1000), [0, 500, 1000]);
    expect(CourbePoints.graduations(0, 7), [0, 2, 4, 6, 8]);
    expect(CourbePoints.graduations(-12, 21), [-20, -10, 0, 10, 20, 30]);
    expect(CourbePoints.graduations(0, 1), [0, 1]); // points entiers
  });

  test("Ram's : valeurs", () {
    final e = CourbePoints.evenementRams([3, 0, null, 2], 5, 9);
    expect(e.gains, {0: 3.0, 1: -5.0, 3: 2.0});
    expect(e.heure, 9);
  });

  // ================= ÉCRANS =================
  testWidgets('Jass : graphique depuis la partie, au toucher', (tester) async {
    var heure = DateTime(2026, 1, 1, 20);
    Chronometre.horloge = () => heure;
    await ouvrir(
      tester,
      Page_Jass_game(
        nompartie: '',
        objectif: '1000',
        nomequipe1: 'Rouges',
        nomequipe2: 'Bleus',
        joueurequipe1: joueurs('Anna Bob'),
        joueurequipe2: joueurs('Carl Dora'),
      ),
      donnees: () => AffichageJeu.definirDemandeNoms(DemandeNoms.jamais),
    );
    await toucher(tester, find.text('Graphique'));
    expect(find.text('Aucun point enregistré'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    for (final p in ['100', '30', '157', '80', '20', '120']) {
      heure = heure.add(const Duration(minutes: 7));
      await tester.enterText(find.byType(ChampPoints).first, p);
      await tester.pumpAndSettle();
      await toucher(tester, find.byType(BoutonValider));
    }
    await toucher(tester, find.text('Graphique'));
    expect(find.text('507 pts'), findsOneWidget);
    expect(find.text('435 pts'), findsOneWidget);
    await capture(tester, 'g1_jass');

    // Au début, puis en glissant vers la fin
    final zone = tester.getRect(
      find.descendant(
        of: find.byType(GraphiquePoints),
        matching: find.byType(GestureDetector),
      ).first,
    );
    final doigt = await tester.startGesture(
      Offset(zone.left + zone.width * 0.32, zone.center.dy),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('7 min'), findsOneWidget);
    expect(find.text('100 pts'), findsOneWidget);
    await doigt.moveTo(Offset(zone.left + zone.width * 0.6, zone.center.dy));
    await tester.pump();
    await doigt.moveTo(Offset(zone.right - 8, zone.center.dy));
    await tester.pump();
    expect(find.text('507 pts'), findsOneWidget);
    await doigt.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets("Pomme et Ram's : graphique depuis la partie", (tester) async {
    await ouvrir(
      tester,
      Page_Pomme_game(
        nompartie: '',
        objectif: '7',
        joueurs: joueurs('Anna Bob Carl'),
      ),
    );
    await toucher(tester, find.text('Point').first);
    await toucher(tester, find.text('Pomme').last);
    await toucher(tester, find.text('Graphique'));
    expect(find.text('1 pts'), findsOneWidget);
    expect(find.text('-1 pts'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator))
      ..pop()
      ..pop();
    await tester.pumpAndSettle();

    tester.state<NavigatorState>(find.byType(Navigator)).push(
      MaterialPageRoute(
        builder: (_) => Page_Rams_game(
          nompartie: '',
          objectif: '',
          penalite: '',
          joueurs: joueurs('Anna Bob'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await toucher(tester, find.text('Graphique'));
    expect(find.byType(Page_Graphique), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Statistiques : graphique d\'une partie terminée', (
    tester,
  ) async {
    await ouvrir(
      tester,
      const Page_Statistiques(),
      donnees: () => GestionComptes.enregistrerPartie(
        PartieEnregistree(
          mode: 'rams',
          id: '1',
          dateInt: 1,
          objectif: 6,
          joueursRams: const [
            JoueurPartie(id: 'invite_a', nom: 'Anna'),
            JoueurPartie(id: 'invite_b', nom: 'Bob'),
          ],
          toursRams: const [TourRams([5, 0]), TourRams([2, 3])],
        ),
      ),
    );
    await toucher(tester, find.text("Ram's"));
    await toucher(tester, find.text('Parties').first);
    await toucher(tester, find.byIcon(Icons.show_chart));
    expect(find.text('7 pts'), findsOneWidget);
    expect(find.text('-2 pts'), findsOneWidget);
    expect(find.text('Action 2'), findsNothing); // seulement dans le dessin
  });

  final hasard = Random(7);
  CourbePoints exemple(int nb) => CourbePoints(
    noms: [for (var i = 0; i < nb; i++) 'Joueur au nom assez long $i'],
    objectifs: [(nom: null, valeur: 21)],
    evenements: [
      for (var t = 1; t <= 14; t++)
        (
          gains: {
            for (var i = 0; i < nb; i++)
              i: hasard.nextInt(6) == 0 ? -5.0 : hasard.nextInt(4).toDouble(),
          },
          heure: t * 260 + hasard.nextInt(120),
        ),
    ],
  );
  for (final (nom, ecran, theme, nb) in [
    for (final e in ecrans) ('${e.width.toInt()}x${e.height.toInt()}', e, null, 9),
    ('clair', const Size(360, 760), ThemeApp.clair, 4),
    ('sombre', const Size(360, 760), ThemeApp.sombre, 4),
  ]) {
    testWidgets('Graphique sans débordement : $nom', (tester) async {
      await ouvrir(
        tester,
        Page_Graphique(courbe: exemple(nb)),
        ecran: ecran,
        theme: theme,
      );
      await capture(tester, 'g2_$nom');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Graphique : temps ou actions', (tester) async {
    addTearDown(
      () => AffichageJeu.definirGraphiqueParActions(false),
    );
    await ouvrir(tester, Page_Graphique(courbe: exemple(3)));
    final zone = find
        .descendant(
          of: find.byType(GraphiquePoints),
          matching: find.byType(GestureDetector),
        )
        .first;
    await tester.tap(zone);
    await tester.pumpAndSettle();
    expect(find.textContaining(' min'), findsOneWidget);

    await toucher(tester, find.text('Actions'));
    expect(AffichageJeu.graphiqueParActions, isTrue);
    expect(find.text('Score'), findsOneWidget, reason: 'retour à la fin');
    await tester.tap(zone);
    await tester.pumpAndSettle();
    expect(find.textContaining('Action '), findsOneWidget);
    await capture(tester, 'g3_actions');

    await toucher(tester, find.text('Temps'));
    expect(AffichageJeu.graphiqueParActions, isFalse);
    expect(tester.takeException(), isNull);

    // Sans heures, rien à choisir
    final ancienne = CourbePoints(noms: ['A', 'B'], evenements: [ev(1, 2)]);
    await ouvrir(tester, Page_Graphique(courbe: ancienne));
    expect(find.text('Temps'), findsNothing);
  });

  // ================= INVITÉS ET LANCEMENT =================
  testWidgets('Invité générique : premier numéro libre', (tester) async {
    await ouvrir(tester, const SizedBox());
    final l = tester.element(find.byType(SizedBox).last).l10n;
    final presents = [
      {'id': 'invite_x', 'nom': 'Invité 1'},
      {'id': 'invite_y', 'nom': 'Invité 3'},
    ];
    final a = inviteGenerique(l, presents);
    final b = inviteGenerique(l, [...presents, a]);
    expect(a['nom'], 'Invité 2');
    expect(b['nom'], 'Invité 4');
    expect(a['id'], startsWith('invite_'));
    expect(a['id'], isNot(b['id']));
  });

  for (final (nom, page) in [
    ('pomme', const Page_Pomme_setup()),
    ('rams', const Page_Rams_setup()),
  ]) {
    testWidgets('$nom sans joueurs : compléter puis jouer', (tester) async {
      await ouvrir(tester, page);
      await toucher(tester, find.text('Commencer'));
      expect(find.textContaining('au moins 2 joueurs'), findsOneWidget);
      await capture(tester, 'i1_$nom');
      await toucher(tester, find.byIcon(Icons.remove).last);
      expect(find.text('3'), findsWidgets);
      await toucher(tester, find.text('Compléter'));
      expect(find.byType(SiegeJoueur), findsNWidgets(3));
      expect(find.text('Invité 3'), findsOneWidget);
      await toucher(tester, find.text('Valider'));
      expect(find.text('Invité 1'), findsOneWidget);
      expect(find.text('Graphique'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Pomme : choisir les joueurs, puis annuler', (tester) async {
    await ouvrir(tester, const Page_Pomme_setup());
    await toucher(tester, find.text('Commencer'));
    await toucher(tester, find.text('Choisir les joueurs'));
    expect(find.byType(SiegeJoueur), findsNothing);
    await toucher(tester, find.text('Ajouter un joueur').first);
    await capture(tester, 'i2_choix');
    await toucher(tester, find.text('Invité sans nom'));
    expect(find.byType(SiegeJoueur), findsOneWidget);
    await toucher(tester, find.text('Valider'));
    // Toujours un seul joueur : demandé de nouveau
    expect(find.textContaining('au moins 2 joueurs'), findsOneWidget);
    await toucher(tester, find.text('Annuler'));
    expect(find.text('Joueurs (1)'), findsOneWidget);
    expect(find.byType(Page_Pomme_game), findsNothing);
  });
}
