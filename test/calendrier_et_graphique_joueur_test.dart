/// ============================================================================
/// calendrier_et_graphique_joueur_test.dart — Parties par jour, graphique d'un
/// seul joueur et couleur des nombres de patates.
///
/// Contenu principal :
///  - CalendrierParties : chaque partie comptée une fois, dates inconnues.
///  - Page_Calendrier : années, jour touché, choix du jeu, tailles d'écran.
///  - Graphique : un seul nom choisi ; courbe dans la carte d'un joueur.
///  - CAPTURES=/dossier : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/compte_joueur.dart';
import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/action_pomme.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/calendrier_parties.dart';
import 'package:ca_joue/models/courbe_points.dart';
import 'package:ca_joue/pages/Page_Calendrier.dart';
import 'package:ca_joue/pages/Page_Graphique.dart';
import 'package:ca_joue/pages/Page_Statistique.dart' hide ModeJeu;
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/partie_stat.dart';
import 'package:ca_joue/theme/app_colors.dart';
import 'package:ca_joue/widgets/graphique_points.dart';
import 'package:ca_joue/widgets/statistiques/calendrier_annee.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices, ecrans;

int date(int a, int m, int j, [int h = 20]) =>
    DateTime(a, m, j, h).millisecondsSinceEpoch;

PartieEnregistree jass(int quand) => PartieEnregistree(
  mode: 'jass',
  id: 'j$quand',
  dateInt: quand,
  objectif: 1000,
  equipe1: const [JoueurPartie(id: 'anna', nom: 'Anna')],
  equipe2: const [JoueurPartie(id: 'invite_b', nom: 'Bob')],
  historique: const [
    EntreeHistorique(ptsEquipe1: 100, ptsEquipe2: 57, estAnnonce: false),
    EntreeHistorique(ptsEquipe1: 20, ptsEquipe2: 137, estAnnonce: false),
  ],
);

