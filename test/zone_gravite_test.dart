/// ============================================================================
/// zone_gravite_test.dart — « Ramasse 36 » : chute des boutons.
///
/// Contenu principal :
///  - capteurs simulés ; chute, collisions, secousses,
///    impulsion, doigt, navigation.
///  - pump(durée) et non pumpAndSettle : la chute ne se termine jamais.
/// ============================================================================
library;

import 'dart:math';

import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/reglage_chute.dart';
import 'package:ca_joue/pages/Page_Autres_Jeux_Selection.dart';
import 'package:ca_joue/pages/mise/Page_Mise_setup.dart';
import 'package:ca_joue/widgets/boutons.dart';
import 'package:ca_joue/widgets/carte_a_jouer.dart';
import 'package:ca_joue/widgets/zone_gravite.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const canalCapteur = EventChannel(
  'dev.fluttercommunity.plus/sensors/accelerometer',
);

const canalGyroscope = EventChannel(
  'dev.fluttercommunity.plus/sensors/gyroscope',
);

void main() {
  MockStreamHandlerEventSink? capteur;
  MockStreamHandlerEventSink? gyroscope;

  /// Mesures répétées à chaque image, comme un vrai téléphone.
  List<double>? mesure;
  double? rotation;
  var vibrations = 0;

  setUpAll(() async {
    final messager =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messager.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/sensors/method'),
      (_) async => null,
    );
    for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
      await Hive.openBox(b, bytes: Uint8List(0));
    }
    SharedPreferences.setMockInitialValues({});
  });
  tearDownAll(Hive.close);

  final mise = find.widgetWithText(BoutonMenu, 'Mise');
  final ramasse = find.widgetWithText(BoutonMenu, 'Ramasse 36');
  final zone = find.byType(ZoneGravite);
  final carte = find.byType(CarteAJouer);

  Future<void> avancer(WidgetTester tester, double secondes) async {
    for (var i = 0; i < secondes * 60; i++) {
      if (mesure != null) capteur?.success(mesure);
      if (rotation != null) gyroscope?.success([0.0, 0.0, rotation, 0.0]);
      await tester.pump(const Duration(microseconds: 16667));
    }
  }

  /// Coins réels à l'écran, rotation comprise.
  List<Offset> coins(WidgetTester tester, Finder f) {
    final b = tester.renderObject<RenderBox>(f);
    return [
      for (final c in [
        Offset.zero,
        Offset(b.size.width, 0),
        Offset(b.size.width, b.size.height),
        Offset(0, b.size.height),
      ])
        b.localToGlobal(c),
    ];
  }

  Offset centre(WidgetTester tester, Finder f) =>
      coins(tester, f).reduce((a, b) => a + b) / 4;

  /// Séparation maximale entre deux rectangles tournés (négatif : chevauchement).
  double separation(List<Offset> a, List<Offset> b) {
    var meilleure = double.negativeInfinity;
    for (final p in [a, b]) {
      for (var i = 0; i < 2; i++) {
        final cote = p[i + 1] - p[i];
        final axe = cote / cote.distance;
        double proj(Offset o) => o.dx * axe.dx + o.dy * axe.dy;
        final pa = a.map(proj).toList()..sort();
        final pb = b.map(proj).toList()..sort();
        for (final s in [pa.first - pb.last, pb.first - pa.last]) {
          if (s > meilleure) meilleure = s;
        }
      }
    }
    return meilleure;
  }

  void verifierDansLaZone(WidgetTester tester) {
    final limites = tester.getRect(zone).inflate(8);
    for (final f in [mise, ramasse]) {
      for (final c in coins(tester, f)) {
        expect(limites.contains(c), isTrue, reason: '$c hors de $limites');
      }
    }
    expect(
      separation(coins(tester, mise), coins(tester, ramasse)),
      greaterThan(-8),
      reason: 'boutons superposés',
    );
  }

  Future<void> ouvrir(
    WidgetTester tester, {
    Size ecran = const Size(412, 915),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = ecran;
    addTearDown(tester.view.reset);
    vibrations = 0;
    // Ici et non dans setUpAll : les mesures doivent suivre le temps simulé
    mesure = null;
    rotation = null;
    tester.binding.defaultBinaryMessenger
      ..setMockStreamHandler(
        canalCapteur,
        MockStreamHandler.inline(
          onListen: (_, sortie) {
            capteur = sortie;
          },
          onCancel: (_) {
            capteur = null;
          },
        ),
      )
      ..setMockStreamHandler(
        canalGyroscope,
        MockStreamHandler.inline(
          onListen: (_, sortie) {
            gyroscope = sortie;
          },
          onCancel: (_) {
            gyroscope = null;
          },
        ),
      );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (appel) async {
        if (appel.method == 'HapticFeedback.vibrate') vibrations++;
        return null;
      },
    );
    await tester.runAsync(
      () => Hive.box('settings_box').put('languageCode', 'fr'),
    );
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute(builder: (_) => const Page_Autres_Jeux_Selection()),
        );
    await tester.pumpAndSettle();
  }

  Future<void> incliner(WidgetTester tester, double x, double y) async {
    mesure = [x, y, 0.0, 0.0];
    await tester.pump();
  }

  for (final ecran in [
    const Size(320, 568),
    const Size(412, 915),
    const Size(800, 1280),
  ]) {
    testWidgets('Chute dans la zone : $ecran', (tester) async {
      await ouvrir(tester, ecran: ecran);
      final depart = centre(tester, ramasse);
      await tester.tap(ramasse);
      await tester.pump();
      await tester.pump();
      expect((centre(tester, ramasse) - depart).distance, lessThan(3));

      for (final (x, y) in [
        (0.0, 9.8),
        (-9.8, 0.0),
        (0.0, -9.8),
        (9.8, 0.0),
        (-6.0, 7.0),
      ]) {
        await incliner(tester, x, y);
        for (var i = 0; i < 20; i++) {
          await avancer(tester, 0.1);
          verifierDansLaZone(tester);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  Future<void> regler(WidgetTester tester, Map<ReglageChute, int> valeurs) =>
      tester.runAsync(() async {
        await ReglageChute.reinitialiser();
        for (final MapEntry(key: r, value: v) in valeurs.entries) {
          await r.definir(v);
        }
      });

  testWidgets('La chute suit l\'inclinaison', (tester) async {
    // Sans carte : elles peuvent s'intercaler entre un bouton et le bord
    await regler(tester, {ReglageChute.cartes: 0});
    await ouvrir(tester);
    final depart = centre(tester, ramasse);
    final milieu = tester.getRect(zone).center;
    await tester.tap(ramasse);
    await avancer(tester, 2);
    expect(centre(tester, ramasse).dy, greaterThan(depart.dy + 100));
    // Côté droit vers le bas : l'axe x du capteur devient négatif
    await incliner(tester, -9.8, 0);
    await avancer(tester, 2);
    expect(centre(tester, ramasse).dx, greaterThan(milieu.dx));
    expect(centre(tester, mise).dx, greaterThan(milieu.dx));
    await incliner(tester, 9.8, 0);
    await avancer(tester, 2);
    expect(centre(tester, ramasse).dx, lessThan(milieu.dx));
    await regler(tester, {});
  });

  testWidgets('Les cartes suivent l\'inclinaison', (tester) async {
    await ouvrir(tester);
    final milieu = tester.getRect(zone).center.dx;
    double moyenne() =>
        [
          for (var i = 0; i < 36; i++) centre(tester, carte.at(i)).dx,
        ].reduce((a, b) => a + b) /
        36;
    await tester.tap(ramasse);
    await avancer(tester, 3);
    await incliner(tester, -9.8, 0);
    await avancer(tester, 2);
    expect(moyenne(), greaterThan(milieu));
    await incliner(tester, 9.8, 0);
    await avancer(tester, 2);
    expect(moyenne(), lessThan(milieu));
  });

  testWidgets('Vibration aux chocs, pas au repos', (tester) async {
    await ouvrir(tester);
    await tester.tap(ramasse);
    await avancer(tester, 4);
    expect(vibrations, greaterThan(0));
    vibrations = 0;
    await avancer(tester, 3);
    expect(vibrations, 0);
  });

  testWidgets('Le doigt déplace un bouton', (tester) async {
    // Sans cartes : une pile, au hasard, retient parfois le bouton relâché
    await regler(tester, {ReglageChute.cartes: 0});
    await ouvrir(tester);
    await tester.tap(ramasse);
    await avancer(tester, 3);
    final cible = tester.getRect(zone).center;
    final doigt = await tester.startGesture(centre(tester, mise));
    for (var i = 1; i <= 20; i++) {
      await doigt.moveTo(Offset.lerp(centre(tester, mise), cible, i / 20)!);
      await avancer(tester, 0.05);
    }
    await avancer(tester, 1);
    expect((centre(tester, mise) - cible).distance, lessThan(120));
    expect(find.byType(Page_Mise_setup), findsNothing);
    await doigt.up();
    await avancer(tester, 2);
    expect(centre(tester, mise).dy, greaterThan(cible.dy + 100));
    await regler(tester, {});
  });

  testWidgets('Mise s\'ouvre pendant la chute, tout est rangé au retour', (
    tester,
  ) async {
    await ouvrir(tester);
    final depart = [centre(tester, mise), centre(tester, ramasse)];
    // Deux fois : la chute doit pouvoir recommencer
    for (var essai = 0; essai < 2; essai++) {
      await tester.tap(ramasse);
      await avancer(tester, 3);
      expect(carte, findsNWidgets(36));
      await tester.tapAt(centre(tester, mise));
      await avancer(tester, 1);
      expect(find.byType(Page_Mise_setup), findsOneWidget);
      expect(capteur, isNull, reason: 'page cachée');

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect([centre(tester, mise), centre(tester, ramasse)], depart);
      expect(carte, findsNothing);
      expect(capteur, isNull);
    }
  });

  testWidgets('Les boutons sont en haut de la page', (tester) async {
    await ouvrir(tester);
    final haut = tester.getRect(zone).top;
    expect(tester.getRect(mise).top - haut, inInclusiveRange(0, 60));
  });

  for (final (nom, x, y) in [
    ('droit', 0.0, 9.8),
    ('à plat', 0.0, 0.0),
    ('à l\'envers', 0.0, -9.8),
  ]) {
    testWidgets('Les cartes entrent par le haut : téléphone $nom', (
      tester,
    ) async {
      await ouvrir(tester);
      expect(carte, findsNothing);
      await tester.tap(ramasse);
      mesure = [x, y, 0.0, 0.0];
      await tester.pump();
      await tester.pump();
      final limites = tester.getRect(zone);
      for (var i = 0; i < 36; i++) {
        final bas = coins(tester, carte.at(i)).map((c) => c.dy).reduce(max);
        expect(bas, lessThan(limites.top + 1), reason: 'cachée par la barre');
      }
      await avancer(tester, 4);
      if (y < 0) {
        // Un bouton collé au plafond peut boucher l'entrée : on redresse
        mesure = [0, 9.8, 0, 0];
        await avancer(tester, 3);
      }
      for (var i = 0; i < 36; i++) {
        final c = coins(tester, carte.at(i));
        expect(c.every(limites.inflate(8).contains), isTrue, reason: '$c');
        for (final f in [
          mise,
          ramasse,
          for (var j = 0; j < i; j++) carte.at(j),
        ]) {
          expect(separation(c, coins(tester, f)), greaterThan(-8));
        }
      }
    });
  }

  for (final (cartes, minimum, moyenne) in [(0, 3, 80), (36, 0, 40)]) {
    testWidgets('Un nouvel appui projette les boutons : $cartes cartes', (
      tester,
    ) async {
      await regler(tester, {ReglageChute.cartes: cartes});
      await ouvrir(tester);
      await tester.tap(ramasse);
      await avancer(tester, 3);
      // Directions au hasard : plusieurs essais
      var total = 0.0;
      const essais = 30;
      for (var essai = 0; essai < essais; essai++) {
        final avant = {
          for (final f in [mise, ramasse]) f: centre(tester, f),
        };
        final trajet = {mise: 0.0, ramasse: 0.0};
        await tester.tapAt(avant[ramasse]!);
        for (var i = 0; i < 30; i++) {
          await avancer(tester, 1 / 60);
          verifierDansLaZone(tester);
          for (final f in [mise, ramasse]) {
            final d = (centre(tester, f) - avant[f]!).distance;
            if (d > trajet[f]!) trajet[f] = d;
          }
        }
        // Un bouton lancé vers un bord tout proche bouge peu, mais il bouge
        expect(trajet.values, everyElement(greaterThan(minimum)));
        total += trajet[mise]! + trajet[ramasse]!;
        await avancer(tester, 3);
      }
      expect(total / (2 * essais), greaterThan(moyenne));
      await regler(tester, {});
    });
  }

  testWidgets('Secouer le téléphone fait bouger les boutons', (tester) async {
    await ouvrir(tester);
    await tester.tap(ramasse);
    await incliner(tester, 0, 9.8);
    await avancer(tester, 3);

    Future<double> trajet(void Function(int i) bouger) async {
      final avant = centre(tester, mise);
      var plusLoin = 0.0;
      for (var i = 0; i < 60; i++) {
        bouger(i);
        await avancer(tester, 1 / 60);
        verifierDansLaZone(tester);
        final d = (centre(tester, mise) - avant).distance;
        if (d > plusLoin) plusLoin = d;
      }
      return plusLoin;
    }

    expect(await trajet((_) {}), lessThan(2), reason: 'immobile');
    // De haut en bas, 5 fois par seconde
    expect(
      await trajet((i) => mesure = [0, 9.8 + (i % 12 < 6 ? 20 : -20), 0, 0]),
      greaterThan(50),
    );
    mesure = [0, 9.8, 0, 0];
    rotation = 0;
    await avancer(tester, 3);
    // Coups de poignet, vus seulement par le gyroscope
    expect(
      await trajet((i) => rotation = i % 12 < 6 ? 6 : -6),
      greaterThan(20),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Quitter la page remet tout en place', (tester) async {
    await ouvrir(tester);
    final depart = centre(tester, mise);
    await tester.tap(ramasse);
    await avancer(tester, 2);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pop();
    await tester.pumpAndSettle();
    expect(capteur, isNull);
    expect(gyroscope, isNull);
    nav.push(
      MaterialPageRoute(builder: (_) => const Page_Autres_Jeux_Selection()),
    );
    await tester.pumpAndSettle();
    expect(centre(tester, mise), depart);
  });

  for (final (nom, valeurs) in [
    ('tout au minimum', {for (final r in ReglageChute.values) r: r.min}),
    ('tout au maximum', {for (final r in ReglageChute.values) r: r.max}),
    (
      'boutons lourds, cartes légères',
      {
        ReglageChute.poidsBoutons: ReglageChute.poidsBoutons.max,
        ReglageChute.poidsCartes: ReglageChute.poidsCartes.min,
        ReglageChute.gravite: ReglageChute.gravite.max,
      },
    ),
  ]) {
    testWidgets('Réglages extrêmes : $nom', (tester) async {
      await regler(tester, valeurs);
      await ouvrir(tester);
      await tester.tap(ramasse);
      await avancer(tester, 3);
      expect(carte, findsNWidgets(ReglageChute.cartes.valeur));
      final limites = tester.getRect(zone).inflate(12);
      for (var essai = 0; essai < 4; essai++) {
        await tester.tapAt(centre(tester, ramasse));
        for (final y in [30.0, -10.0, 9.8]) {
          mesure = [essai.isEven ? 8.0 : -8.0, y, 0.0, 0.0];
          await avancer(tester, 0.3);
          for (final f in [mise, ramasse]) {
            expect(limites.contains(centre(tester, f)), isTrue);
          }
        }
      }
      expect(tester.takeException(), isNull);
      await regler(tester, {});
    });
  }

  testWidgets('Sans capteur, les boutons tombent quand même', (tester) async {
    await ouvrir(tester);
    final depart = centre(tester, mise);
    await tester.tap(ramasse);
    await tester.pump();
    await tester.pump();
    capteur!.error(code: 'NO_SENSOR');
    await avancer(tester, 2);
    expect(centre(tester, mise).dy, greaterThan(depart.dy + 100));
    expect(tester.takeException(), isNull);
  });
}
