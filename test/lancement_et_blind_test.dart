/// ============================================================================
/// lancement_et_blind_test.dart — Lancement des parties et suivi de la blind.
///
/// Contenu principal :
///  - Jass / Mise : joueurs manquants, « Compléter », « Changer les équipes ».
///  - Table sans équipes, lancement sans désigner personne.
///  - Pomme : points en barres, progression ; blind : ordre, « Tour suivant », annulation, sauvegarde.
///  - Chargement d'une partie de Pomme : aperçu.
///  - Thèmes : un nouveau thème part de celui qui est utilisé.
///  - Couleur d'atout : boutons, historique, sauvegarde, statistiques.
///  - Variantes : sélecteur, partie enregistrée et rechargée.
///  - Points doublés : atout exigé, changé, annulé, statistiques ; règles ouvertes depuis la partie.
///  - Comptage avancé (cartes, match, reste) et historique de la Pomme.
///  - CAPTURES=/dossier dans l'environnement : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/l10n/l10n_ext.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/comptage_cartes.dart';
import 'package:ca_joue/models/couleur_carte.dart';
import 'package:ca_joue/models/entree_point.dart';
import 'package:ca_joue/models/ordre_atout.dart';
import 'package:ca_joue/models/variante.dart';
import 'package:ca_joue/pages/Page_Parametre.dart';
import 'package:ca_joue/pages/Page_Statistique.dart';
import 'package:ca_joue/pages/Page_Theme_Personnalise.dart';
import 'package:ca_joue/pages/commun/Page_Comptage.dart';
import 'package:ca_joue/pages/jass/Page_Jass_game.dart';
import 'package:ca_joue/pages/jass/Page_Jass_setup.dart';
import 'package:ca_joue/pages/mise/Page_Mise_setup.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_setup.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/widgets/couleurs_cartes.dart';
import 'package:ca_joue/widgets/icone_pomme.dart';
import 'package:ca_joue/widgets/reglages.dart';
import 'package:ca_joue/widgets/jeu_equipes/face_a_face.dart';
import 'package:ca_joue/widgets/jeu_equipes/ordre_atout.dart';
import 'package:ca_joue/widgets/jeu_equipes/panneau_annonces.dart';
import 'package:ca_joue/widgets/jeu_equipes/saisie.dart';
import 'package:ca_joue/widgets/jeu_equipes/score.dart';
import 'package:ca_joue/widgets/jeu_equipes/table_joueurs.dart';
import 'package:ca_joue/widgets/joueurs.dart';
import 'package:ca_joue/widgets/points_en_barres.dart';
import 'package:ca_joue/widgets/pomme/carte_joueur.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices;

