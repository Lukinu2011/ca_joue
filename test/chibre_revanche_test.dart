/// ============================================================================
/// chibre_revanche_test.dart — Chibre, heures, revanches, blind prise et poids.
///
/// Contenu principal :
///  - Chronometre : durée, absence retirée, relecture.
///  - Jass : chibrer à deux et à trois, annuler, recharger, historique.
///  - Pomme : blind prise, obligatoire ou non.
///  - Revanche : partie précédente enregistrée et affichée.
///  - Barres du téléphone cachées, bord de sécurité, pins cachés mais ouverts.
///  - Poids d'une partie enregistrée.
/// ============================================================================
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/compte_joueur.dart';
import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/action_pomme.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/chronometre.dart';
import 'package:ca_joue/models/couleur_carte.dart';
import 'package:ca_joue/pages/Page_Pins.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/pages/Page_compte.dart';
import 'package:ca_joue/pages/jass/Page_Jass_game.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/models/rams.dart';
import 'package:ca_joue/models/annonces.dart';
import 'package:ca_joue/models/ordre_atout.dart';
import 'package:ca_joue/widgets/jeu_equipes/ordre_atout.dart';
import 'package:ca_joue/widgets/jeu_equipes/saisie.dart';
import 'package:ca_joue/widgets/jeu_equipes/table_joueurs.dart';
import 'package:ca_joue/widgets/medaille_pin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices, ecrans;

List<Map<String, String>> joueurs(String noms) => [
  for (final n in noms.split(' ')) {'id': n.toLowerCase(), 'nom': n},
];

Widget jass(String e1, String e2, {bool antiHoraire = false}) => Page_Jass_game(
  nompartie: 'Soirée',
  objectif: '1000',
  nomequipe1: 'Rouges',
  nomequipe2: 'Bleus',
  joueurequipe1: joueurs(e1),
  joueurequipe2: joueurs(e2),
  atout: OrdreAtout(depart: 0, antiHoraire: antiHoraire),
);

