/// ============================================================================
/// rams_test.dart — Partie de Ram's.
///
/// Contenu principal :
///  - Calcul : plis, pommes, passe, places à égalité.
///  - Partie : blind, carte du plot, saisie d'un tour, annulation, sauvegarde, fin, statistiques.
///  - Oiseau, patates, couleurs de l'historique, progression en partie.
///  - CAPTURES=/dossier dans l'environnement : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/chronometre.dart';
import 'package:ca_joue/models/rams.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/pages/rams/Page_Rams_game.dart';
import 'package:ca_joue/pages/rams/Page_Rams_setup.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/theme/app_colors.dart';
import 'package:ca_joue/widgets/icone_pomme.dart';
import 'package:ca_joue/widgets/jeu_equipes/saisie.dart';
import 'package:ca_joue/widgets/jeu_equipes/table_joueurs.dart';
import 'package:ca_joue/widgets/points_en_barres.dart';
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
        TourRams([3, 2, 0, null], plot: 1, premier: 0, blind: 2),
        TourRams([2, 3, null, 0]),
      ],
      nbJoueurs: 4,
      penalite: 5,
    );
    expect([for (var j = 0; j < 4; j++) scores.score(j)], [5, 5, -5, -5]);
    expect([for (var j = 0; j < 4; j++) scores.place(j)], [1, 1, 3, 3]);
    expect([scores.pommes(2), scores.passes(2), scores.blinds(2)], [1, 1, 1]);
    expect([scores.resultat(0), scores.resultat(2)], ['nul', 'defaite']);
    final tour = scores.tours.first.reordonner([2, 0, 3, 1]);
    expect([tour.plis, tour.plot, tour.premier, tour.blind], [
      [0, 3, null, 2],
      3,
      1,
      0,
    ]);
    // L'ancien format, une simple liste, reste lisible
    final lus = ScoresRams.lireTours(
      jsonDecode(jsonEncode([for (final t in scores.tours) t.toJson()])),
    );
    expect([lus[0].plis, lus[0].plot, lus[0].premier, lus[0].blind], [
      [3, 2, 0, null],
      1,
      0,
      2,
    ]);
    expect(lus[1].plis, [2, 3, null, 0]);
    const cinq = ScoresRams(
      tours: [
        TourRams([5, null]),
        TourRams([1, 4]),
      ],
      nbJoueurs: 2,
      penalite: 5,
    );
    expect([cinq.oiseaux(0), cinq.oiseaux(1), cinq.score(0)], [1, 0, 6]);
    expect(scores.atteint(5), isTrue);
    expect(scores.atteint(6), isFalse);
  });

  testWidgets('Partie complète', (tester) async {
    // Heure fixe : l'heure de chaque tour est enregistrée
    Chronometre.horloge = () => DateTime(2026);
    addTearDown(() => Chronometre.horloge = DateTime.now);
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
    expect(find.text('Qui a le plot en premier ?'), findsOneWidget);
    await toucher(tester, find.widgetWithText(SiegeJoueur, 'Carl'));
    // Même couleur que l'étiquette « Carte du plot »
    expect(
      tester
          .widget<CadreSiege>(find.widgetWithText(CadreSiege, 'Carl'))
          .fond,
      AppColors.plot,
    );
    await capture(tester, 'p1_plot');
    await toucher(tester, find.text('Valider'));
    CarteJoueurRams carte(String nom) => tester.widget<CarteJoueurRams>(
      find.widgetWithText(CarteJoueurRams, nom),
    );
    List<String> qui(bool Function(CarteJoueurRams c) test) => [
      for (final n in ['Anna', 'Bob', 'Carl'])
        if (test(carte(n))) n,
    ];
    Future<void> prendre(String nom) => toucher(
      tester,
      find.descendant(
        of: find.widgetWithText(CarteJoueurRams, nom),
        matching: find.byType(FilterChip),
      ),
    );
    // Sens antihoraire : Carl donne, Bob est à sa droite
    expect(qui((c) => c.blindPremier), ['Bob']);
    expect(qui((c) => c.cartePlot), ['Carl']);
    await toucher(tester, choix('Carl', 'Passe'));
    await prendre('Anna');
    await prendre('Carl'); // un seul la prend, et il ne passe plus
    expect(qui((c) => c.blindPrise), ['Carl']);
    await toucher(tester, choix('Carl', 'Passe'));
    expect((carte('Carl').saisie as ChoixPlis).choisi, isFalse);
    expect(find.byType(Page_Rams_game), findsOneWidget);

    expect(validable(tester), isFalse);
    await toucher(tester, choix('Anna', '4'));
    expect(find.text('Plis à répartir : 1'), findsOneWidget);
    await toucher(tester, choix('Bob', '2')); // plus que 1 pli : refusé
    expect(find.text('Plis à répartir : 1'), findsOneWidget);
    await toucher(tester, choix('Bob', '1'));
    expect(validable(tester), isFalse, reason: 'Carl : pas encore indiqué');
    expect(find.text('Indiquez chaque joueur'), findsOneWidget);
    await toucher(tester, choix('Carl', '0'));
    await capture(tester, 'r2_saisie');
    await toucher(tester, find.text('Valider les points'));
    expect(
      [for (final n in ['Anna', 'Bob', 'Carl']) score(tester, n)],
      [4, 1, -3],
    );
    await capture(tester, 'r3_partie');
    AffichageJeu.definirBarres('rams', true);
    // ignore: invalid_use_of_protected_member
    tester.state(find.byType(Page_Rams_game)).setState(() {});
    await tester.pumpAndSettle();
    expect(find.text('4 pts'), findsNothing);
    expect(find.byType(PointsEnBarres), findsNWidgets(3));
    await capture(tester, 'r3_barres');
    AffichageJeu.definirBarres('rams', false);
    expect(qui((c) => c.blindPremier), ['Anna']);
    expect(qui((c) => c.cartePlot), ['Bob']);
    expect(qui((c) => c.blindPrise), isEmpty);

    // Annuler remet le tour dans la saisie
    await toucher(tester, find.byIcon(Icons.menu));
    await toucher(tester, find.text('Annuler la dernière action'));
    expect(score(tester, 'Anna'), 0);
    expect(validable(tester), isTrue);
    expect(qui((c) => c.blindPremier), ['Bob']);
    expect(qui((c) => c.blindPrise), ['Carl']);
    await toucher(tester, find.text('Valider les points'));

    await toucher(tester, find.text('Historique'));
    expect(find.text('\uFFFC -3 pts'), findsOneWidget);
    expect(find.text('Carte du plot : Carl'), findsOneWidget);
    expect(find.text('Blind en premier : Bob'), findsOneWidget);
    await capture(tester, 'r4_historique');
    await tester.tapAt(const Offset(355, 300));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final sauvegarde = jsonDecode(prefs.getString('rams_auto_save')!) as Map;
    expect(sauvegarde['tours'], [
      {
        'plis': [4, 1, 0],
        'plot': 2,
        'premier': 1,
        'blind': 2,
        'heure': 0,
      },
    ]);
    expect(sauvegarde['premier'], 'invite_Anna');

    await tour(tester, {'Anna': '3', 'Bob': '2', 'Carl': 'Passe'});
    expect(find.text('Anna a remporté la partie !'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capture(tester, 'r5_fin');
    await toucher(tester, find.text("Revenir à l'accueil"));
    expect(prefs.getString('rams_auto_save'), isNull);

    final partie = GestionComptes.recupererToutesLesParties().single;
    expect(partie.mode, 'rams');
    expect([for (final t in partie.toursRams) t.plis], [
      [4, 1, 0],
      [3, 2, null],
    ]);
    expect(partie.pointsTotaux, 7);
    final anna = partie.statPour('invite_Anna')!;
    expect([anna.resultat, anna.pointsPlies, anna.nbPlis], ['victoire', 7, 7]);
    final carl = partie.statPour('invite_Carl')!;
    expect(
      [
        carl.resultat,
        carl.pointsPlies,
        carl.pommes,
        carl.passes,
        carl.blinds,
      ],
      ['defaite', -3, 1, 1, 1],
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
          TourRams([5, 0]),
          TourRams([2, 3]),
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
    expect(find.text('7 pts · 0 \uFFFC'), findsOneWidget);
    expect(find.text('-2 pts · 1 \uFFFC'), findsOneWidget);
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
    // Les cinq plis : un oiseau, puis on annule
    await tour(tester, {'Anna': 'Passe', 'Bob': '5'});
    await capture(tester, 'o1_fin');
    await toucher(tester, find.text('Annuler la dernière action'));
    await tour(tester, {'Bob': '3', 'Anna': '2'});
    expect(find.text('Égalité ! Anna, Bob'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capture(tester, 'r8_egalite');
    await toucher(tester, find.text('Annuler la dernière action'));
    await toucher(tester, choix('Anna', 'Passe'));
    await toucher(tester, choix('Bob', 'Passe'));
    expect(validable(tester), isTrue, reason: 'tout le monde passe');
  });

  testWidgets('Oiseau, patates et thème sombre', (tester) async {
    SharedPreferences.setMockInitialValues({});
    AffichageJeu.definirSkinPomme(SkinPomme.patate);
    addTearDown(() {
      AffichageJeu.definirSkinPomme(SkinPomme.pomme);
      AffichageJeu.definirBarres('rams', false);
    });
    await ouvrir(
      tester,
      Theme(
        data: construireTheme(palettesThemes[ThemeApp.sombre]!),
        child: const Page_Rams_game(
          nompartie: 'Test',
          objectif: '',
          penalite: '',
          joueurs: [
            {'id': 'invite_a', 'nom': 'Anna'},
            {'id': 'invite_b', 'nom': 'Bob'},
          ],
        ),
      ),
    );
    await tour(tester, {'Anna': '5', 'Bob': '0'});
    await tour(tester, {'Anna': '3', 'Bob': '2'});
    expect(find.byType(IconeOiseau), findsOneWidget);
    await capture(tester, 'o2_chiffres');
    await toucher(tester, find.text('Historique'));
    expect(
      tester.widget<Text>(find.text('Historique de la partie')).style!.color,
      AppColors.surAccent,
    );
    Color? couleur(String texte) =>
        tester.widget<Text>(find.text(texte)).style!.color;
    expect(couleur('\uFFFC +5 pts'), AppColors.couronne);
    expect(couleur('+3 pts'), AppColors.succes);
    await capture(tester, 'o3_historique');
    await tester.tapAt(const Offset(355, 300));
    await tester.pumpAndSettle();

    // Affichage changé pendant la partie
    await toucher(tester, find.byIcon(Icons.menu));
    await toucher(tester, find.text('Affichage'));
    await capture(tester, 'o4_menu');
    await toucher(tester, find.text('Barre'));
    await toucher(tester, find.text('Fond de la carte').last);
    expect(AffichageJeu.progression('rams'), Progression.fond);
    AffichageJeu.definirProgression('rams', Progression.barre);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Barres : cinq pommes font une tarte', (tester) async {
    AffichageJeu.definirBarres('rams', true);
    addTearDown(() => AffichageJeu.definirBarres('rams', false));
    await ouvrir(
      tester,
      const Page_Rams_game(
        nompartie: 'Test',
        objectif: '99',
        penalite: '',
        joueurs: [
          {'id': 'invite_a', 'nom': 'Anna'},
          {'id': 'invite_b', 'nom': 'Bob'},
        ],
      ),
    );
    int pommes() => find
        .descendant(
          of: find.byType(PointsEnBarres),
          matching: find.byType(IconePomme),
        )
        .evaluate()
        .length;
    for (var i = 1; i <= 6; i++) {
      await tour(tester, {'Anna': '5', 'Bob': '0'});
      expect(pommes(), i % 5);
      expect(find.byType(IconeLot), i < 5 ? findsNothing : findsOneWidget);
    }
    AffichageJeu.definirSkinPomme(SkinPomme.patate);
    addTearDown(() => AffichageJeu.definirSkinPomme(SkinPomme.pomme));
    await tester.pumpAndSettle();
    await capture(tester, 'o5_chips');
    // Regroupement désactivé : une icône par pomme
    AffichageJeu.definirTartesEtChips(false);
    addTearDown(() => AffichageJeu.definirTartesEtChips(true));
    // ignore: invalid_use_of_protected_member
    tester.state(find.byType(Page_Rams_game)).setState(() {});
    await tester.pumpAndSettle();
    expect(find.byType(IconeLot), findsNothing);
    expect(pommes(), 6);
    expect(tester.takeException(), isNull);
  });
}