final pomme = PartieEnregistree(
  mode: 'pomme',
  id: 'p',
  nom: 'Verger',
  dateInt: date(2025, 4, 2),
  objectif: 7,
  // Pas dans l'ordre du classement
  joueursPomme: const [
    JoueurPommePartie(id: 'invite_b', nom: 'Bob', points: 1, pommes: 2, place: 2),
    JoueurPommePartie(id: 'anna', nom: 'Anna', points: 3, pommes: 0, place: 1),
  ],
  actionsPomme: const [
    ActionPomme(type: TypeActionPomme.point, joueur: 0, valeur: 1),
    ActionPomme(type: TypeActionPomme.pomme, joueur: 0, valeur: 2),
    ActionPomme(type: TypeActionPomme.point, joueur: 1, valeur: 3),
  ],
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await chargerPolices();
    for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
      await Hive.openBox(b, bytes: Uint8List(0));
    }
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

  Future<void> ouvrir(
    WidgetTester tester,
    Widget page, {
    Size ecran = const Size(360, 760),
    ThemeApp? theme,
    List<PartieEnregistree> parties = const [],
  }) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
        await Hive.box(b).clear();
      }
      GestionComptes.revisionParties++;
      await Hive.box('settings_box').put('languageCode', 'fr');
      if (theme != null) {
        await Hive.box('settings_box').put('themeApp', theme.name);
      }
      await GestionComptes.sauvegarderCompte(
        CompteJoueur(id: 'anna', prenom: 'Anna', nom: 'Test'),
      );
      for (final p in parties) {
        await GestionComptes.enregistrerPartie(p);
      }
    });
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

  List<GraphiquePoints> graphiques(WidgetTester tester) =>
      tester.widgetList<GraphiquePoints>(find.byType(GraphiquePoints)).toList();

  test('Calendrier : chaque partie une fois, dates inconnues ignorées', () {
    final c = CalendrierParties([
      (mode: ModeJeu.jass, dateInt: date(2024, 2, 29, 1)),
      (mode: ModeJeu.jass, dateInt: date(2024, 2, 29, 1)), // autre joueur
      (mode: ModeJeu.mise, dateInt: date(2024, 2, 29, 23)),
      (mode: ModeJeu.jass, dateInt: date(2026, 1, 1)),
      (mode: ModeJeu.jass, dateInt: 0),
    ]);
    expect(c.annees, [2026, 2024]);
    expect(c.duJour(DateTime(2024, 2, 29)), 2);
    expect(c.duMois(2024, 2), 2);
    expect(c.deLAnnee(2026), 1);
    expect(c.duJour(DateTime(2025)), 0);
  });

  test('Courbe seule : son objectif et son nom', () {
    final c = CourbePoints(
      noms: ['A', 'B'],
      objectifs: [(nom: 'A', valeur: 500), (nom: 'B', valeur: 800)],
      evenements: [(gains: {0: 10, 1: 20}, heure: null)],
    );
    final b = c.seule(1, nom: 'Bob');
    expect(b.noms, ['Bob']);
    expect(b.scores, [
      [0, 20],
    ]);
    expect(b.objectifs, [(nom: null, valeur: 800.0)]);
  });

  testWidgets('Calendrier : années, jour touché et jeu', (tester) async {
    await ouvrir(
      tester,
      const Page_Calendrier(),
      parties: [
        jass(date(2023, 12, 31)),
        jass(date(2025, 4, 2)),
        jass(date(2025, 4, 2, 22)),
        pomme,
      ],
    );
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('3 parties'), findsOneWidget);
    expect(find.text('2023'), findsOneWidget);

    final grille = tester.getRect(
      find.descendant(
        of: find.byType(CalendrierAnnee).first,
        matching: find.byType(GestureDetector),
      ),
    );
    Offset jour(int m, int j) =>
        grille.topLeft +
        Offset((j - .5) * grille.width / 31, (m - .5) * grille.height / 12);
    await tester.tapAt(jour(4, 2));
    await tester.pumpAndSettle();
    expect(find.text('mercredi 2 avril 2025 : 3 parties'), findsOneWidget);
    await tester.tapAt(jour(2, 30)); // n'existe pas
    await tester.pumpAndSettle();
    expect(find.text('mercredi 2 avril 2025 : 3 parties'), findsOneWidget);
    await toucher(tester, find.text('Pomme'));
    expect(find.text('mercredi 2 avril 2025 : 1 partie'), findsOneWidget);
    expect(find.text('2023'), findsNothing);
    await toucher(tester, find.text("Ram's"));
    expect(find.text('Aucune partie enregistrée.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  final beaucoup = [
    for (var i = 0; i < 260; i++)
      jass(date(2024, 1, 1 + (i * i * 7) % 1090, 10 + i % 12)),
  ];
  for (final (nom, ecran, theme) in [
    for (final e in ecrans) ('${e.width.toInt()}', e, null),
    ('sombre', const Size(360, 760), ThemeApp.sombre),
  ]) {
    testWidgets('Calendrier sans débordement : $nom', (tester) async {
      await ouvrir(
        tester,
        const Page_Calendrier(),
        ecran: ecran,
        theme: theme,
        parties: beaucoup,
      );
      await capture(tester, 'n1_calendrier_$nom');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Toucher un nom ne laisse que sa courbe', (tester) async {
    final courbe = CourbePoints(
      noms: ['Anna', 'Bob', 'Carl'],
      evenements: [
        for (var i = 0; i < 5; i++) (gains: {0: 3, 1: 2, 2: 1}, heure: null),
      ],
    );
    await ouvrir(tester, Page_Graphique(courbe: courbe));
    List<double> visibles() => [
      for (final n in courbe.noms)
        tester
            .widget<AnimatedOpacity>(
              find.ancestor(
                of: find.text(n),
                matching: find.byType(AnimatedOpacity),
              ),
            )
            .opacity,
    ];
    expect(visibles(), [1, 1, 1]);
    await toucher(tester, find.text('Bob'));
    expect(visibles(), [0.4, 1, 0.4]);
    await capture(tester, 'n2_seul');
    // Deux appuis rapides, pendant le fondu
    await tester.tap(find.text('Carl'));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.text('Anna'));
    await tester.pumpAndSettle();
    expect(visibles(), [1, 0.4, 0.4]);
    await toucher(tester, find.text('Anna'));
    expect(visibles(), [1, 1, 1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Historique : graphique du joueur seul', (tester) async {
    await ouvrir(
      tester,
      const Page_Statistiques(),
      ecran: const Size(360, 2400),
      parties: [jass(date(2025, 4, 1)), pomme],
    );
    // Jass : l'équipe du joueur
    await toucher(tester, find.text('Anna Test'));
    await toucher(tester, find.textContaining('Partie 1'));
    var g = graphiques(tester).single;
    expect(g.courbe.noms, ['Anna Test']);
    expect(g.courbe.scores.single, [0, 100, 120]);
    expect(find.text('120 pts'), findsWidgets);

    await toucher(tester, find.text('Pomme'));
    if (graphiques(tester).isEmpty) {
      await toucher(tester, find.text('Anna Test'));
      await toucher(tester, find.textContaining('Partie 1'));
    }
    g = graphiques(tester).single;
    expect(g.courbe.scores.single.last, 3);
    expect(g.premiereCouleur, 1);
    await capture(tester, 'n3_joueur');

    await toucher(tester, find.text('Parties').first);
    await toucher(tester, find.text('Verger'));
    await toucher(tester, find.textContaining('2. Bob'));
    g = graphiques(tester).single;
    expect(g.courbe.scores.single.last, -1);
    await capture(tester, 'n3_parties');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Nombres bruns pour les patates', (tester) async {
    await ouvrir(
      tester,
      const Page_Statistiques(),
      theme: ThemeApp.clair,
      parties: [pomme],
    );
    Color? couleur() => tester
        .widget<Text>(find.text('2').first)
        .style
        ?.color;
    await toucher(tester, find.text('Pomme'));
    await toucher(tester, find.text('Parties').first);
    expect(couleur(), AppColors.statPommes);
    await tester.runAsync(
      () => AffichageJeu.definirSkinPomme(SkinPomme.patate),
    );
    await toucher(tester, find.text('Jass'));
    await toucher(tester, find.text('Pomme'));
    expect(couleur(), AppColors.pinPatate);
    await tester.runAsync(() => AffichageJeu.definirSkinPomme(SkinPomme.pomme));
  });
}
