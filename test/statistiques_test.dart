/// ============================================================================
/// statistiques_test.dart — Tri, période et lieu de la page de statistiques.
///
/// Contenu principal :
///  - Periode : bornes, semaine du lundi, changement d'heure, décalage.
///  - Menus : tri et sens, période et flèches, lieu, tout afficher.
///  - Textes : « Pommes » ou « Patates » en mots, plus d'identifiant brut.
///  - Écrans : toutes les tailles, grand texte, thème sombre.
///  - CAPTURES=/dossier : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/compte_joueur.dart';
import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/lieu.dart';
import 'package:ca_joue/models/periode.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/widgets/statistiques/outils_stats.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices, ecrans;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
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

  JoueurPartie j(String id) => JoueurPartie(id: id, nom: id.toUpperCase());
  const maison = Lieu(46.5, 6.6), chalet = Lieu(46.1, 7.2);

  PartieEnregistree jass(
    String nom,
    DateTime date, {
    String gagnant = 'anna',
    String perdant = 'bob',
    Lieu? lieu,
    double points = 120,
  }) => PartieEnregistree(
    mode: 'jass',
    id: nom,
    nom: nom,
    dateInt: date.millisecondsSinceEpoch,
    objectif: 1000,
    lieu: lieu,
    equipe1: [j(gagnant)],
    equipe2: [j(perdant)],
    historique: [
      EntreeHistorique(
        ptsEquipe1: points,
        ptsEquipe2: 157 - points,
        estAnnonce: false,
      ),
    ],
  );

  Future<void> donnees() async {
    for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
      await Hive.box(b).clear();
    }
    await Hive.box('settings_box').put('languageCode', 'fr');
    for (final n in ['Anna', 'Bob', 'Carl']) {
      await GestionComptes.sauvegarderCompte(
        CompteJoueur(id: n.toLowerCase(), prenom: n, nom: 'Test'),
      );
    }
    for (final p in [
      jass('Janvier', DateTime(2025, 1, 10, 20), lieu: maison),
      jass('Mars un', DateTime(2025, 3, 3, 20), lieu: chalet),
      jass(
        'Mars deux',
        DateTime(2025, 3, 9, 23),
        gagnant: 'bob',
        perdant: 'anna',
      ),
      jass(
        'Avril',
        DateTime(2025, 4, 2, 20),
        gagnant: 'carl',
        perdant: 'bob',
        lieu: maison,
        points: 150,
      ),
      PartieEnregistree(
        mode: 'pomme',
        id: 'pomme',
        nom: 'Verger',
        dateInt: DateTime(2025, 4, 2, 21).millisecondsSinceEpoch,
        objectif: 7,
        joueursPomme: const [
          JoueurPommePartie(id: 'anna', points: 9, pommes: 2, place: 1),
          JoueurPommePartie(id: 'bob', points: 3, pommes: 4, place: 2),
        ],
      ),
    ]) {
      await GestionComptes.enregistrerPartie(p);
    }
    await NomsLieux.definir(maison, 'Maison');
    await NomsLieux.definir(chalet, 'Chalet');
  }

  Future<void> ouvrir(
    WidgetTester tester, {
    Size ecran = const Size(360, 760),
    double texte = 1,
    ThemeApp? theme,
  }) async {
    await tester.runAsync(() async {
      await donnees();
      if (theme != null) {
        await Hive.box('settings_box').put('themeApp', theme.name);
      }
    });
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = ecran;
    tester.platformDispatcher.textScaleFactorTestValue = texte;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const RepaintBoundary(child: MyApp()));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute(builder: (_) => const Page_Statistiques()));
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  Future<void> choisir(WidgetTester tester, String menu, String choix) async {
    await toucher(tester, find.text(menu));
    await toucher(tester, find.text(choix).last);
  }

  /// Titres des parties ou noms des joueurs, de haut en bas.
  List<String> ordre(WidgetTester tester, List<String> noms) {
    final presents = [
      for (final n in noms)
        if (find.text(n).evaluate().isNotEmpty) n,
    ];
    return presents..sort(
      (a, b) => tester
          .getTopLeft(find.text(a).first)
          .dy
          .compareTo(tester.getTopLeft(find.text(b).first).dy),
    );
  }

  const parties = ['Janvier', 'Mars un', 'Mars deux', 'Avril'];
  const grand = Size(360, 2400); // toutes les cartes construites

  test('Périodes', () {
    Periode p(TypePeriode t, DateTime d) => Periode.contenant(t, d);
    final semaine = p(TypePeriode.semaine, DateTime(2025, 3, 9, 23));
    expect(semaine.debut, DateTime(2025, 3, 3)); // lundi
    expect(semaine.fin, DateTime(2025, 3, 10));
    // Semaine du passage à l'heure d'été
    expect(
      p(TypePeriode.semaine, DateTime(2025, 3, 30, 12)).fin,
      DateTime(2025, 3, 31),
    );
    expect(
      p(TypePeriode.mois, DateTime(2025, 1, 31)).decalee(1).debut,
      DateTime(2025, 2),
    );
    expect(
      p(TypePeriode.mois, DateTime(2025, 1, 5)).decalee(-1).debut,
      DateTime(2024, 12),
    );
    final jour = p(TypePeriode.jour, DateTime(2025, 1, 1, 15));
    expect(jour.contient(DateTime(2025).millisecondsSinceEpoch), isTrue);
    expect(jour.contient(DateTime(2025, 1, 2).millisecondsSinceEpoch), isFalse);
    expect(
      p(TypePeriode.annee, DateTime(2024, 2, 29)).decalee(1).debut,
      DateTime(2025),
    );
    expect(Periode.tout.contient(0), isTrue);
  });

  testWidgets('Trier les parties : menu, sens et lieu', (tester) async {
    await ouvrir(tester, ecran: grand);
    await toucher(tester, find.text('Parties').first);
    expect(ordre(tester, parties), parties.reversed);
    await choisir(tester, 'Trier par', 'Croissant');
    expect(ordre(tester, parties), parties);
    await choisir(tester, 'Trier par', 'Lieu');
    // Chalet, Maison (la plus récente d'abord), puis sans lieu
    expect(ordre(tester, parties), [
      'Mars un',
      'Avril',
      'Janvier',
      'Mars deux',
    ]);
    await choisir(tester, 'Trier par', 'Décroissant');
    expect(ordre(tester, parties), [
      'Avril',
      'Janvier',
      'Mars un',
      'Mars deux',
    ]);
    expect(find.text('Lieu : Chalet'), findsOneWidget);
  });

  testWidgets('Trier les joueurs, dans les deux sens', (tester) async {
    await ouvrir(tester, ecran: grand);
    const noms = ['Anna Test', 'Bob Test', 'Carl Test'];
    await choisir(tester, 'Trier par', 'Défaites');
    expect(ordre(tester, noms).first, 'Bob Test');
    await choisir(tester, 'Trier par', 'Croissant');
    expect(ordre(tester, noms).last, 'Bob Test');
  });

  testWidgets('Période : mois, flèches et tout afficher', (tester) async {
    await ouvrir(tester, ecran: grand);
    await toucher(tester, find.text('Parties').first);
    // Rien ce mois-ci : la dernière partie jouée
    await choisir(tester, 'Période', 'Mois');
    expect(find.text('avril 2025'), findsOneWidget);
    expect(ordre(tester, parties), ['Avril']);
    await toucher(tester, find.byTooltip('Période précédente'));
    expect(find.text('mars 2025'), findsOneWidget);
    expect(ordre(tester, parties), ['Mars deux', 'Mars un']);
    await choisir(tester, 'Période', 'Semaine');
    expect(find.textContaining('mars'), findsWidgets);
    await toucher(tester, find.byTooltip('Période précédente'));
    expect(ordre(tester, parties), isEmpty);
    expect(find.text('Rien pour cette période ou ce lieu.'), findsOneWidget);
    await toucher(tester, find.text('Tout afficher'));
    expect(ordre(tester, parties).length, 4);

    await choisir(tester, 'Période', 'Année');
    expect(find.text('2025'), findsOneWidget);
    await toucher(tester, find.text('2025'));
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await toucher(tester, find.text('Annuler'));
    // Avant la première partie : flèche inactive
    expect(
      tester.widget<BarrePeriode>(find.byType(BarrePeriode)).onPrecedente,
      isNull,
    );
  });

  testWidgets('Période et lieu filtrent aussi les joueurs', (tester) async {
    await ouvrir(tester, ecran: grand);
    const noms = ['Anna Test', 'Bob Test', 'Carl Test'];
    expect(ordre(tester, noms).length, 3);
    await toucher(tester, find.text('Lieu'));
    await toucher(tester, find.textContaining('Chalet'));
    expect(ordre(tester, noms), ['Anna Test', 'Bob Test']);
    await choisir(tester, 'Période', 'Mois');
    // Avril : personne au chalet
    expect(ordre(tester, noms), isEmpty);
    await toucher(tester, find.byTooltip('Période précédente'));
    expect(ordre(tester, noms), ['Anna Test', 'Bob Test']);
  });

  testWidgets('Pommes en mots, et plus d\'identifiant brut', (tester) async {
    await ouvrir(tester, ecran: grand);
    await toucher(tester, find.text('Pomme'));
    expect(find.text('Pommes'), findsOneWidget);
    await toucher(tester, find.text('Anna Test'));
    expect(find.textContaining('Points : 9 · Pommes : 2'), findsOneWidget);
    expect(find.textContaining('17436'), findsNothing);
    await toucher(tester, find.textContaining('Partie 1'));
    expect(find.text('mercredi 2 avril 2025'), findsOneWidget);
    await capture(tester, 's5_pomme');

    await tester.runAsync(
      () => AffichageJeu.definirSkinPomme(SkinPomme.patate),
    );
    await toucher(tester, find.text('Jass'));
    await toucher(tester, find.text('Pomme'));
    expect(find.text('Patates'), findsOneWidget);
  });

  testWidgets('Supprimer la dernière partie localisée', (tester) async {
    await ouvrir(tester, ecran: grand);
    await toucher(tester, find.text('Parties').first);
    await choisir(tester, 'Trier par', 'Lieu');
    await tester.runAsync(() async {
      for (final id in ['Janvier', 'Mars un']) {
        await GestionComptes.supprimerPartie(id);
      }
    });
    await toucher(tester, find.byIcon(Icons.delete).at(1)); // Avril
    await toucher(tester, find.text('Supprimer'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(ordre(tester, parties), ['Mars deux']);
  });

  for (final (nom, ecran, texte, theme) in [
    for (final e in ecrans) ('${e.width.toInt()}', e, 1.0, null),
    ('texte', const Size(360, 760), 1.5, null),
    ('sombre', const Size(360, 760), 1.0, ThemeApp.sombre),
  ]) {
    testWidgets('Sans débordement : $nom', (tester) async {
      await ouvrir(tester, ecran: ecran, texte: texte, theme: theme);
      await capture(tester, 's1_joueurs_$nom');
      await toucher(tester, find.text('Trier par'));
      await capture(tester, 's2_menu_$nom');
      await toucher(tester, find.text('Défaites').last);
      await choisir(tester, 'Période', 'Semaine');
      await toucher(tester, find.text('Parties').first);
      await capture(tester, 's3_parties_$nom');
      await choisir(tester, 'Période', 'Jour');
      await capture(tester, 's4_jour_$nom');
      expect(tester.takeException(), isNull);
    });
  }
}