List<Map<String, String>> joueurs(List<String> noms) => [
  for (final n in noms) {'id': 'invite_$n', 'nom': n},
];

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
    // En mémoire : aucune écriture sur le disque
    for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
      await Hive.openBox(b, bytes: Uint8List(0));
    }
    await Hive.box('settings_box').put('languageCode', 'fr');
    // Questions « qui ? » : voir carte_et_avril_test.dart
    await AffichageJeu.definirDemandeNoms(DemandeNoms.jamais);
  });
  tearDownAll(Hive.close);

  Future<void> ouvrir(WidgetTester tester, Widget page) async {
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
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

  Future<void> lancer(
    WidgetTester tester,
    Type page,
    Map<String, dynamic> config,
  ) async {
    final dynamic etat = tester.state(find.byType(page));
    etat.appliquerConfiguration(config);
    await tester.pump(const Duration(seconds: 6)); // message affiché
    await tester.pumpAndSettle();
    await toucher(tester, find.text('Commencer'));
  }

  test('Nombre de joueurs', () {
    expect(OrdreAtout.nombreInvalide('jass', 0, 0), isTrue);
    expect(OrdreAtout.nombreInvalide('jass', 1, 1), isTrue);
    expect(OrdreAtout.nombreInvalide('jass', 2, 2), isFalse);
    expect(OrdreAtout.nombreInvalide('mise', 1, 1), isTrue);
    expect(OrdreAtout.nombreInvalide('mise', 2, 1), isFalse);
    expect(OrdreAtout.equipesAChanger('jass', 3, 1), isTrue);
    expect(OrdreAtout.equipesAChanger('jass', 3, 2), isFalse);
    expect(OrdreAtout.equipesAChanger('mise', 4, 1), isTrue);
  });

  testWidgets('Jass : moins de 4 joueurs, compléter', (tester) async {
    await ouvrir(tester, const Page_Jass_setup());
    await lancer(tester, Page_Jass_setup, {
      'joueurequipe1': joueurs(['Anna', 'Bob']),
      'joueurequipe2': joueurs(['Carl']),
    });
    expect(find.textContaining('au moins 4 joueurs'), findsOneWidget);
    expect(find.text('Changer les équipes'), findsNothing);
    await capture(tester, 'a1_moins');
    await toucher(tester, find.text('Compléter'));
    expect(find.byType(SiegeJoueur), findsNWidgets(4));
  });

  testWidgets('Mise : moins de 3 joueurs, compléter', (tester) async {
    await ouvrir(tester, const Page_Mise_setup());
    await lancer(tester, Page_Mise_setup, <String, dynamic>{});
    expect(find.textContaining('au moins 3 joueurs'), findsOneWidget);
    await toucher(tester, find.text('Compléter'));
    expect(find.byType(SiegeJoueur), findsNWidgets(3));
  });

  test('Mise : la plus petite équipe fait atout à chaque tour', () {
    List<Siege> tours(String mode, int nb1, int nb2, OrdreAtout ordre) => [
      for (var t = 0; t < 4; t++) ordre.courant(mode, nb1, nb2, t),
    ];
    // Un contre deux, puis deux contre trois : chacun son tour
    expect(tours('mise', 2, 1, const OrdreAtout(depart: 0)), [
      for (var t = 0; t < 4; t++) (equipe: 2, index: 0),
    ]);
    const deux = [(equipe: 1, index: 1), (equipe: 1, index: 0)];
    for (final antiHoraire in [false, true]) {
      final ordre = OrdreAtout.pour(
        (equipe: 1, index: 1),
        mode: 'mise',
        nb1: 2,
        nb2: 3,
        tours: 0,
        antiHoraire: antiHoraire,
      );
      expect(tours('mise', 2, 3, ordre), [...deux, ...deux]);
    }
    // Ancienne partie, où l'atout tournait entre tous : toujours lisible
    expect(
      const OrdreAtout(depart: 4).courant('mise', 2, 3, 0).equipe,
      1,
    );
    expect(tours('jass', 2, 2, const OrdreAtout(depart: 0)), [
      for (var i = 0; i < 2; i++) ...[
        (equipe: 1, index: i),
        (equipe: 2, index: i),
      ],
    ]);
  });

  testWidgets('Mise 1 contre 2 : le joueur seul est déjà désigné', (
    tester,
  ) async {
    await ouvrir(tester, const Page_Mise_setup());
    await lancer(tester, Page_Mise_setup, {
      'joueurequipe1': joueurs(['Anna']),
      'joueurequipe2': joueurs(['Carl', 'Dora']),
      'objectif1': '500',
      'objectif2': '1000',
    });
    Finder siege(String nom) => find.widgetWithText(SiegeJoueur, nom);
    bool atout(String nom) => tester.widget<SiegeJoueur>(siege(nom)).atout;
    expect(find.textContaining('le moins de joueurs'), findsOneWidget);
    expect(atout('Anna'), isTrue);
    await toucher(tester, siege('Carl')); // grande équipe : sans effet
    expect(atout('Carl'), isFalse);
    expect(atout('Anna'), isTrue);
    await capture(tester, 'a5_mise');
    await toucher(tester, find.text('Valider'));
    for (var tour = 0; tour < 2; tour++) {
      await tester.enterText(find.byType(ChampPoints).first, '100');
      await tester.pumpAndSettle();
      await toucher(tester, find.byType(BoutonValider));
      Finder puce(String nom) => find.descendant(
        of: find.byType(PuceAtout),
        matching: find.text(nom),
      );
      expect(puce('Anna'), findsWidgets);
      expect(puce('Carl'), findsNothing);
      expect(puce('Dora'), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Jass 3 contre 1 : changer les équipes', (tester) async {
    await ouvrir(tester, const Page_Jass_setup());
    await lancer(tester, Page_Jass_setup, {
      'joueurequipe1': joueurs(['Anna', 'Bob', 'Carl']),
      'joueurequipe2': joueurs(['Dora']),
    });
    await capture(tester, 'a2_pair');
    await toucher(tester, find.text('Changer les équipes'));
    await toucher(tester, find.widgetWithText(SiegeJoueur, 'Bob'));
    await capture(tester, 'a3_table');
    await toucher(
      tester,
      find
          .descendant(
            of: find.byType(DispositionTable),
            matching: find.byIcon(Icons.swap_horiz),
          )
          .first,
    );
    await capture(tester, 'a4_apres');
    await toucher(tester, find.text('Valider'));
    // Équipes correctes : la fenêtre de l'atout s'ouvre directement
    expect(find.text('Qui fait atout en premier ?'), findsOneWidget);
    expect(find.byType(SiegeJoueur), findsNWidgets(4));
  });

  testWidgets('Pomme : suivi de la blind', (tester) async {
    await ouvrir(tester, const Page_Pomme_setup());
    final dynamic setup = tester.state(find.byType(Page_Pomme_setup));
    // Ancienne configuration : la blind était une variante
    setup.appliquerConfiguration({
      'objectif': '2',
      'variante': 'pommeBlind',
      'joueur': joueurs(['Anna', 'Bob', 'Carl']),
    });
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    expect(AffichageJeu.variante('pomme'), Variante.classique);
    expect(find.text('Joueurs (3)'), findsOneWidget);
    await capture(tester, 'b1_setup');
    await toucher(tester, find.text('Commencer'));
    await toucher(tester, find.widgetWithText(SiegeJoueur, 'Bob'));
    await capture(tester, 'b2_ordre');
    await toucher(tester, find.text('Valider'));

    String? blind() => tester
        .widgetList<CarteJoueurPomme>(find.byType(CarteJoueurPomme))
        .where((c) => c.blind)
        .firstOrNull
        ?.nom;
    expect(blind(), 'Bob');
    await capture(tester, 'b3_partie');
    await toucher(tester, find.text('Tour suivant'));
    expect(blind(), 'Carl');
    await toucher(tester, find.text('Tour suivant'));
    expect(blind(), 'Anna');

    Future<void> menu(String libelle) async {
      await toucher(tester, find.byIcon(Icons.menu));
      if (find.text(libelle).hitTestable().evaluate().isEmpty) {
        await toucher(tester, find.text('Affichage'));
        await capture(tester, 'b4_menu');
      }
      await toucher(tester, find.text(libelle));
    }

    await menu('Annuler la dernière action');
    expect(blind(), 'Carl');

    // Carl atteint l'objectif : il passe son tour
    final plus = find.descendant(
      of: find.widgetWithText(CarteJoueurPomme, 'Carl'),
      matching: find.byIcon(Icons.add_circle_outline),
    ).first;
    await toucher(tester, plus);
    await toucher(tester, plus);
    await toucher(tester, find.text('Continuer la partie'));
    expect(blind(), 'Anna');

    final prefs = await SharedPreferences.getInstance();
    final sauvegarde =
        jsonDecode(prefs.getString('sauvegarde_auto_pomme')!) as Map;
    expect(sauvegarde['suiviBlind'], isTrue);
    expect(sauvegarde['blind'], 'invite_Carl');

    await menu('Suivi de la blind');
    expect(blind(), isNull);
    expect(find.text('Tour suivant'), findsNothing);
    expect(find.byType(PuceAtout), findsNothing);
  });

  testWidgets('Joueurs autour de la table, sans équipes', (tester) async {
    await ouvrir(tester, const Page_Pomme_setup());
    // Vide : deux places
    await toucher(tester, find.text('Joueurs (0)'));
    expect(
      find.descendant(
        of: find.byType(CadreSiege),
        matching: find.byIcon(Icons.person_add),
      ),
      findsNWidgets(2),
    );
    await toucher(tester, find.text('Annuler'));
    final dynamic setup = tester.state(find.byType(Page_Pomme_setup));
    setup.appliquerConfiguration({
      'joueur': joueurs(['Anna', 'Bob', 'Carl', 'Dora']),
    });
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await toucher(tester, find.text('Joueurs (4)'));
    await toucher(tester, find.widgetWithText(SiegeJoueur, 'Anna'));
    await toucher(tester, find.widgetWithText(SiegeJoueur, 'Bob'));
    await capture(tester, 's1_table');
    // Dans la liste : Bob, Anna, Carl, Dora ; Carl s'en va
    await toucher(
      tester,
      find
          .descendant(
            of: find.byType(BoiteJoueurs),
            matching: find.byType(InkResponse),
          )
          .at(2),
    );
    expect(find.widgetWithText(SiegeJoueur, 'Carl'), findsNothing);
    await toucher(tester, find.text('Valider'));
    expect(
      [for (final j in setup.joueurs) j['nom']],
      ['Bob', 'Anna', 'Dora'],
    );
    expect(tester.takeException(), isNull);
  });

  for (final obligatoire in [false, true]) {
    testWidgets('Lancer sans désigner : obligatoire = $obligatoire', (
      tester,
    ) async {
      AffichageJeu.definirDesignationObligatoire(obligatoire);
      addTearDown(() => AffichageJeu.definirDesignationObligatoire(false));
      bool validable() => tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Valider'))
          .enabled;

      await ouvrir(tester, const Page_Pomme_setup());
      await lancer(tester, Page_Pomme_setup, {
        'joueur': joueurs(['Anna', 'Bob', 'Carl']),
      });
      expect(find.text('Qui peut prendre la blind en premier ?'), findsOneWidget);
      await capture(tester, 's2_blind_$obligatoire');
      expect(validable(), !obligatoire);
      // Toucher deux fois : désigné, puis plus personne
      await toucher(tester, find.widgetWithText(SiegeJoueur, 'Bob'));
      expect(validable(), isTrue);
      await toucher(tester, find.widgetWithText(SiegeJoueur, 'Bob'));
      expect(validable(), !obligatoire);
      if (obligatoire) return;
      await toucher(tester, find.text('Valider'));
      expect(find.byType(Page_Pomme_game), findsOneWidget);
      expect(find.text('Tour suivant'), findsNothing);

      await ouvrir(tester, const Page_Jass_setup());
      await lancer(tester, Page_Jass_setup, {
        'joueurequipe1': joueurs(['Anna', 'Bob']),
        'joueurequipe2': joueurs(['Carl', 'Dora']),
      });
      await toucher(tester, find.text('Valider'));
      expect(find.byType(Page_Jass_game), findsOneWidget);
      expect(find.byType(PuceAtout), findsNothing);
      // On peut l'activer plus tard, depuis le menu
      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Affichage'));
      await toucher(tester, find.text("Suivi de l'atout"));
      await toucher(tester, find.widgetWithText(SiegeJoueur, 'Dora'));
      await toucher(tester, find.text('Valider'));
      expect(find.widgetWithText(PuceAtout, 'Dora'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Pomme : points en barres et progression', (tester) async {
    addTearDown(() {
      AffichageJeu.definirBarres('pomme', false);
      AffichageJeu.definirProgression('pomme', Progression.fond);
    });
    for (final p in Progression.values) {
      AffichageJeu.definirBarres('pomme', false);
      AffichageJeu.definirProgression('pomme', p);
      await ouvrir(
        tester,
        Page_Pomme_game(
          nompartie: 'Test',
          objectif: '9',
          joueurs: [
            {'id': 'invite_a', 'nom': 'Anna', 'point': '7', 'pomme': '2'},
            {'id': 'invite_b', 'nom': 'Bob', 'point': '3', 'pomme': '12'},
          ],
        ),
      );
      expect(find.text('5 pts'), findsOneWidget);
      await capture(tester, 's3_chiffres_${p.name}');
      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Affichage'));
      await toucher(tester, find.text('Chiffres'));
      await toucher(tester, find.text('Barres').last);
      expect(AffichageJeu.barres('pomme'), isTrue);
      expect(find.text('5 pts'), findsNothing);
      final anna = tester.widget<PointsEnBarres>(
        find.descendant(
          of: find.widgetWithText(CarteJoueurPomme, 'Anna'),
          matching: find.byType(PointsEnBarres),
        ),
      );
      expect([anna.points, anna.pommes], [7, 2]);
      expect(
        find.descendant(
          of: find.byType(PointsEnBarres),
          matching: find.byType(IconePomme),
        ),
        findsNWidgets(4),
        reason: '2 pour Anna, et 12 = une tarte et 2 pommes',
      );
      expect(find.byType(IconeLot), findsOneWidget);
      await toucher(tester, find.byTooltip('Point').first);
      await toucher(tester, find.byTooltip('Pomme').first);
      final apres = tester.widget<PointsEnBarres>(
        find.byType(PointsEnBarres).first,
      );
      expect([apres.points, apres.pommes], [8, 3]);
      await capture(tester, 's3_tarte_${p.name}');
      // Patates : choisies pendant la partie
      expect(find.bySemanticsLabel('Paquet de chips nature'), findsNothing);
      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Affichage'));
      await toucher(tester, find.text('Pomme').last);
      await toucher(tester, find.text('Patate').last);
      expect(AffichageJeu.skinPomme, SkinPomme.patate);
      expect(find.byTooltip('Patate'), findsNWidgets(2));
      expect(find.byIcon(FontAwesomeIcons.appleWhole.data), findsNothing);
      await capture(tester, 's3_patates_${p.name}');
      AffichageJeu.definirSkinPomme(SkinPomme.pomme);
      await capture(tester, 's3_barres_${p.name}');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Barres annulées par les pommes, en rouge', (tester) async {
    addTearDown(() => AffichageJeu.definirBarresAnnulees(false));
    // Nombre de barres rouges de chaque groupe de cinq
    Future<List<int>> rouges(int points, int annules) async {
      await ouvrir(
        tester,
        Material(
          child: PointsEnBarres(points: points, pommes: 1, annules: annules),
        ),
      );
      await capture(tester, 'w_${points}_$annules');
      return [
        for (final p in tester.widgetList<CustomPaint>(find.byType(CustomPaint)))
          if (p.painter case final PeintreBarres b)
            b.annules.clamp(0, b.total),
      ];
    }

    expect(await rouges(12, 3), [0, 0, 0], reason: 'désactivé');
    AffichageJeu.definirBarresAnnulees(true);
    expect(await rouges(12, 3), [0, 1, 2]);
    expect(await rouges(12, 0), [0, 0, 0]);
    expect(await rouges(3, 5), [3]); // Ram's : plus perdu que gagné
  });

  test('Forcer les informations : interrupteur général', () async {
    expect(AffichageJeu.forcerInfos, isFalse);
    await AffichageJeu.definirForcerInfos(true);
    expect(AffichageJeu.atoutObligatoire, isTrue);
    expect(AffichageJeu.designationObligatoire, isTrue);
    await AffichageJeu.definirAtoutObligatoire(false);
    expect(AffichageJeu.forcerInfos, isFalse);
    await AffichageJeu.definirForcerInfos(false);
    expect(AffichageJeu.designationObligatoire, isFalse);
  });

  testWidgets('Paramètres : explication propre à chaque jeu', (tester) async {
    await ouvrir(tester, const SizedBox());
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await toucher(tester, find.byIcon(Icons.settings));
    Future<void> menu(String nom) => toucher(tester, find.text(nom).last);
    Finder ligne(String nom) =>
        find.widgetWithText(SwitchListTile, nom, skipOffstage: false);

    // Les menus du bas ne sont construits qu'en défilant
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    // Jeu par jeu : un menu par jeu, avec sa propre explication
    await menu('Avancé');
    for (final (jeu, texte) in [
      ('Jass', 'le même nombre de joueurs'),
      ('Mise', 'exactement un joueur de plus'),
    ]) {
      await menu(jeu);
      await toucher(
        tester,
        find.descendant(
          of: find.ancestor(
            of: find.text("Suivi de l'atout"),
            matching: find.byType(TitreReglage),
          ),
          matching: find.byIcon(Icons.info_outline),
        ),
      );
      expect(find.textContaining(texte), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await menu(jeu);
    }
    await menu('Pomme');
    expect(find.text("Suivi de l'atout"), findsNothing);
    await capture(tester, 'c1_param');
    await menu('Pomme');
    await toucher(tester, ligne('Tartes et chips'));
    expect(AffichageJeu.tartesEtChips, isFalse);
    await capture(tester, 'c3_tartes');
    await AffichageJeu.definirTartesEtChips(true);
    await menu('Avancé');
    await menu('Règles');
    await toucher(tester, ligne('Forcer les informations non essentielles'));
    expect(AffichageJeu.atoutObligatoire, isTrue);
    expect(AffichageJeu.designationObligatoire, isTrue);
    await capture(tester, 'c2_forcer');
    await AffichageJeu.definirForcerInfos(false);
    expect(find.byType(Page_Parametre), findsOneWidget);
  });

  testWidgets('Pomme : aperçu avant de charger', (tester) async {
    await ouvrir(tester, const SizedBox());
    Map<String, Object> joueur(String nom, double point, double pomme) => {
      'id': 'invite_$nom',
      'nom': nom,
      'point': point,
      'pomme': pomme,
    };
    Map<String, Object> action(String nom, String type) => {
      'joueur': nom,
      'type': type,
      'valeur': 1.0,
    };
    final partie = {
      'nompartie': 'Vendredi',
      'objectif': '7',
      'dateModification': '28/12/2026 18:00:00',
      'listejoueur': [
        joueur('Anna', 1, 1),
        joueur('Bob', 2, 0),
        joueur('Carl', 0, 0),
      ],
      'historique': [
        action('Bob', 'point'),
        action('Anna', 'pomme'),
        {'type': 'tour', 'avant': 'invite_Anna'},
        action('Bob', 'point'),
        action('Anna', 'point'),
      ],
    };
    SharedPreferences.setMockInitialValues({
      'sauvegarde_auto_pomme': jsonEncode({
        ...partie,
        'suiviBlind': true,
        'blind': 'invite_Bob',
      }),
      'sauvegarde_partie_pomme': ['Ancienne'],
      // Partie d'avant la blind : ni tours, ni classement
      'pomme_save_Ancienne': jsonEncode({
        ...partie,
        'nomSauvegarde': 'Ancienne',
        'historique': [action('Bob', 'point'), action('Anna', 'pomme')],
      }),
    });
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute(
            builder: (_) => const Page_Pomme_game(
              nompartie: '',
              objectif: '',
              joueurs: [],
              ouvrirchargementauto: true,
            ),
          ),
        );
    await tester.pumpAndSettle();
    await capture(tester, 'd1_liste');

    await toucher(tester, find.text('Sauvegarde automatique'));
    expect(find.text('Vendredi'), findsOneWidget);
    expect(
      tester
          .widgetList<SiegeJoueur>(find.byType(SiegeJoueur))
          .where((s) => s.atout)
          .single
          .nom,
      'Bob',
    );
    await toucher(tester, find.text('Tour n°1'));
    expect(find.text('Blind: Anna'), findsOneWidget);
    await capture(tester, 'd2_apercu');
    await toucher(tester, find.text('Fermer'));

    await toucher(tester, find.text('Ancienne'));
    expect(find.textContaining('Tour n°'), findsNothing);
    await capture(tester, 'd3_ancienne');
    await toucher(tester, find.text('Fermer'));

    await toucher(tester, find.text('Charger').first);
    expect(find.byType(CarteJoueurPomme), findsNWidgets(3));
  });

  test('Thème copié : aucune nuance perdue', () {
    for (final palette in palettesThemes.values) {
      final copie = PaletteTheme.depuisMap(palette.versMap());
      expect(copie.versMap(), palette.versMap());
    }
    // Thème d'avant : les nuances absentes sont déduites
    final ancien = palettesThemes[ThemeApp.ocean]!.versMap()
      ..removeWhere(
        (c, _) => ['primary', 'surface', 'ombres', 'texteAccent'].contains(c),
      );
    expect(PaletteTheme.depuisMap(ancien).primary, const Color(0xFF0B2E4F));
  });

  testWidgets('Nouveau thème : part du thème utilisé', (tester) async {
    await ouvrir(tester, const SizedBox());
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await toucher(tester, find.byIcon(Icons.settings));

    Future<void> choisir(String nom) async {
      await toucher(tester, find.text('Thème'));
      await toucher(tester, find.text(nom).last);
    }

    Color fond() => Theme.of(
      tester.element(find.byType(ListView).first),
    ).scaffoldBackgroundColor;

    await choisir('Violet');
    await capture(tester, 'e1_violet');
    final violet = palettesThemes[ThemeApp.violet]!;
    expect(fond(), violet.fond);
    await choisir('Océan');
    await choisir('Ajouter un thème');
    await capture(tester, 'e2_editeur');
    await tester.scrollUntilVisible(
      find.text('Enregistrer'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Paramètres'), findsOneWidget);
    expect(
      themesPerso.value.single.palette.versMap(),
      palettesThemes[ThemeApp.ocean]!.versMap(),
    );
  });

  group("Couleur d'atout", () {
    Finder bouton(CouleurCarte c) => find.descendant(
      of: find.byType(ChoixCouleur),
      matching: find.byWidgetPredicate(
        (w) => w is SymboleCouleur && w.couleur == c,
      ),
    );
    CouleurCarte? choisie(WidgetTester tester) =>
        tester.widget<ChoixCouleur>(find.byType(ChoixCouleur)).choisie;
    Future<Map> sauvegarde(String cle) async =>
        jsonDecode((await SharedPreferences.getInstance()).getString(cle)!)
            as Map;

    testWidgets('Jass', (tester) async {
      await ouvrir(
        tester,
        Page_Jass_game(
          nompartie: 'Test',
          objectif: '1000',
          nomequipe1: '',
          nomequipe2: '',
          joueurequipe1: joueurs(['Anna', 'Bob']),
          joueurequipe2: joueurs(['Carl', 'Dora']),
          atout: const OrdreAtout(depart: 0),
        ),
      );
      await toucher(tester, bouton(CouleurCarte.coeur));
      expect(choisie(tester), CouleurCarte.coeur);
      await toucher(tester, bouton(CouleurCarte.coeur));
      expect(choisie(tester), isNull);
      await toucher(tester, bouton(CouleurCarte.pique));
      await capture(tester, 'f1_jass');
      expect((await sauvegarde('jass_auto_save'))['couleurAtout'], 'pique');

      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pumpAndSettle();
      await toucher(tester, find.text('Valider les points'));
      expect(choisie(tester), isNull);
      final apres = await sauvegarde('jass_auto_save');
      expect(apres.containsKey('couleurAtout'), isFalse);
      expect((apres['historique'] as List).last['couleurAtout'], 'pique');

      await toucher(tester, find.text('Historique'));
      expect(find.byType(PastilleCouleur), findsOneWidget);
      await capture(tester, 'f2_historique');
      await tester.tapAt(const Offset(355, 300));
      await tester.pumpAndSettle();

      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Annuler la dernière action'));
      expect(choisie(tester), CouleurCarte.pique);
    });

    testWidgets('Face à face et cartes allemandes', (tester) async {
      AffichageJeu.definirDisposition('jass', Disposition.faceAFace);
      AffichageJeu.definirCartesAllemandes(true);
      await ouvrir(
        tester,
        Page_Jass_game(
          nompartie: 'Test',
          objectif: '1000',
          nomequipe1: '',
          nomequipe2: '',
          joueurequipe1: joueurs(['Anna', 'Bob']),
          joueurequipe2: joueurs(['Carl', 'Dora']),
          atout: const OrdreAtout(depart: 0),
        ),
      );
      expect(find.byTooltip('Glands'), findsOneWidget);
      await capture(tester, 'f3_face');
      AffichageJeu.definirDisposition('jass', Disposition.normal);
    });

    testWidgets('Pomme', (tester) async {
      await ouvrir(
        tester,
        Page_Pomme_game(
          nompartie: '',
          objectif: '7',
          joueurs: joueurs(['Anna', 'Bob', 'Carl']),
          suiviBlind: true,
          blind: 'invite_Anna',
        ),
      );
      await toucher(tester, bouton(CouleurCarte.trefle));
      await capture(tester, 'f4_pomme');
      await toucher(tester, find.text('Tour suivant'));
      expect(choisie(tester), isNull);
      final tour =
          ((await sauvegarde('sauvegarde_auto_pomme'))['historique'] as List)
              .last;
      expect(tour['couleurAtout'], 'trefle');
      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Annuler la dernière action'));
      expect(choisie(tester), CouleurCarte.trefle);
      AffichageJeu.definirCartesAllemandes(false);
    });

    testWidgets('Statistiques', (tester) async {
      final partie = PartieEnregistree(
        mode: 'jass',
        id: '1',
        dateInt: 1,
        nom: 'Lundi',
        objectif: 1000,
        equipe1: const [JoueurPartie(id: 'invite_Anna', nom: 'Anna')],
        equipe2: const [JoueurPartie(id: 'invite_Bob', nom: 'Bob')],
        historique: [
          for (final c in [...CouleurCarte.values, null])
            EntreeHistorique(
              ptsEquipe1: 100,
              ptsEquipe2: 57,
              estAnnonce: false,
              couleurAtout: c,
            ),
        ],
      );
      Hive.box('parties_box').put('1', partie.toMap());
      await ouvrir(tester, const Page_Statistiques());
      await toucher(tester, find.text('Parties').first);
      await toucher(tester, find.textContaining('Lundi'));
      await toucher(tester, find.text('Atout'));
      await tester.ensureVisible(find.text('Tour n°5  '));
      await tester.pumpAndSettle();
      expect(find.byType(PastilleCouleur), findsNWidgets(4));
      await capture(tester, 'f5_stats');
    });

    testWidgets('Réglage', (tester) async {
      await ouvrir(tester, const SizedBox());
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await toucher(tester, find.byIcon(Icons.settings));
      await toucher(tester, find.text('Affichage des parties'));
      await toucher(tester, find.text('Romandes'));
      await toucher(tester, find.text('Allemandes').last);
      expect(AffichageJeu.cartesAllemandes, isTrue);
      await capture(tester, 'f6_param');
      AffichageJeu.definirCartesAllemandes(false);
    });
  });

  testWidgets('Thème : remettre une couleur de base', (tester) async {
    final base = palettesThemes[ThemeApp.sombre]!;
    await ouvrir(
      tester,
      Page_Theme_Personnalise(depart: base, onThemeChanged: (_) {}),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    final remettre = find.byTooltip('Remettre la couleur de base');
    expect(remettre, findsNothing);
    for (final ligne in ['Fond des pages', 'Joueur qui fait atout']) {
      await toucher(tester, find.text(ligne));
      await tester.enterText(find.byType(TextField).last, 'FF0000');
      await tester.pumpAndSettle();
      await capture(tester, 'g0_choix');
      await toucher(tester, find.widgetWithText(FilledButton, 'Choisir'));
    }
    expect(remettre, findsNWidgets(2));
    await capture(tester, 'g1_theme');
    await toucher(tester, remettre.first);
    await toucher(tester, remettre.first);
    expect(remettre, findsNothing);
    final dynamic etat = tester.state(find.byType(Page_Theme_Personnalise));
    expect(etat.paletteCourante.versMap(), base.versMap());
  });

  test('Comptage : valeurs, reste et match', () {
    const atout = CouleurCarte.coeur;
    final c = Comptage();
    expect(Comptage.jeu, hasLength(36));
    c.basculer((couleur: atout, valeur: ValeurCarte.valet), 'a');
    c.basculer((couleur: atout, valeur: ValeurCarte.neuf), 'a');
    c.basculer((couleur: CouleurCarte.pique, valeur: ValeurCarte.valet), 'a');
    c.basculer((couleur: CouleurCarte.pique, valeur: ValeurCarte.neuf), 'a');
    expect(c.points('a', atout), 20 + 14 + 2 + 0);
    c.donnerReste('b');
    expect(c.nombre('b'), 32);
    expect(c.complet(atout), isFalse); // dernier pli inconnu
    c.basculerDernierPli('b');
    expect(c.complet(atout), isTrue);
    expect(c.points('a', atout) + c.points('b', atout), 157);

    c
      ..effacer()
      ..donnerReste('a');
    expect(c.aMatch('a'), isTrue);
    expect(c.complet(atout), isTrue); // dernier pli déduit
    expect(c.points('a', atout), 257);
    expect(c.points('b', atout), 0);
  });

  test('Comptage : plis entiers', () {
    final c = Comptage();
    expect(c.plisEntiers('a', 4), isTrue); // aucune carte
    for (final v in ValeurCarte.values.take(3)) {
      c.basculer((couleur: CouleurCarte.coeur, valeur: v), 'a');
    }
    expect(c.plisEntiers('a', 4), isFalse);
    expect(c.plisEntiers('a', 3), isTrue);
    expect(c.plisEntiers('a', 5), isTrue); // 36 ne se divise pas par 5
    expect(c.plisEntiers('a', null), isTrue);
    c.basculer((couleur: CouleurCarte.coeur, valeur: ValeurCarte.neuf), 'a');
    expect(c.plisEntiers('a', 4), isTrue);
  });

  test('Comptage : cartes non distribuées', () {
    const atout = CouleurCarte.coeur;
    final c = Comptage();
    expect(c.validable(atout), isFalse); // aucune carte
    c.basculer((couleur: atout, valeur: ValeurCarte.valet), 'a');
    expect(c.validable(null), isFalse);
    expect(c.validable(atout), isTrue);
    // Une seule équipe comptée : l'autre reçoit le reste
    expect(c.pointsEquipe('a', 'b', atout), 20);
    expect(c.pointsEquipe('b', 'a', atout), 137);
    c.basculerDernierPli('a');
    expect(c.pointsEquipe('b', 'a', atout), 132);
    c.basculerDernierPli('b');
    expect(c.pointsEquipe('b', 'a', atout), 137);
    // Les deux ont des cartes : seules les cartes distribuées comptent
    c.basculer((couleur: atout, valeur: ValeurCarte.neuf), 'b');
    expect(c.pointsEquipe('a', 'b', atout), 20);
    expect(c.pointsEquipe('b', 'a', atout), 19);
    // Match : 257 à 0
    c
      ..effacer()
      ..donnerReste('a');
    expect(c.pointsEquipe('a', 'b', atout), 257);
    expect(c.pointsEquipe('b', 'a', atout), 0);
  });

  test('Mode d\'affichage : ancien réglage repris', () {
    final box = Hive.box('settings_box');
    addTearDown(() => box.deleteAll(['faceAFace_mise', 'disposition_mise']));
    expect(AffichageJeu.disposition('mise'), Disposition.normal);
    box.put('faceAFace_mise', true);
    expect(AffichageJeu.disposition('mise'), Disposition.faceAFace);
    AffichageJeu.definirDisposition('mise', Disposition.normal);
    expect(AffichageJeu.disposition('mise'), Disposition.normal);
  });

  Page_Jass_game jass() => Page_Jass_game(
    nompartie: 'Test',
    objectif: '1000',
    nomequipe1: 'Les Montagnards',
    nomequipe2: 'Les Vaudois',
    joueurequipe1: joueurs(['Anna', 'Bob']),
    joueurequipe2: joueurs(['Carl', 'Dora']),
    atout: const OrdreAtout(depart: 0),
  );

  testWidgets('Mode même sens, choisi dans le menu', (tester) async {
    addTearDown(() {
      AffichageJeu.definirDisposition('jass', Disposition.normal);
      AffichageJeu.definirBarres('jass', false);
    });
    Future<void> choisir(String actuel, String voulu) async {
      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Affichage'));
      await capture(tester, 'k0_menu');
      await toucher(tester, find.text(actuel));
      await tester.tap(find.text(voulu).last);
      await tester.pumpAndSettle();
      expect(find.text('Affichage'), findsNothing, reason: 'menu fermé');
    }

    await ouvrir(tester, jass());
    await choisir('Normal', 'Même sens');
    expect(AffichageJeu.disposition('jass'), Disposition.memeSens);
    final moities = find.byType(MoitieEquipe);
    expect(moities, findsNWidgets(2));
    expect(
      find.ancestor(of: moities, matching: find.byType(RotatedBox)),
      findsNothing,
    );
    double haut(String nom) => tester.getTopLeft(find.text(nom).first).dy;
    expect(haut('Les Montagnards'), lessThan(haut('Les Vaudois')));
    await capture(tester, 'k1_memesens');

    await choisir('Cercles', 'Barres');
    expect(AffichageJeu.barres('jass'), isTrue);
    await capture(tester, 'k2_barres');
    // Panneau d'annonces dans la moitié de l'équipe
    await toucher(tester, find.text('Annonces').first);
    expect(find.byType(PanneauAnnoncesEquipe), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PanneauAnnoncesEquipe), findsNothing);
    await choisir('Même sens', 'Face à face');
    expect(
      find.ancestor(of: moities, matching: find.byType(RotatedBox)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Atout obligatoire pour valider les points', (tester) async {
    AffichageJeu.definirAtoutObligatoire(true);
    addTearDown(() {
      AffichageJeu.definirAtoutObligatoire(false);
      AffichageJeu.definirDisposition('jass', Disposition.normal);
    });
    for (final d in Disposition.values) {
      AffichageJeu.definirDisposition('jass', d);
      await ouvrir(tester, jass());
      bool actif() =>
          tester.widget<BoutonValider>(find.byType(BoutonValider)).actif;
      expect(find.text('Valeur nulle ou invalide'), findsOneWidget);
      await tester.enterText(find.byType(ChampPoints).first, '100');
      await tester.pumpAndSettle();
      expect(actif(), isFalse);
      expect(find.text('Atout non sélectionné'), findsOneWidget);
      if (d == Disposition.normal) await capture(tester, 'k3_atout');
      await toucher(
        tester,
        find
            .descendant(
              of: find.byType(ChoixCouleur),
              matching: find.byType(SymboleCouleur),
            )
            .first,
      );
      expect(actif(), isTrue);
      await toucher(tester, find.text('Valider les points'));
      expect(actif(), isFalse);
      AffichageJeu.definirAtoutObligatoire(false);
      await tester.enterText(find.byType(ChampPoints).first, '100');
      await tester.pumpAndSettle();
      expect(actif(), isTrue, reason: 'réglage désactivé');
      AffichageJeu.definirAtoutObligatoire(true);
    }
  });

  for (final (mode, page, titre) in [
    ('jass', const Page_Jass_setup(), 'Molotow'),
    ('mise', const Page_Mise_setup(), 'À cinq, avec un partenaire'),
    ('pomme', const Page_Pomme_setup(), 'Trois pommes, perdu'),
  ]) {
    testWidgets('Variante choisie sous les boutons : $mode', (tester) async {
      addTearDown(
        () => AffichageJeu.definirVariante(mode, Variante.classique),
      );
      await ouvrir(tester, page);
      final liste = find.byType(DropdownButton<Variante>);
      expect(
        tester.getTopLeft(liste).dy,
        greaterThan(tester.getBottomLeft(find.text('Sauvegarder')).dy),
      );
      await toucher(tester, liste);
      await toucher(tester, find.text(titre).last);
      expect(AffichageJeu.variante(mode).titre(tester.element(liste).l10n), titre);
      expect(find.text('À appliquer vous-mêmes'), findsOneWidget);
      await tester.ensureVisible(find.byIcon(Icons.info_outline));
      await toucher(tester, find.byIcon(Icons.info_outline));
      expect(find.byType(AlertDialog), findsOneWidget);
      await toucher(tester, find.text('Fermer'));
      await capture(tester, 'v2_$mode');
      expect(tester.takeException(), isNull);

      final dynamic etat = tester.state(find.byWidget(page));
      final config = etat.donneesConfig('x') as Map<String, dynamic>;
      AffichageJeu.definirVariante(mode, Variante.classique);
      etat.appliquerConfiguration(config);
      await tester.pump(const Duration(seconds: 6)); // message affiché
      await tester.pumpAndSettle();
      expect(AffichageJeu.variante(mode).name, config['variante']);
    });
  }

  testWidgets('La partie garde sa variante', (tester) async {
    AffichageJeu.definirVariante('pomme', Variante.troisPommes);
    addTearDown(
      () => AffichageJeu.definirVariante('pomme', Variante.classique),
    );
    await ouvrir(
      tester,
      Page_Pomme_game(
        nompartie: 'Test',
        objectif: '7',
        joueurs: joueurs(['Anna', 'Bob']),
      ),
    );
    expect(find.text('Trois pommes, perdu'), findsOneWidget);
    await toucher(tester, find.byTooltip('Pique'));
    final brut = (await SharedPreferences.getInstance()).getString(
      'sauvegarde_auto_pomme',
    )!;
    expect(jsonDecode(brut)['variante'], 'troisPommes');
    expect(Variante.depuis('jass', null), Variante.classique);
    expect(Variante.depuis('jass', 'troisPommes'), Variante.classique);
  });

  group('Points doublés', () {
    const page = Page_Jass_game(
      nompartie: 'Test',
      objectif: '1000',
      nomequipe1: '',
      nomequipe2: '',
      joueurequipe1: [],
      joueurequipe2: [],
    );
    setUp(() => AffichageJeu.definirVariante('jass', Variante.piqueDouble));
    tearDown(() {
      AffichageJeu.definirVariante('jass', Variante.classique);
      AffichageJeu.definirDisposition('jass', Disposition.normal);
      AffichageJeu.definirBarres('jass', false);
    });
    Future<Map<String, dynamic>> partie() async => jsonDecode(
      (await SharedPreferences.getInstance()).getString('jass_auto_save')!,
    );
    Future<List<dynamic>> scores() async {
      final p = await partie();
      return [p['scoreEquipe1'], p['scoreEquipe2']];
    }

    Future<void> annoncer(WidgetTester tester) async {
      await toucher(
        tester,
        find.widgetWithText(ElevatedButton, 'Annonces').first,
      );
      await toucher(tester, find.text('Suite'));
      await toucher(tester, find.textContaining('Trois cartes'));
    }

    Future<void> annuler(WidgetTester tester) async {
      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Annuler la dernière action'));
    }

    Future<void> valider(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pumpAndSettle();
      await toucher(tester, find.text('Valider les points'));
    }

    testWidgets('pli, annonce, historique, règles', (tester) async {
      await ouvrir(tester, page);
      // Sans atout : ni annonce ni pli, même si le réglage est désactivé
      await toucher(
        tester,
        find.widgetWithText(ElevatedButton, 'Annonces').first,
      );
      expect(find.text('Suite'), findsNothing);
      await tester.pump(const Duration(seconds: 6)); // message affiché
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pumpAndSettle();
      expect(find.text('Valider les points'), findsNothing);

      await toucher(tester, find.byTooltip('Pique'));
      expect(find.text('Points ×2'), findsOneWidget);
      await annoncer(tester);
      expect(await scores(), [40, 0]);
      await valider(tester);
      expect(await scores(), [240, 114]);
      expect((await partie())['historique'], hasLength(2));
      expect((await partie())['couleurAtout'], isNull);
      await toucher(tester, find.byTooltip('Cœur'));
      expect(find.text('Points ×2'), findsNothing);
      await valider(tester);
      expect(await scores(), [340, 171]);

      await toucher(tester, find.text('Historique'));
      await toucher(tester, find.text('Tour n°1'));
      expect(find.text('Points ×2'), findsOneWidget);
      expect(find.textContaining(': 100 pts   |'), findsOneWidget);
      expect(find.textContaining(': 240 pts'), findsOneWidget);
      await capture(tester, 'v1_historique');
      await tester.tapAt(const Offset(355, 300));
      await tester.pumpAndSettle();

      await annuler(tester);
      await annuler(tester);
      expect(await scores(), [40, 0], reason: 'atout du tour repris');
      await annuler(tester);
      expect(await scores(), [0, 0]);

      await toucher(tester, find.byIcon(Icons.menu));
      await toucher(tester, find.text('Règles et variantes'));
      expect(find.text('Vos règles avant tout !'), findsOneWidget);
      expect(find.text("Calculée par l'app"), findsNWidgets(2));
      await toucher(tester, find.text('Coiffeur'));
      expect(find.textContaining('multiplicateur'), findsOneWidget);
      await capture(tester, 'v1_regles');
      expect(tester.takeException(), isNull);
    });

    testWidgets("changement d'atout", (tester) async {
      await ouvrir(tester, page);
      await toucher(tester, find.byTooltip('Pique'));
      await toucher(tester, find.byTooltip('Cœur')); // rien de noté
      await toucher(tester, find.byTooltip('Pique'));
      expect(find.byType(AlertDialog), findsNothing);
      await annoncer(tester);

      await toucher(tester, find.byTooltip('Cœur'));
      expect(find.text('Tour non terminé'), findsOneWidget);
      await toucher(tester, find.text('Annuler'));
      expect(await scores(), [40, 0]);

      await toucher(tester, find.byTooltip('Cœur'));
      await toucher(tester, find.text('Continuer quand même'));
      expect(await scores(), [20, 0]);
      await toucher(tester, find.byTooltip('Cœur')); // retiré
      await toucher(tester, find.text('Continuer quand même'));
      expect(await scores(), [20, 0]);
      expect((await partie())['couleurAtout'], isNull);
      await toucher(tester, find.byTooltip('Pique'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(await scores(), [40, 0]);

      for (final (couleur, points) in [
        (null, 20),
        ('coeur', 20),
        ('pique', 40),
      ]) {
        await annuler(tester);
        expect((await partie())['couleurAtout'], couleur);
        expect(await scores(), [points, 0]);
      }
      await annuler(tester);
      expect((await partie())['historique'], isEmpty);
    });

    for (final d in Disposition.values) {
      testWidgets('affichage : ${d.name}', (tester) async {
        AffichageJeu.definirDisposition('jass', d);
        AffichageJeu.definirBarres('jass', true);
        await ouvrir(tester, page);
        await toucher(tester, find.byTooltip('Pique'));
        await tester.enterText(find.byType(TextField).last, '50');
        await tester.pumpAndSettle();
        await capture(tester, 'v3_${d.name}');
        expect(find.text('Points ×2'), findsOneWidget);
        await toucher(tester, find.text('Valider les points'));
        await capture(tester, 'v3_${d.name}_barres');
        await toucher(tester, find.byIcon(Icons.info_outline));
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    test('anciennes données et statistiques', () {
      final special = EntreePoint(
        ptsEquipe1: 10,
        ptsEquipe2: 0,
        type: TypeGain.special,
      );
      expect(special.avecDouble(true).ptsEquipe1, 10);
      final lue = PartieEnregistree.fromMap(
        PartieEnregistree(
          mode: 'jass',
          id: '1',
          dateInt: 1,
          objectif: 1000,
          variante: 'miseTrois', // retirée
          historique: const [
            EntreeHistorique(
              ptsEquipe1: 40,
              ptsEquipe2: 0,
              estAnnonce: true,
              description: 'Trois cartes',
              compteDouble: true,
            ),
            EntreeHistorique(
              ptsEquipe1: 514,
              ptsEquipe2: 0,
              estAnnonce: false,
              description: 'Match',
              compteDouble: true,
            ),
          ],
        ).toMap(),
      );
      final stat = lue.statPourEquipe(1);
      expect(
        [stat.pointsPlies, stat.pointsAnnonces, stat.troisCartes],
        [514, 40, 1],
      );
      expect(stat.pointsDe('Match', stat.match, 257), 514);
      expect(stat.pointsDe('Trois cartes', stat.troisCartes, 20), 40);
      expect(lue.plis.single.brut(1), 257);
      expect(Variante.parNom(lue.variante), Variante.classique);
    });
  });

  testWidgets('Comptage : une image par figure', (tester) async {
    for (final allemandes in [false, true]) {
      final images = [
        for (final c in Comptage.jeu) imageCarte(c, allemandes: allemandes),
      ].nonNulls.toList();
      expect(images, hasLength(allemandes ? 16 : 12));
      for (final image in images) {
        await tester.runAsync(() => rootBundle.load(image));
      }
      AffichageJeu.definirCartesAllemandes(allemandes);
      await ouvrir(
        tester,
        Page_Comptage(
          comptage: Comptage()
            ..basculer((
              couleur: CouleurCarte.coeur,
              valeur: ValeurCarte.roi,
            ), 'a')
            ..basculer((
              couleur: CouleurCarte.coeur,
              valeur: ValeurCarte.dix,
            ), 'b'),
          participants: const [(cle: 'a', nom: 'Un'), (cle: 'b', nom: 'Deux')],
          atout: CouleurCarte.coeur,
          onAtout: (_) async => true,
        ),
      );
      // Décodage réel des images avant la capture
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNWidgets(images.length));
      await capture(tester, 'i_$allemandes');
    }
    AffichageJeu.definirCartesAllemandes(false);
  });

  testWidgets('Comptage : taille des cartes', (tester) async {
    addTearDown(() => AffichageJeu.definirTailleCartes(TailleCartes.ecran));
    for (final nb in [2, 4, 6]) {
      final hauteurs = <TailleCartes, double>{};
      for (final taille in TailleCartes.values) {
        AffichageJeu.definirTailleCartes(taille);
        await ouvrir(
          tester,
          Page_Comptage(
            comptage: Comptage(),
            participants: [
              for (var i = 0; i < nb; i++) (cle: '$i', nom: 'Joueur $i'),
            ],
            atout: CouleurCarte.coeur,
            onAtout: (_) async => true,
          ),
        );
        await tester.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final image = find.byType(Image).first;
        hauteurs[taille] = tester
            .getSize(
              find.ancestor(of: image, matching: find.byType(InkWell)).first,
            )
            .height;
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable).last)
            .position;
        if (taille == TailleCartes.ecran && nb <= 4) {
          expect(position.maxScrollExtent, 0, reason: 'tout est visible');
        }
        await capture(tester, 'j_${nb}_${taille.name}');
      }
      expect(hauteurs[TailleCartes.petite], 48);
      expect(hauteurs[TailleCartes.moyenne], 64);
      expect(hauteurs[TailleCartes.ecran], greaterThanOrEqualTo(64));
    }
  });

  Finder carte(CouleurCarte couleur, String lettre) => find.descendant(
    of: find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          (w.properties.label ?? '').endsWith(' $lettre') &&
          (w.properties.label ?? '').startsWith(switch (couleur) {
            CouleurCarte.coeur => 'Cœur',
            CouleurCarte.carreau => 'Carreau',
            CouleurCarte.pique => 'Pique',
            CouleurCarte.trefle => 'Trèfle',
          }),
    ),
    matching: find.byType(InkWell),
  );

  testWidgets('Jass : comptage avancé repris dans la saisie', (tester) async {
    await ouvrir(
      tester,
      Page_Jass_game(
        nompartie: 'Test',
        objectif: '1000',
        nomequipe1: 'Les Montagnards',
        nomequipe2: '',
        joueurequipe1: joueurs(['Anna', 'Bob']),
        joueurequipe2: joueurs(['Carl', 'Dora']),
      ),
    );
    await capture(tester, 'h0_jass');
    await toucher(tester, find.byIcon(Icons.calculate));
    expect(find.text('Atout non sélectionné'), findsOneWidget);
    expect(find.text('Tout'), findsNWidgets(2));
    await capture(tester, 'h0_sans_atout');
    expect(find.text('Reste'), findsNothing);
    await toucher(
      tester,
      find
          .descendant(
            of: find.byType(ChoixCouleur),
            matching: find.byType(SymboleCouleur),
          )
          .at(CouleurCarte.coeur.index),
    );
    for (final l in ['V', '9', 'A']) {
      await toucher(tester, carte(CouleurCarte.coeur, l));
    }
    expect(find.text('45 pts'), findsOneWidget);
    expect(find.text('Tout'), findsNothing);
    expect(find.text('Reste'), findsNWidgets(2));
    // 3 cartes à 4 joueurs : validation bloquée
    expect(
      find.text('Nombre de cartes impossible pour Les Montagnards'),
      findsOneWidget,
    );
    await capture(tester, 'h1_encours');
    await toucher(tester, find.text('Utiliser ces points'));
    expect(find.byType(Page_Comptage), findsOneWidget);
    await toucher(tester, carte(CouleurCarte.coeur, '6'));
    expect(find.textContaining('impossible'), findsNothing);
    // Fermer puis rouvrir ne perd rien
    await toucher(tester, find.byIcon(Icons.arrow_back_ios_new));
    await toucher(tester, find.byIcon(Icons.calculate));
    expect(find.text('45 pts'), findsOneWidget);
    await toucher(tester, find.text('Reste').last);
    await toucher(tester, find.text('Dernier pli +5').first);
    await capture(tester, 'h2_complet');
    await toucher(tester, find.text('Utiliser ces points'));
    expect(find.byType(Page_Comptage), findsNothing);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('107'), findsOneWidget);
    await toucher(tester, find.text('Valider les points'));
    final prefs = await SharedPreferences.getInstance();
    final pli =
        (jsonDecode(prefs.getString('jass_auto_save')!)['historique'] as List)
            .single;
    expect(pli['couleurAtout'], 'coeur');
    expect(pli['ptsEquipe1'], 50);

    // Match
    await toucher(tester, find.byIcon(Icons.calculate));
    expect(find.text('36 cartes'), findsNothing); // comptage remis à zéro
    await toucher(
      tester,
      find
          .descendant(
            of: find.byType(ChoixCouleur),
            matching: find.byType(SymboleCouleur),
          )
          .first,
    );
    await toucher(tester, find.text('Tout').first);
    expect(find.text('Match'), findsOneWidget);
    await capture(tester, 'h3_match');
    await toucher(tester, find.text('Utiliser ces points'));
    await toucher(tester, find.text('Valider les points'));
    final match =
        (jsonDecode(prefs.getString('jass_auto_save')!)['historique'] as List)
            .last;
    expect(match['description'], 'Match');
  });

  test('Comptage : point et pommes', () {
    const atout = CouleurCarte.coeur;
    final c = Comptage();
    // Anna : les cœurs (62) ; Bob : les piques et l'as de trèfle ; Carl : reste
    for (final v in ValeurCarte.values) {
      c.basculer((couleur: atout, valeur: v), 'a');
      c.basculer((couleur: CouleurCarte.pique, valeur: v), 'b');
    }
    c
      ..donnerReste('c')
      ..basculerDernierPli('b');
    expect(c.points('a', atout), 62);
    expect(c.points('b', atout), 35);
    expect(c.points('c', atout), 60);
    expect(c.meilleurs(['a', 'b', 'c', 'd'], atout), ['a']);
    expect(c.aPomme('b', atout), isFalse);
    expect(c.aPomme('d', atout), isTrue); // aucune carte
    c.effacer();
    // 21 points pile : pas de pomme ; 20 : une pomme
    c
      ..basculer((couleur: atout, valeur: ValeurCarte.as_), 'a')
      ..basculer((couleur: atout, valeur: ValeurCarte.dix), 'a')
      ..basculer((couleur: atout, valeur: ValeurCarte.valet), 'b');
    expect(c.aPomme('a', atout), isFalse);
    expect(c.aPomme('b', atout), isTrue);
  });

  testWidgets('Pomme : comptage et historique', (tester) async {
    await ouvrir(
      tester,
      Page_Pomme_game(
        nompartie: '',
        objectif: '2',
        joueurs: joueurs(['Anna', 'Bob', 'Carl', 'Dora']),
        suiviBlind: true,
        blind: 'invite_Anna',
      ),
    );
    CarteJoueurPomme joueur(String nom) => tester
        .widgetList<CarteJoueurPomme>(find.byType(CarteJoueurPomme))
        .firstWhere((c) => c.nom == nom);
    String? blind() => tester
        .widgetList<CarteJoueurPomme>(find.byType(CarteJoueurPomme))
        .where((c) => c.blind)
        .firstOrNull
        ?.nom;

    // Anna : le buur (20) et trois cartes sans valeur ; Bob : le reste ; Carl et Dora : rien
    Future<void> compter() async {
      // Après une annulation, la couleur du tour est déjà remise
      if (tester.widget<ChoixCouleur>(find.byType(ChoixCouleur)).choisie ==
          null) {
        await toucher(
          tester,
          find
              .descendant(
                of: find.byType(ChoixCouleur),
                matching: find.byType(SymboleCouleur),
              )
              .first,
        );
      }
      await toucher(tester, find.byIcon(Icons.calculate));
      for (final l in ['V', '6', '7', '8']) {
        await toucher(tester, carte(CouleurCarte.pique, l));
      }
      await toucher(tester, find.text('Reste').at(1));
      await toucher(tester, find.text('Dernier pli +5').at(1));
    }

    await compter();
    expect(find.text('+1 Point'), findsOneWidget);
    expect(find.text('+1 \uFFFC'), findsNWidgets(3));
    await capture(tester, 'h4_pomme');
    await toucher(tester, find.text('Utiliser ces points'));
    expect(joueur('Bob').points, 1);
    expect(joueur('Bob').pommes, 0);
    for (final nom in ['Anna', 'Carl', 'Dora']) {
      expect(joueur(nom).pommes, 1, reason: nom);
      expect(joueur(nom).points, 0, reason: nom);
    }
    expect(blind(), 'Bob'); // le tour est terminé
    await capture(tester, 'h5_partie');

    await toucher(tester, find.text('Historique'));
    expect(find.textContaining('Cartes: Anna 20, Bob 137'), findsOneWidget);
    await toucher(tester, find.text('Tour n°1'));
    await capture(tester, 'h6_historique');
    await tester.tapAt(const Offset(355, 300));
    await tester.pumpAndSettle();

    // Une seule annulation retire tout le comptage
    await toucher(tester, find.byIcon(Icons.menu));
    await toucher(tester, find.text('Annuler la dernière action'));
    for (final nom in ['Anna', 'Bob', 'Carl', 'Dora']) {
      expect(joueur(nom).points + joueur(nom).pommes, 0, reason: nom);
    }
    expect(blind(), 'Anna');

    // Deux tours gagnés : Bob atteint l'objectif, puis on annule la victoire
    await compter();
    await toucher(tester, find.text('Utiliser ces points'));
    await compter();
    await toucher(tester, find.text('Utiliser ces points'));
    expect(find.text('Fin de la partie !'), findsOneWidget);
    await toucher(tester, find.text('Annuler la dernière action'));
    expect(joueur('Bob').points, 1);
    expect(joueur('Dora').pommes, 1);
    expect(joueur('Bob').bloque, isFalse);
  });

  testWidgets('Pomme : égalité au comptage', (tester) async {
    await ouvrir(
      tester,
      Page_Pomme_game(
        nompartie: '',
        objectif: '7',
        joueurs: joueurs(['Anna', 'Bob', 'Carl']),
      ),
    );
    await toucher(
      tester,
      find
          .descendant(
            of: find.byType(ChoixCouleur),
            matching: find.byType(SymboleCouleur),
          )
          .at(CouleurCarte.coeur.index),
    );
    await toucher(tester, find.byIcon(Icons.calculate));
    // Cœurs (62) + valet de pique (2) = 64 ; deux couleurs (60) + 4 = 64
    for (final l in ['6', '7', '8', '9', '10', 'V', 'D', 'R', 'A']) {
      await toucher(tester, carte(CouleurCarte.coeur, l));
    }
    // Et des cartes sans valeur : 12 chacun, soit 4 plis à 3 joueurs
    for (final l in ['V', '6', '7']) {
      await toucher(tester, carte(CouleurCarte.pique, l));
    }
    await toucher(tester, find.text('Bob').last);
    for (final c in [CouleurCarte.trefle, CouleurCarte.carreau]) {
      for (final l in ['10', 'V', 'D', 'R', 'A']) {
        await toucher(tester, carte(c, l));
      }
    }
    await toucher(tester, carte(CouleurCarte.pique, 'R'));
    await toucher(tester, carte(CouleurCarte.pique, '8'));
    await toucher(tester, find.text('Reste').at(2));
    await toucher(tester, find.text('Dernier pli +5').at(2));
    expect(find.text('64 pts'), findsNWidgets(2));
    await toucher(tester, find.text('Utiliser ces points'));
    expect(find.text('Égalité : qui gagne le point ?'), findsOneWidget);
    await capture(tester, 'h7_egalite');
    await toucher(tester, find.widgetWithText(SimpleDialogOption, 'Bob'));
    final cartes = tester
        .widgetList<CarteJoueurPomme>(find.byType(CarteJoueurPomme))
        .toList();
    expect([for (final c in cartes) c.points], [0, 1, 0]);
    expect([for (final c in cartes) c.pommes], [0, 0, 0]);
  });
}