Widget pomme() => Page_Pomme_game(
  nompartie: '',
  objectif: '2',
  joueurs: joueurs('Anna Bob Carl'),
  suiviBlind: true,
  blind: 'anna',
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
  }) async {
    await tester.runAsync(() async {
      for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
        await Hive.box(b).clear();
      }
      GestionComptes.revisionParties++;
      await Hive.box('settings_box').put('languageCode', 'fr');
      await AffichageJeu.definirDemandeNoms(DemandeNoms.jamais);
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

  /// Bouton dont l'action écrit dans Hive.
  Future<void> enregistrer(WidgetTester tester, String texte) async {
    await tester.ensureVisible(find.text(texte));
    await tester.runAsync(() async {
      await tester.tap(find.text(texte));
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await tester.pumpAndSettle();
  }

  /// Écran normal : une copie invisible garde la place des cartes.
  String atout(WidgetTester tester) =>
      tester.widgetList<PuceAtout>(find.byType(PuceAtout)).last.nom;

  bool peutChibrer(WidgetTester tester) =>
      tester.widget<BoutonChibre>(find.byType(BoutonChibre)).onPressed != null;

  Future<Map<String, dynamic>> auto(String cle) async =>
      jsonDecode((await SharedPreferences.getInstance()).getString(cle)!)
          as Map<String, dynamic>;

  test('Chronomètre : une absence de plus d\'une heure est retirée', () {
    var heure = DateTime(2026, 1, 1, 20);
    Chronometre.horloge = () => heure;
    void attendre(int minutes) => heure = heure.add(Duration(minutes: minutes));
    var c = Chronometre.demarrer();
    attendre(5);
    expect(c.noter(), 300);
    attendre(90); // sans recharger : compte
    c.noter();
    expect(c.duree.inMinutes, 95);
    attendre(600);
    c = Chronometre.fromJson(jsonDecode(jsonEncode(c.toJson())))!..reprendre();
    attendre(3);
    c.noter();
    expect(c.duree.inMinutes, 98);
    attendre(30); // courte absence : compte
    c = Chronometre.fromJson(c.toJson())!..reprendre();
    expect(c.duree.inMinutes, 128);
    expect(Chronometre.fromJson(null), isNull);
  });

  testWidgets('Chibrer à deux : le tour suivant ne change pas', (tester) async {
    await ouvrir(tester, jass('Anna Bob', 'Carl Dora'));
    expect(atout(tester), 'Anna');
    await toucher(tester, find.byType(BoutonChibre));
    expect(atout(tester), 'Bob');
    expect(peutChibrer(tester), isFalse);
    await capture(tester, 'c1_chibre');

    // Annuler retire le chibre
    final dynamic etat = tester.state(find.byType(Page_Jass_game));
    await toucher(tester, find.byIcon(Icons.menu).first);
    await toucher(tester, find.textContaining('Annuler').first);
    expect(atout(tester), 'Anna');
    await toucher(tester, find.byType(BoutonChibre));

    await tester.enterText(find.byType(ChampPoints).first, '100');
    await tester.pumpAndSettle();
    await toucher(tester, find.byType(BoutonValider));
    expect(atout(tester), 'Carl'); // celui après Anna
    expect(peutChibrer(tester), isTrue);

    final sauvee = await auto('jass_auto_save');
    final pli = (sauvee['historique'] as List).single as Map;
    expect(pli['atoutPar'], 'bob');
    expect(pli['chibres'], ['anna']);
    expect(pli['heure'], isNotNull);
    expect(sauvee['chrono'], isNotNull);

    await toucher(tester, find.text('Historique'));
    expect(find.textContaining('chibré par Anna'), findsOneWidget);
    await capture(tester, 'c2_historique');
    expect(etat.mounted, isTrue);
  });

  testWidgets('Chibrer à trois : deux fois, jamais le premier', (tester) async {
    await ouvrir(tester, jass('Anna Bob Eve', 'Carl Dora Fred'));
    await toucher(tester, find.byType(BoutonChibre));
    expect(atout(tester), 'Bob');
    expect(peutChibrer(tester), isTrue);
    await toucher(tester, find.byType(BoutonChibre));
    expect(atout(tester), 'Eve');
    expect(peutChibrer(tester), isFalse);
  });

  for (final ecran in ecrans) {
    for (final d in Disposition.values) {
      testWidgets('Bouton Chibrer sans débordement : $ecran ${d.name}', (
        tester,
      ) async {
        await ouvrir(tester, const Page_Compte(), ecran: ecran);
        await tester.runAsync(() => AffichageJeu.definirDisposition('jass', d));
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(
              MaterialPageRoute(
                builder: (_) => jass('Anna Bob Eve', 'Carl Dora Fred'),
              ),
            );
        await tester.pumpAndSettle();
        await toucher(tester, find.byType(BoutonChibre));
        expect(atout(tester), 'Bob');
        expect(tester.takeException(), isNull);
        if (ecran == ecrans.first) await capture(tester, 'c3_${d.name}');
      });
    }
  }

  testWidgets('Pomme : blind prise, puis obligatoire', (tester) async {
    await ouvrir(tester, pomme());
    await capture(tester, 'p1_pomme');
    await toucher(tester, find.text('Qui a pris la blind ?'));
    await capture(tester, 'p2_choix');
    await toucher(tester, find.widgetWithText(ListTile, 'Bob'));
    expect(find.text('Blind prise : Bob'), findsOneWidget);
    await toucher(tester, find.text('Tour suivant'));
    expect(find.text('Qui a pris la blind ?'), findsOneWidget);

    // Facultatif : on peut passer sans répondre
    await toucher(tester, find.text('Tour suivant'));
    var h = (await auto('sauvegarde_auto_pomme'))['historique'] as List;
    expect(h.map((e) => e['blinds']), [
      ['bob'],
      null,
    ]);

    await tester.runAsync(() => AffichageJeu.definirBlindObligatoire(true));
    await toucher(tester, find.text('Tour suivant'));
    expect(find.byType(AlertDialog), findsOneWidget);
    await toucher(tester, find.text('Annuler'));
    h = (await auto('sauvegarde_auto_pomme'))['historique'] as List;
    expect(h.length, 2); // bloqué
    await toucher(tester, find.text('Tour suivant'));
    await toucher(tester, find.text('Personne'));
    h = (await auto('sauvegarde_auto_pomme'))['historique'] as List;
    expect(h.last['blinds'], isEmpty);
    expect(h.length, 3);
    await toucher(tester, find.text('Historique'));
    expect(find.textContaining('Blind prise : Bob'), findsOneWidget);
    expect(find.textContaining('Blind : personne'), findsOneWidget);
  });

  testWidgets('Pomme : déroulement et revanche enregistrés', (tester) async {
    await ouvrir(tester, pomme());
    final dynamic etat = tester.state(find.byType(Page_Pomme_game));
    Future<void> point(int joueur) => toucher(
      tester,
      find.text('Point').at(joueur),
    );
    await toucher(tester, find.text('Qui a pris la blind ?'));
    await toucher(tester, find.widgetWithText(ListTile, 'Anna'));
    await point(0);
    await toucher(tester, find.text('Tour suivant'));
    await toucher(tester, find.text('Qui a pris la blind ?'));
    await toucher(tester, find.widgetWithText(ListTile, 'Anna'));
    await point(0); // gagné avant « Tour suivant »
    await enregistrer(tester, 'Revanche');
    final premiere = GestionComptes.recupererToutesLesParties().single;
    expect(premiere.revancheDe, isNull);
    expect(premiere.actionsPomme.map((a) => a.type), [
      TypeActionPomme.point,
      TypeActionPomme.tour,
      TypeActionPomme.point,
      TypeActionPomme.tour, // tour en cours gardé
    ]);
    expect(premiere.actionsPomme.last.blinds, [0]);
    expect(etat.mounted, isTrue);

    if (find.byType(SiegeJoueur).evaluate().isNotEmpty) {
      await toucher(tester, find.text('Annuler').last);
    }
    await point(0);
    await point(0);
    await enregistrer(tester, 'Revenir à l\'accueil');
    final parties = GestionComptes.recupererToutesLesParties()
      ..sort((a, b) => a.dateInt.compareTo(b.dateInt));
    expect(parties.length, 2);
    expect(parties.last.revancheDe, premiere.id);

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute(builder: (_) => const Page_Statistiques()));
    await tester.pumpAndSettle();
    await toucher(tester, find.text('Pomme').first);
    if (find.text('Parties').evaluate().isNotEmpty) {
      await toucher(tester, find.text('Parties').first);
    }
    await capture(tester, 'r0_stats');
    await tester.scrollUntilVisible(
      find.textContaining('Revanche de'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Revanche de'), findsOneWidget);
    await capture(tester, 'r1_stats');
  });

  testWidgets('Plein écran et bord de sécurité', (tester) async {
    final modes = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (m) async {
        if (m.method == 'SystemChrome.setEnabledSystemUIMode') {
          modes.add(m.arguments);
        }
        return null;
      },
    );
    await ouvrir(tester, const Page_Compte());
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(modes, contains('SystemUiMode.immersiveSticky'));
    EdgeInsets marges() => MediaQuery.of(
      tester.element(find.byType(Page_Compte)),
    ).viewPadding;
    expect(marges().top, 8);
    expect(marges().bottom, 8);
    // Barre qui reste affichée : sa vraie hauteur
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 48);
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 48);
    await tester.pumpAndSettle();
    expect(marges().top, 30);
    expect(marges().bottom, 48);
  });

  testWidgets('Pins cachés : leur page s\'ouvre quand même', (tester) async {
    await ouvrir(tester, const SizedBox());
    await tester.runAsync(() async {
      await GestionComptes.sauvegarderCompte(
        CompteJoueur(id: 'a', prenom: 'Anna', nom: 'Test'),
      );
      await AffichageJeu.definirPins(false);
    });
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute(builder: (_) => const Page_Compte()));
    await tester.pumpAndSettle();
    expect(find.byType(MedaillePin), findsNothing);
    await toucher(tester, find.textContaining('Anna'));
    expect(find.byType(Page_Pins), findsOneWidget);
    expect(find.byType(MedaillePin), findsWidgets);
  });

  test('Poids d\'une partie enregistrée', () async {
    final chrono = Chronometre.fromJson([1798700000, 2400])!;
    JoueurPartie j(int i) =>
        JoueurPartie(id: '179870000000$i', nom: 'Prénom Nom$i');
    final equipes = PartieEnregistree(
      mode: 'jass',
      id: '1798700000000',
      dateInt: 1798700000000,
      nom: 'Soirée',
      objectif: 1000,
      chrono: chrono,
      antiHoraire: true,
      atoutDepart: 0,
      equipe1: [j(1), j(2)],
      equipe2: [j(3), j(4)],
      historique: [
        for (var t = 0; t < 12; t++) ...[
          EntreeHistorique(
            ptsEquipe1: 50,
            ptsEquipe2: 0,
            estAnnonce: true,
            description: Annonces.cinquante,
            heure: t * 200,
          ),
          EntreeHistorique(
            ptsEquipe1: 100,
            ptsEquipe2: 57,
            estAnnonce: false,
            atoutPar: j(1).id,
            atoutEquipe: 1,
            chibres: t.isEven ? [j(2).id] : const [],
            couleurAtout: CouleurCarte.pique,
            heure: t * 200 + 100,
          ),
        ],
      ],
    );
    final pommes = PartieEnregistree(
      mode: 'pomme',
      id: '1798700000001',
      dateInt: 1798700000001,
      objectif: 7,
      chrono: chrono,
      joueursPomme: [
        for (var i = 0; i < 4; i++)
          JoueurPommePartie(
            id: j(i).id,
            nom: j(i).nom,
            points: 5,
            pommes: 1,
            place: i + 1,
          ),
      ],
      actionsPomme: [
        for (var t = 0; t < 20; t++) ...[
          ActionPomme(type: TypeActionPomme.point, joueur: t % 4, heure: t * 9),
          ActionPomme(
            type: TypeActionPomme.tour,
            designe: 1,
            blinds: const [1],
            couleur: CouleurCarte.coeur,
            heure: t * 9 + 4,
          ),
        ],
      ],
    );
    final rams = PartieEnregistree(
      mode: 'rams',
      id: '1798700000002',
      dateInt: 1798700000002,
      objectif: 21,
      chrono: chrono,
      joueursRams: [for (var i = 0; i < 4; i++) j(i)],
      toursRams: [
        for (var t = 0; t < 15; t++)
          TourRams([2, 2, 1, null], plot: 0, premier: 1, blind: 1, heure: t * 9),
      ],
    );
    final dossier = await Directory.systemTemp.createTemp('poids_');
    for (final p in [equipes, pommes, rams]) {
      final relue = PartieEnregistree.fromMap(p.toMap());
      expect(relue.toMap().toString(), p.toMap().toString());
      final box = await Hive.openBox('poids_${p.mode}', path: dossier.path);
      for (var i = 0; i < 100; i++) {
        await box.put('179870000$i', p.toMap());
      }
      await box.flush();
      final octets = await File(box.path!).length() / 100;
      debugPrint('Poids ${p.mode} : ${octets.round()} octets');
      expect(octets, lessThan(8000));
      await box.close();
    }
    await dossier.delete(recursive: true);
  });
}
