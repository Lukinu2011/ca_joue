/// ============================================================================
/// pins_test.dart — Calcul et affichage des pins des joueurs.
///
/// Contenu principal :
///  - catalogue : identifiants uniques, paliers croissants.
///  - calcul : chaque pin compte ce qu'il annonce ; rien pour les invités.
///  - suppression, réglage désactivé, pins choisis, nouveaux pins.
///  - écrans : page des pins et parties avec des pins, sans débordement.
///  - CAPTURES=/dossier : enregistre aussi des images.
/// ============================================================================
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:ca_joue/calcul_pins.dart';
import 'package:ca_joue/compte_joueur.dart';
import 'package:ca_joue/gestionnaire_comptes.dart';
import 'package:ca_joue/l10n/l10n_ext.dart';
import 'package:ca_joue/main.dart';
import 'package:ca_joue/models/action_pomme.dart';
import 'package:ca_joue/models/affichage_jeu.dart';
import 'package:ca_joue/models/annonces.dart';
import 'package:ca_joue/models/chronometre.dart';
import 'package:ca_joue/models/couleur_carte.dart';
import 'package:ca_joue/models/lieu.dart';
import 'package:ca_joue/models/pins.dart';
import 'package:ca_joue/models/rams.dart';
import 'package:ca_joue/models/textes_pins.dart';
import 'package:ca_joue/pages/Page_Pins.dart';
import 'package:ca_joue/pages/Page_compte.dart';
import 'package:ca_joue/pages/jass/Page_Jass_game.dart';
import 'package:ca_joue/pages/pomme/Page_Pomme_game.dart';
import 'package:ca_joue/pages/rams/Page_Rams_game.dart';
import 'package:ca_joue/partie_enregistree.dart';
import 'package:ca_joue/partie_stat.dart';
import 'package:ca_joue/widgets/jeu_equipes/table_joueurs.dart';
import 'package:ca_joue/widgets/joueurs.dart';
import 'package:ca_joue/widgets/medaille_pin.dart';
import 'package:ca_joue/widgets/pins_joueur.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adaptation_ecran_test.dart' show chargerPolices, ecrans;

int _numero = 0;

JoueurPartie j(String id) => JoueurPartie(id: id, nom: id.toUpperCase());
List<JoueurPartie> equipe(String ids) => [for (final i in ids.split('')) j(i)];

EntreeHistorique pli(
  double p1,
  double p2, {
  String? par,
  int? eq,
  CouleurCarte? couleur,
}) => EntreeHistorique(
  ptsEquipe1: p1,
  ptsEquipe2: p2,
  estAnnonce: false,
  description: p1 == 257 || p2 == 257 ? Annonces.match : null,
  atoutPar: par,
  atoutEquipe: eq,
  couleurAtout: couleur,
);

EntreeHistorique annonce(int eq, String cle) {
  final v = cle == Annonces.stock ? 20.0 : Annonces.valeurs[cle]!;
  return EntreeHistorique(
    ptsEquipe1: eq == 1 ? v : 0,
    ptsEquipe2: eq == 2 ? v : 0,
    estAnnonce: true,
    description: cle,
  );
}

PartieEnregistree partie(
  String mode,
  String e1,
  String e2,
  List<EntreeHistorique> historique, {
  DateTime? date,
  int objectif = 1000,
  int objectif2 = 0,
  int objectifBase = 1000,
  bool manuelle = false,
  String variante = 'classique',
}) => PartieEnregistree(
  mode: mode,
  id: '${_numero++}',
  dateInt: (date ?? DateTime(2026, 3, 1 + _numero % 28, 14))
      .millisecondsSinceEpoch,
  objectif: objectif,
  objectif2: objectif2,
  objectifBase: objectifBase,
  finManuelle: manuelle,
  variante: variante,
  equipe1: equipe(e1),
  equipe2: equipe(e2),
  historique: historique,
);

/// [scores] : id → (points, pommes), dans l'ordre du classement.
PartieEnregistree pomme(Map<String, (int, int)> scores, {int objectif = 7}) =>
    PartieEnregistree(
      mode: 'pomme',
      id: '${_numero++}',
      dateInt: DateTime(2026, 4, 2, 15).millisecondsSinceEpoch,
      objectif: objectif,
      joueursPomme: [
        for (final (i, e) in scores.entries.indexed)
          JoueurPommePartie(
            id: e.key,
            points: e.value.$1,
            pommes: e.value.$2,
            place: i + 1,
          ),
      ],
    );

PartieEnregistree rams(String ids, List<TourRams> tours) => PartieEnregistree(
  mode: 'rams',
  id: '${_numero++}',
  dateInt: DateTime(2026, 5, 2, 15).millisecondsSinceEpoch,
  objectif: 21,
  joueursRams: equipe(ids),
  toursRams: tours,
);

Future<void> jouer(List<PartieEnregistree> parties) async {
  for (final p in parties) {
    await GestionComptes.enregistrerPartie(p);
  }
}

int v(String id, String pin) => CalculPins.valeurs(id)[pin] ?? 0;

Future<void> vider() async {
  for (final b in ['comptes_box', 'parties_box', 'settings_box']) {
    await Hive.box(b).clear();
  }
  GestionComptes.revisionParties++;
  CalculPins.prendreNouveaux();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized()
        .defaultBinaryMessenger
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

  group('Catalogue', () {
    test('Identifiants uniques et paliers croissants', () {
      expect(pinsDisponibles.length, 187);
      expect({for (final p in pinsDisponibles) p.id}.length, 187);
      for (final p in pinsDisponibles) {
        expect(p.paliers.length, anyOf(1, 8), reason: p.id);
        expect(p.rarete != null, p.sansNiveau, reason: p.id);
        // Sinon l'icône est un simple contour, ou absente des captures
        expect(
          p.icone?.data.fontFamily ?? 'FontAwesomeSolid',
          'FontAwesomeSolid',
          reason: p.id,
        );
        for (var i = 1; i < p.paliers.length; i++) {
          expect(p.paliers[i], greaterThan(p.paliers[i - 1]), reason: p.id);
        }
        expect(
          [p.icone, p.texte, p.couleur].nonNulls.length,
          1,
          reason: p.id,
        );
      }
    });

    test('Raretés : aucune clé en trop', () {
      expect(raretesPins.keys.toSet(), {
        for (final p in pinsDisponibles)
          if (p.sansNiveau) p.cle,
      });
    });

    test('Niveau et prochain palier', () {
      final p = pinsDisponibles.firstWhere((p) => p.id == 'vainqueur');
      expect(p.niveau(0), isNull);
      expect(p.niveau(1), NiveauPin.bois);
      expect(p.niveau(14), NiveauPin.alu);
      expect(p.niveau(600), NiveauPin.diamant);
      expect(p.prochainPalier(14), 15);
      expect(p.prochainPalier(600), isNull);
    });

    test('Textes traduits, aussi pour les patates', () async {
      for (final langue in AppLocalizations.supportedLocales) {
        final l = await AppLocalizations.delegate.load(langue);
        for (final skin in SkinPomme.values) {
          await AffichageJeu.definirSkinPomme(skin);
          for (final p in pinsDisponibles) {
            expect(nomPin(l, p), isNot(p.cle), reason: '$langue ${p.id}');
            expect(aidePin(l, p), isNotEmpty, reason: '$langue ${p.id}');
          }
        }
      }
      await AffichageJeu.definirSkinPomme(SkinPomme.pomme);
    });
  });

  group('Calcul', () {
    setUp(vider);

    test('Jass : points, annonces, matchs et atout', () async {
      await jouer([
        partie('jass', 'ab', 'cd', [
          annonce(1, Annonces.troisCartes),
          pli(100, 57, par: 'a', eq: 1, couleur: CouleurCarte.pique),
          annonce(1, Annonces.centRois),
          annonce(2, Annonces.stock),
          pli(257, 0, par: 'c', eq: 2, couleur: CouleurCarte.coeur),
          pli(257, 0, par: 'a', eq: 1, couleur: CouleurCarte.trefle),
        ]),
      ]);
      expect(v('a', 'jass_roijass'), 1);
      expect(v('c', 'jass_roijass'), 0);
      expect(v('a', 'jass_ramasseur'), 614);
      expect(v('a', 'jass_grandegueule'), 120);
      expect(v('a', 'jass_moulin'), 734);
      expect(v('a', 'jass_match'), 2);
      expect(v('a', 'jass_arebours'), 1);
      expect(v('b', 'jass_arebours'), 1);
      expect(v('c', 'jass_arebours'), 0);
      expect(v('a', 'jass_carre'), 1);
      expect(v('a', 'jass_bellesuite'), 1);
      expect(v('c', 'jass_stock'), 1);
      expect(v('a', 'jass_maitreatout'), 2);
      expect(v('b', 'jass_maitreatout'), 0);
      expect(v('a', 'jass_arcenciel'), 2);
      expect(v('a', 'jass_ecrasant'), 1);
      expect(v('a', 'jass_beauparleur'), 16);
      expect(v('c', 'jass_beauparleur'), 25);
      // Rien pour la Mise
      expect(v('a', 'mise_match'), 0);
    });

    test('Jackpot, Super Jackpot et Collection', () async {
      await jouer([
        partie('jass', 'a', 'b', [
          annonce(1, Annonces.deuxCentsBuurs),
          pli(100, 57),
          annonce(1, Annonces.centCinquanteNells),
          pli(100, 57),
        ]),
      ]);
      expect(v('a', 'jass_jackpot'), 1);
      expect(v('a', 'superjackpot'), 0);
      expect(v('a', 'jass_collection'), 2);
      await jouer([
        partie('jass', 'a', 'b', [
          annonce(1, Annonces.deuxCentsBuurs),
          annonce(1, Annonces.centCinquanteNells),
          annonce(1, Annonces.centAs),
          pli(100, 57),
        ]),
      ]);
      expect(v('a', 'jass_jackpot'), 2);
      expect(v('a', 'superjackpot'), 1);
      expect(v('b', 'superjackpot'), 0);
      expect(v('a', 'jass_buurs'), 2);
      expect(v('a', 'jass_nells'), 2);
      expect(v('a', 'jass_carre'), 1);
      expect(v('a', 'jass_collection'), 3);
    });

    test('Sans un mot et Beau parleur : pas si arrêtée à la main', () async {
      final sans = [pli(157, 0), pli(100, 57)];
      await jouer([partie('jass', 'a', 'b', sans, manuelle: true)]);
      expect(v('a', 'jass_sansunmot'), 0);
      await jouer([
        partie('jass', 'a', 'b', sans),
        partie('jass', 'a', 'b', [
          annonce(1, Annonces.cent),
        ], manuelle: true),
      ]);
      expect(v('a', 'jass_sansunmot'), 1);
      expect(v('a', 'jass_beauparleur'), 0);
    });

    test('Remontada et Photo-finish', () async {
      await jouer([
        partie('jass', 'a', 'b', [
          pli(0, 157),
          pli(0, 157),
          pli(157, 0),
          pli(157, 0),
          pli(81, 76),
        ]),
      ]);
      expect(v('a', 'jass_remontada'), 1);
      expect(v('a', 'photofinish'), 1);
      expect(v('b', 'photofinish'), 0);
    });

    test('Mise : objectifs et tailles des équipes', () async {
      // Trois contre un : l'équipe nombreuse mise 1200, l'autre 500
      await jouer([
        partie(
          'mise',
          'abc',
          'd',
          [pli(1300, 200)],
          objectif: 1200,
          objectif2: 500,
        ),
      ]);
      expect(v('a', 'mise_paroletenue'), 1);
      expect(v('a', 'mise_grossemise'), 1);
      expect(v('a', 'mise_goliath'), 1);
      expect(v('a', 'mise_surenchere'), 1);
      expect(v('a', 'mise_seulcontretous'), 0);
      expect(v('a', 'jass_roijass'), 0);
      // Objectif de base déjà à 1200 : pas de surenchère
      await jouer([
        partie(
          'mise',
          'abc',
          'd',
          [pli(1300, 200)],
          objectif: 1200,
          objectif2: 900,
          objectifBase: 1200,
        ),
        partie(
          'mise',
          'abc',
          'd',
          [pli(500, 700)],
          objectif: 1000,
          objectif2: 600,
        ),
      ]);
      expect(v('a', 'mise_surenchere'), 1);
      expect(v('a', 'mise_goliath'), 1);
      expect(v('d', 'mise_seulcontretous'), 1);
      expect(v('d', 'mise_grossemise'), 0);
    });

    test('Objectif de base : relu, et absent quand il vaut 1000', () {
      final p = partie('mise', 'a', 'b', [], objectifBase: 1500);
      expect(PartieEnregistree.fromMap(p.toMap()).objectifBase, 1500);
      final normale = partie('mise', 'a', 'b', []);
      expect(normale.toMap().containsKey('objectifBase'), isFalse);
      expect(PartieEnregistree.fromMap(normale.toMap()).objectifBase, 1000);
    });

    test('Meilleur duo et En feu : séries', () async {
      final gagne = [pli(157, 0)], perd = [pli(0, 157)];
      DateTime d(int jour) => DateTime(2026, 6, jour, 12);
      await jouer([
        partie('jass', 'ab', 'cd', gagne, date: d(1)),
        partie('jass', 'ac', 'bd', gagne, date: d(2)),
        partie('jass', 'ab', 'cd', gagne, date: d(3)),
        partie('jass', 'ab', 'cd', perd, date: d(4)),
        partie('jass', 'ab', 'cd', gagne, date: d(5)),
      ]);
      expect(v('a', 'jass_duo'), 2); // avec b, la partie avec c à part
      expect(v('a', 'enfeu'), 3);
      expect(v('a', 'compagnie'), 3);
      expect(v('a', 'fidele'), 5);
    });

    test('Pomme', () async {
      await jouer([
        pomme({'a': (7, 0), 'b': (2, 6), 'c': (1, 8)}),
        pomme({'a': (9, 2), 'b': (4, 0)}),
      ]);
      expect(v('a', 'roiverger'), 2);
      expect(v('a', 'croqueur'), 16);
      expect(v('a', 'cueilleur'), 2);
      expect(v('a', 'sanspepin'), 1);
      expect(v('a', 'seulverger'), 1);
      expect(v('b', 'compote'), 1);
      expect(v('b', 'danslespommes'), 0); // −4
      expect(v('c', 'danslespommes'), 1); // −7
    });

    test("Ram's", () async {
      await jouer([
        rams('ab', const [
          TourRams([5, 0], blind: 0),
          TourRams([5, 0], blind: 1),
          TourRams([5, null]),
          TourRams([3, 2]),
        ]),
      ]);
      expect(v('a', 'roirams'), 1);
      expect(v('a', 'chasseur'), 18);
      expect(v('a', 'oiseleur'), 3);
      expect(v('a', 'oiseauaveugle'), 1);
      expect(v('a', 'voliere'), 3);
      expect(v('a', 'temeraire'), 1);
      expect(v('b', 'prudent'), 1);
      expect(v('b', 'souszero'), 1);
    });

    test('Généraux et dates', () async {
      final h = [pli(157, 0)];
      await jouer([
        for (var i = 0; i < 5; i++)
          partie('jass', 'a', 'b', h, date: DateTime(2026, 1, 1, 10 + i)),
        partie('mise', 'a', 'b', h, date: DateTime(2026, 8, 1, 2)),
        for (final variante in ['obenabe', 'slalom'])
          partie('jass', 'a', 'b', h, variante: variante),
        pomme({'a': (7, 0), 'b': (0, 0)}),
        rams('ab', const [TourRams([5, 0])]),
      ]);
      expect(v('a', 'habitue'), 10);
      expect(v('a', 'vainqueur'), 10);
      expect(v('a', 'marathon'), 5);
      expect(v('a', 'bonneannee'), 5);
      expect(v('a', 'premieraout'), 1);
      expect(v('a', 'noctambule'), 1);
      expect(v('a', 'explorateur'), 2);
      expect(v('a', 'toucheatout'), 1);
      expect(v('a', 'grandchelem'), 4);
      expect(v('b', 'grandchelem'), 0);
      expect(v('b', 'bienvenue'), 10);
    });

    test('Nouveaux pins : généraux, séries et dates', () async {
      final gagne = [pli(157, 0)], perd = [pli(0, 157)];
      PartieEnregistree p(List<EntreeHistorique> h, DateTime d) =>
          partie('jass', 'a', 'b', h, date: d);
      await jouer([
        p(perd, DateTime(2026, 1, 3, 6)), // samedi
        p(perd, DateTime(2026, 1, 5, 12)),
        p(perd, DateTime(2026, 1, 6, 12)),
        p(gagne, DateTime(2026, 1, 7, 12)),
        p(gagne, DateTime(2026, 7, 7, 12)),
        p(gagne, DateTime(2026, 7, 7, 13)),
        p(gagne, DateTime(2026, 12, 24, 13)),
        p(gagne, DateTime(2028, 2, 29, 13)),
      ]);
      expect(v('a', 'portemalheur'), 3);
      expect(v('a', 'venttourne'), 1);
      expect(v('a', 'levetot'), 1);
      expect(v('a', 'weekend'), 1);
      expect(v('a', 'leretour'), 2);
      expect(v('a', 'tournoi'), 2);
      expect(v('a', 'souslesapin'), 1);
      expect(v('a', 'bissextile'), 1);
      expect(v('a', 'touteannee'), 4);
      expect(v('a', 'quatresaisons'), 2); // hiver et été
      expect(v('a', 'ancien'), 25);
      expect(v('a', 'betenoire'), 5);
      expect(v('b', 'betenoire'), 3);
    });

    test('Revanches : comparées à la partie juste avant', () async {
      PartieEnregistree p(String id, String? de, bool aGagne) =>
          PartieEnregistree(
            mode: 'jass',
            id: id,
            dateInt: DateTime(2026, 3, 1, 10 + id.length).millisecondsSinceEpoch,
            objectif: 1000,
            revancheDe: de,
            equipe1: equipe('a'),
            equipe2: equipe('b'),
            historique: [aGagne ? pli(157, 0) : pli(0, 157)],
          );
      await jouer([
        p('x', null, true),
        p('xx', 'x', true),
        p('xxx', 'xx', false),
        p('xxxx', 'xxx', true),
        p('xxxxx', 'supprimee', true),
      ]);
      void verifier() {
        expect(v('a', 'championtitre'), 1);
        expect(v('a', 'heurerevanche'), 1);
        expect(v('b', 'heurerevanche'), 1);
        expect(v('b', 'championtitre'), 0);
      }

      verifier(); // ajoutées une à une
      GestionComptes.revisionParties++;
      verifier(); // tout recalculé
    });

    test('Partie express et Nuit blanche', () async {
      PartieEnregistree p(int minutes, {int objectif = 1000, bool m = false}) =>
          PartieEnregistree(
            mode: 'jass',
            id: '${_numero++}',
            dateInt: DateTime(2026, 3, 1, 12).millisecondsSinceEpoch,
            objectif: objectif,
            finManuelle: m,
            chrono: Chronometre.fromJson([1000, minutes * 60]),
            equipe1: equipe('a'),
            equipe2: equipe('b'),
            historique: [pli(157, 0)],
          );
      await jouer([p(5, objectif: 500), p(5, m: true), p(11)]);
      expect(v('a', 'partieexpress'), 0);
      await jouer([p(9), p(180), p(181)]);
      expect(v('a', 'partieexpress'), 1);
      expect(v('a', 'nuitblanche'), 1);
    });

    test('Nouveaux pins du Jass', () async {
      const pique = CouleurCarte.pique;
      await jouer([
        partie('jass', 'abe', 'cdf', [
          annonce(1, Annonces.centRois),
          annonce(1, Annonces.centDames),
          annonce(1, Annonces.centAs),
          pli(257, 0, par: 'a', eq: 1, couleur: pique),
          pli(257, 0, par: 'b', eq: 1, couleur: pique),
          pli(100, 57, par: 'a', eq: 1, couleur: pique),
          pli(57, 100, par: 'a', eq: 1, couleur: pique),
          pli(257, 0, par: 'a', eq: 1, couleur: pique),
          pli(100, 57, par: 'c', eq: 2, couleur: CouleurCarte.coeur),
        ], variante: 'piqueDouble'),
      ]);
      expect(v('a', 'jass_marathonien'), 6);
      expect(v('a', 'jass_toutpuissant'), 3);
      expect(v('a', 'jass_coupdouble'), 1);
      expect(v('a', 'jass_tourdefolie'), 557);
      expect(v('a', 'jass_atoutpique'), 5);
      expect(v('c', 'jass_atoutcoeur'), 1);
      expect(v('a', 'jass_mainsure'), 3);
      expect(v('b', 'jass_fidelecouleur'), 5);
      expect(v('a', 'jass_quatreas'), 1);
      expect(v('a', 'jass_courroyale'), 1);
      expect(v('a', 'jass_pluieannonces'), 50);
      expect(v('a', 'jass_doublepique'), 1);
      expect(v('a', 'jass_trio'), 1);
      expect(v('a', 'jass_maitrevariantes'), 1);
      expect(v('a', 'grandetablee'), 1);
      expect(v('c', 'bredouille'), 3);
      expect(v('c', 'zeropointe'), 1);
      final pluie = pinsDisponibles.firstWhere(
        (p) => p.id == 'jass_pluieannonces',
      );
      expect(
        [50, 75, 100, 125, 250].map(pluie.texteValeur),
        ['0,5', '0,75', '1', '1,25', '2,5'],
      );
    });

    test('Coude à coude', () async {
      final tours = [pli(100, 57), pli(0, 157)];
      await jouer([
        partie('jass', 'a', 'b', [
          pli(100, 57),
          for (var i = 0; i < 2; i++) ...[pli(0, 157), pli(157, 0)],
          pli(0, 157),
          pli(157, 0),
        ]),
        partie('jass', 'a', 'b', tours),
      ]);
      expect(v('a', 'jass_coudeacoude'), 1);
      expect(v('b', 'jass_coudeacoude'), 0);
    });

    test('Nouveaux pins de la Mise', () async {
      await jouer([
        partie('mise', 'abc', 'd', [
          pli(900, 700),
        ], objectif: 1300, objectif2: 650),
      ]);
      expect(v('d', 'mise_gratuit'), 1);
      expect(v('d', 'mise_ambition'), 650);
      expect(v('a', 'tropgourmand'), 1);
      expect(v('d', 'tropgourmand'), 0);
    });

    test('Nouveaux pins de la Pomme', () async {
      const point = TypeActionPomme.point;
      const mauvais = TypeActionPomme.pomme;
      await jouer([
        PartieEnregistree(
          mode: 'pomme',
          id: 'deroule',
          dateInt: DateTime(2026, 4, 2, 15).millisecondsSinceEpoch,
          objectif: 3,
          variante: 'pommeDeux',
          joueursPomme: [
            for (final (i, (pts, pommes)) in [
              (6, 3),
              (1, 0),
              (2, 2),
              (0, 0),
            ].indexed)
              JoueurPommePartie(
                id: 'abcd'[i],
                points: pts,
                pommes: pommes,
                place: i + 1,
              ),
          ],
          actionsPomme: const [
            ActionPomme(type: mauvais, joueur: 0),
            ActionPomme(type: TypeActionPomme.tour, blinds: [0]),
            ActionPomme(type: point, joueur: 0),
            ActionPomme(type: TypeActionPomme.tour, blinds: [0, 1]),
            ActionPomme(type: point, joueur: 0),
            ActionPomme(type: point, joueur: 0),
            ActionPomme(type: point, joueur: 1),
          ],
        ),
      ]);
      expect(v('a', 'malgretout'), 1);
      expect(v('a', 'podium'), 1);
      expect(v('d', 'podium'), 0);
      expect(v('d', 'dernierclasse'), 1);
      expect(v('c', 'casedepart'), 1);
      expect(v('a', 'vergersauvage'), 1);
      expect(v('a', 'croquelavie'), 3);
      expect(v('a', 'remonteeverger'), 1);
      expect(v('a', 'aveuglebon'), 1);
      expect(v('b', 'aveuglebon'), 0);
    });

    test("Nouveaux pins du Ram's", () async {
      await jouer([
        rams('abc', const [
          TourRams([5, 0, null], plot: 0, blind: 1),
          TourRams([5, 0, null], plot: 1, blind: 1),
          TourRams([5, 0, null], plot: 0, blind: 1),
          TourRams([5, 0, null], blind: 1),
          TourRams([1, 4, null]),
        ]),
      ]);
      expect(v('a', 'sansfaute'), 1);
      expect(v('a', 'tetebrulee'), 1);
      expect(v('a', 'justecompte'), 1);
      expect(v('a', 'donneurchanceux'), 10);
      expect(v('b', 'panierperce'), 4);
      expect(v('b', 'blindratee'), 1);
      expect(v('c', 'poulemouillee'), 5);
    });

    test('Chibre, annonceur et dernier pli', () async {
      EntreeHistorique tour(
        double p1,
        double p2, {
        String par = 'b',
        List<String> chibres = const ['a'],
        int? dernier,
      }) => EntreeHistorique(
        ptsEquipe1: p1,
        ptsEquipe2: p2,
        estAnnonce: false,
        description: p1 == 257 ? Annonces.match : null,
        atoutPar: par,
        atoutEquipe: 1,
        chibres: chibres,
        dernierPli: dernier,
      );
      await jouer([
        partie('mise', 'abe', 'cd', [
          const EntreeHistorique(
            ptsEquipe1: 200,
            ptsEquipe2: 0,
            estAnnonce: true,
            description: Annonces.deuxCentsBuurs,
            annoncePar: 'a',
          ),
          tour(100, 57, dernier: 1),
          tour(30, 127),
          tour(257, 0, chibres: ['e', 'a']),
        ], objectif: 500, objectif2: 500),
      ]);
      expect(v('a', 'mise_patatechaude'), 3);
      expect(v('a', 'mise_confianceaveugle'), 2);
      expect(v('a', 'cadeauempoisonne'), 1);
      expect(v('a', 'doublechibre'), 1);
      expect(v('b', 'mise_sauveur'), 1);
      expect(v('b', 'mise_toujoursmoi'), 3);
      expect(v('a', 'mise_toujoursmoi'), 0);
      expect(v('a', 'mise_buursiecle'), 1);
      expect(v('b', 'mise_buursiecle'), 0);
      expect(v('a', 'mise_voixequipe'), 1);
      expect(v('a', 'mise_dernierpli'), 1);
      expect(v('b', 'mise_dernierpli'), 1); // compte pour l'équipe
      expect(v('c', 'mise_dernierpli'), 0);
      expect(v('a', 'mise_finale'), 1);
      expect(v('a', 'jass_patatechaude'), 0);
    });

    test('Suites de revanches', () async {
      PartieEnregistree p(int n, bool aGagne, {int heure = 18}) =>
          PartieEnregistree(
            mode: 'jass',
            id: 's$n',
            dateInt: DateTime(2026, 3, 1, heure, n).millisecondsSinceEpoch,
            objectif: 1000,
            revancheDe: n == 0 ? null : 's${n - 1}',
            equipe1: equipe('a'),
            equipe2: equipe('b'),
            historique: [aGagne ? pli(157, 0) : pli(0, 157)],
          );
      await jouer([
        for (final (i, g) in [false, false, true, true, true].indexed) p(i, g),
      ]);
      expect(v('a', 'retournement'), 1);
      expect(v('a', 'jamaisdeux'), 3);
      expect(v('a', 'rancunier'), 4);
      expect(v('a', 'encoreune'), 4);
      await jouer([p(5, false)]);
      expect(v('a', 'encoreune'), 5);
    });

    test('Durées : réflexe, escargot, pause, feuilleton, réveillon', () async {
      PartieEnregistree p(
        String id,
        DateTime debut,
        List<int> tours, [
        List<int> absences = const [],
      ]) => PartieEnregistree(
        mode: 'jass',
        id: id,
        dateInt: debut
            .add(Duration(seconds: tours.last))
            .millisecondsSinceEpoch,
        objectif: 1000,
        chrono: Chronometre.fromJson([
          debut.millisecondsSinceEpoch ~/ 1000,
          tours.last,
          ...absences,
        ]),
        equipe1: equipe(id),
        equipe2: equipe('z'),
        historique: [
          for (final t in tours)
            EntreeHistorique(
              ptsEquipe1: 157,
              ptsEquipe2: 0,
              estAnnonce: false,
              heure: t,
            ),
        ],
      );
      await jouer([
        p('a', DateTime(2026, 5, 5, 12), [60, 80]),
        p('b', DateTime(2026, 5, 5, 12), [60, 1300]),
        p('c', DateTime(2026, 5, 5, 12), [60, 1300], [70, 1290]),
        p('d', DateTime(2026, 5, 5, 12), [60, 90000], [70, 89000]),
        p('e', DateTime(2026, 12, 31, 23), [60, 7200]),
      ]);
      expect([for (final i in 'abcde'.split('')) v(i, 'reflexe')], [
        1, 0, 0, 0, 0, //
      ]);
      expect([for (final i in 'abcde'.split('')) v(i, 'escargot')], [
        0, 1, 0, 0, 1, //
      ]);
      expect([for (final i in 'abcde'.split('')) v(i, 'pausefondue')], [
        0, 0, 0, 1, 0, //
      ]);
      expect([for (final i in 'abcde'.split('')) v(i, 'feuilleton')], [
        0, 0, 0, 1, 1, //
      ]);
      expect(v('d', 'reveillon'), 0);
      expect(v('e', 'reveillon'), 1);
      expect(v('e', 'centheures'), 2);
    });

    test('Dates suisses', () async {
      final h = [pli(157, 0)];
      await jouer([
        for (final d in [
          DateTime(2026, 2, 17, 12), // Mardi gras
          DateTime(2026, 4, 1, 12),
          DateTime(2026, 9, 13, 12), // deuxième dimanche
          DateTime(2026, 9, 20, 12), // troisième
          DateTime(2026, 12, 6, 12),
        ])
          partie('jass', 'a', 'b', h, date: d),
      ]);
      for (final pin in [
        'carnaval',
        'poissonavril',
        'jeunefederal',
        'saintnicolas',
      ]) {
        expect(v('a', pin), 1, reason: pin);
      }
    });

    test('Duos et malchance', () async {
      DateTime d(int minute) => DateTime(2026, 6, 6, 12, minute);
      await jouer([
        partie('jass', 'ab', 'cd', [pli(100, 57)], date: d(0)),
        partie('jass', 'ac', 'be', [
          for (var i = 0; i < 5; i++) pli(140, 17),
        ], date: d(1)),
        partie('jass', 'ab', 'cd', [pli(83, 74)], date: d(2)),
        partie('jass', 'x', 'y', [
          for (var i = 0; i < 4; i++) annonce(1, Annonces.troisCartes),
          pli(20, 137),
        ], date: d(3), objectif: 100),
      ]);
      expect(v('a', 'inseparables'), 2);
      // Avec b puis contre b, avec c puis contre c
      expect(v('a', 'freresennemis'), 2);
      expect(v('a', 'tourdetable'), 2);
      expect(v('a', 'bizuteur'), 1); // e débute
      expect(v('d', 'presque'), 1);
      expect(v('e', 'noye'), 1);
      expect(v('e', 'painsec'), 5);
      expect(v('a', 'jass_metronome'), 1);
      expect(v('x', 'jass_festival'), 4);
      expect(v('x', 'pileobjectif'), 1);
    });

    test('Lieux : le même à moins de 50 m', () async {
      const base = Lieu(46.5191, 6.6335);
      expect(base.distance(const Lieu(46.5291, 6.6335)), closeTo(1112, 5));
      PartieEnregistree p(Lieu? lieu) => PartieEnregistree(
        mode: 'jass',
        id: '${_numero++}',
        dateInt: DateTime(2026, 6, 1, 12, _numero % 60).millisecondsSinceEpoch,
        objectif: 1000,
        lieu: lieu,
        equipe1: equipe('a'),
        equipe2: equipe('b'),
        historique: [pli(157, 0)],
      );
      await jouer([
        p(base),
        p(const Lieu(46.5194, 6.6335)), // 33 m
        p(const Lieu(46.5199, 6.6335)), // 89 m
        p(null),
      ]);
      expect(v('a', 'globetrotteur'), 2);
      final lieux = LieuJoue.regrouper(
        GestionComptes.recupererToutesLesParties(),
      );
      expect(lieux.map((l) => l.parties.length), [2, 1]);
      await NomsLieux.definir(base, 'Chalet');
      expect(NomsLieux.pour(const Lieu(46.5194, 6.6335)), 'Chalet');
      await NomsLieux.definir(base, ' ');
      expect(NomsLieux.pour(base), isNull);
    });

    test('Anciennes statistiques gardées dans le compte', () async {
      await GestionComptes.sauvegarderCompte(
        CompteJoueur(
          id: 'z',
          prenom: 'Zoé',
          nom: '',
          partiesJass: [
            PartieStat(
              dateInt: DateTime(2024, 5, 5, 12).millisecondsSinceEpoch,
              resultat: 'victoire',
              pointsPlies: 900,
              pointsAnnonces: 200,
              deuxCentsLesBuugs: 1,
            ),
          ],
        ),
      );
      GestionComptes.revisionParties++;
      expect(v('z', 'habitue'), 1);
      expect(v('z', 'jass_moulin'), 1100);
      expect(v('z', 'jass_buurs'), 1);
    });

    test('Invités ignorés ; partie supprimée : pins perdus', () async {
      final p = partie('jass', 'a', 'b', [pli(157, 0)]);
      await jouer([p]);
      await GestionComptes.enregistrerPartie(
        PartieEnregistree(
          mode: 'jass',
          id: 'inv',
          dateInt: DateTime(2026, 2, 2, 12).millisecondsSinceEpoch,
          objectif: 1000,
          equipe1: const [JoueurPartie(id: 'invite_1', nom: 'Paul')],
          equipe2: [j('a')],
          historique: [pli(157, 0)],
        ),
      );
      expect(CalculPins.affiches('invite_1').pins, isEmpty);
      expect(v('a', 'compagnie'), 1);
      expect(v('a', 'vainqueur'), 1);
      await GestionComptes.supprimerPartie(p.id);
      expect(v('a', 'vainqueur'), 0);
      expect(v('a', 'habitue'), 1);
    });
  });

  group('Affichage', () {
    setUp(vider);

    Future<void> compte(String id) => GestionComptes.sauvegarderCompte(
      CompteJoueur(id: id, prenom: id.toUpperCase(), nom: 'Test'),
    );

    test('Pins du jeu et généraux, puis ceux choisis en premier', () async {
      await compte('a');
      await jouer([
        for (var i = 0; i < 6; i++)
          partie('jass', 'ab', 'cd', [annonce(1, Annonces.stock), pli(157, 0)]),
        pomme({'a': (7, 0), 'b': (0, 0)}),
      ]);
      final enPomme = CalculPins.affiches('a', mode: 'pomme', maximum: 99).pins;
      expect(
        enPomme.every((o) => o.pin.modes.isEmpty || o.pin.modes.contains('pomme')),
        isTrue,
      );
      expect(enPomme.any((o) => o.pin.id == 'roiverger'), isTrue);

      final tous = CalculPins.affiches('a');
      expect(tous.pins.length, 3);
      expect(tous.reste, CalculPins.obtenus('a').length - 3);

      final c = GestionComptes.trouverJoueurParId('a')!
        ..pinsChoisis = ['bienvenue', 'jass_stock'];
      await GestionComptes.sauvegarderCompte(c);
      expect(
        CalculPins.affiches('a').pins.take(2).map((o) => o.pin.id),
        ['bienvenue', 'jass_stock'],
      );
      // Le pin du Jass ne suit pas à la Pomme
      expect(
        CalculPins.affiches('a', mode: 'pomme').pins.map((o) => o.pin.id),
        isNot(contains('jass_stock')),
      );
      await AffichageJeu.definirNombrePins(5);
      expect(CalculPins.affiches('a').pins.length, 5);
    });

    test('Désactivés : rien, puis recalculés', () async {
      await compte('a');
      await AffichageJeu.definirPins(false);
      await jouer([partie('jass', 'a', 'b', [pli(157, 0)])]);
      // La page des pins reste ouverte
      expect(v('a', 'vainqueur'), 1);
      expect(CalculPins.affiches('a').pins, isEmpty);
      await AffichageJeu.definirPins(true);
      expect(CalculPins.prendreNouveaux(), isEmpty);
      expect(v('a', 'vainqueur'), 1);
    });

    test('Nouveaux pins : le dernier niveau, une seule fois', () async {
      await jouer([
        for (var i = 0; i < 5; i++) partie('jass', 'a', 'b', [pli(157, 0)]),
      ]);
      final nouveaux = CalculPins.prendreNouveaux();
      final victoires = nouveaux.where(
        (n) => n.idJoueur == 'a' && n.obtenu.pin.id == 'vainqueur',
      );
      expect(victoires.single.obtenu.niveau, NiveauPin.alu);
      expect(CalculPins.prendreNouveaux(), isEmpty);
      await jouer([partie('jass', 'a', 'b', [pli(157, 0)])]);
      expect(
        CalculPins.prendreNouveaux().map((n) => n.obtenu.pin.id),
        isNot(contains('vainqueur')),
      );
    });

    test('Rapide avec 2000 parties', () async {
      await Hive.box('parties_box').putAll({
        for (var i = 0; i < 2000; i++)
          'p$i': partie('jass', 'ab', 'cd', [
            for (var t = 0; t < 12; t++) ...[
              annonce(1 + t % 2, Annonces.cinquante),
              pli(100, 57, par: 'a', eq: 1),
            ],
          ]).toMap(),
      });
      GestionComptes.revisionParties++;
      final chrono = Stopwatch()..start();
      CalculPins.valeurs('a');
      debugPrint('2000 parties : ${chrono.elapsedMilliseconds} ms');
      chrono.reset();
      CalculPins.valeurs('b');
      debugPrint('Ensuite : ${chrono.elapsedMicroseconds} µs');
      expect(chrono.elapsedMilliseconds, lessThan(50));
    });
  });

  // ================= ÉCRANS =================
  const joueurs = [
    {'id': 'a', 'nom': 'Alexandre Dupont'},
    {'id': 'b', 'nom': 'Marie-Claude-Bernadette'},
    {'id': 'c', 'nom': 'Jo'},
    {'id': 'invite_1', 'nom': 'Paul [Invité]'},
  ];

  Widget jass() => Page_Jass_game(
    nompartie: 'Test',
    objectif: '1000',
    nomequipe1: 'Les Montagnards',
    nomequipe2: 'Les Vaudois',
    joueurequipe1: joueurs.sublist(0, 2),
    joueurequipe2: joueurs.sublist(2),
  );

  for (final ecran in ecrans) {
    final nom = '${ecran.width.toInt()}x${ecran.height.toInt()}';
    testWidgets('Pins sans débordement : $nom', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = ecran;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await vider();
        await Hive.box('settings_box').put('languageCode', 'fr');
        await AffichageJeu.definirNombrePins(5);
        for (final p in joueurs.take(3)) {
          await GestionComptes.sauvegarderCompte(
            CompteJoueur(id: p['id']!, prenom: p['nom']!, nom: 'Test'),
          );
        }
        await Hive.box('parties_box').putAll({
          for (var i = 0; i < 700; i++)
            'p$i': partie('jass', 'ab', 'c', [
              annonce(1, Annonces.stock),
              pli(257, 0, par: 'c', eq: 2),
            ]).toMap(),
          for (var i = 0; i < 30; i++) ...{
            'q$i': pomme({'a': (9, 1), 'b': (3, 6), 'c': (0, 8)}).toMap(),
            'r$i': rams('abc', const [
              TourRams([5, 0, 0], blind: 0),
            ]).toMap(),
          },
        });
        GestionComptes.revisionParties++;
      });
      await tester.pumpWidget(const RepaintBoundary(child: MyApp()));
      await tester.pumpAndSettle();
      final nav = tester.state<NavigatorState>(find.byType(Navigator));

      Future<void> verifier(String page) async {
        await tester.pumpAndSettle();
        final erreurs = [];
        for (Object? e; (e = tester.takeException()) != null;) {
          erreurs.add(e);
        }
        final sortie = Platform.environment['CAPTURES'];
        if (sortie != null) {
          final zone = tester.renderObject<RenderRepaintBoundary>(
            find.byType(RepaintBoundary).first,
          );
          await tester.runAsync(() async {
            final image = await zone.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File(
              '$sortie/pins_${nom}_$page.png',
            ).writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
        expect(erreurs, isEmpty, reason: page);
      }

      Future<void> ouvrir(String page, Widget w) async {
        nav.push(MaterialPageRoute(builder: (_) => w));
        await verifier(page);
      }

      await ouvrir('joueurs', const Page_Compte());
      expect(find.byType(MedaillePin), findsWidgets);
      await tester.tap(find.textContaining('Alexandre'));
      await verifier('page1');
      expect(find.byType(Page_Pins), findsOneWidget);
      for (var i = 2; i < 7; i++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await verifier('page$i');
      }
      await tester.drag(find.byType(ListView).last, const Offset(0, -9000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -9000));
      await verifier('page_fin');
      expect(find.text('???'), findsWidgets);
      nav
        ..pop()
        ..pop();
      await tester.pumpAndSettle();

      for (final d in Disposition.values) {
        await tester.runAsync(() => AffichageJeu.definirDisposition('jass', d));
        await ouvrir('jass_${d.name}', jass());
        expect(find.byType(PinsJoueur), findsWidgets);
        if (d == Disposition.normal) {
          await tester.tap(find.text('Les Montagnards').last);
          await verifier('jass_deplie');
          expect(find.byType(MedaillePin), findsWidgets);
        }
        nav.pop();
        await tester.pumpAndSettle();
      }

      for (final barres in [false, true]) {
        await tester.runAsync(() async {
          await AffichageJeu.definirBarres('pomme', barres);
          await AffichageJeu.definirBarres('rams', barres);
        });
        await ouvrir(
          'pomme_$barres',
          Page_Pomme_game(
            nompartie: 'Test',
            objectif: '7',
            joueurs: joueurs,
            suiviBlind: true,
            blind: 'b',
          ),
        );
        expect(find.byType(MedaillePin), findsWidgets);
        nav.pop();
        await ouvrir(
          'rams_$barres',
          const Page_Rams_game(
            nompartie: 'Test',
            objectif: '',
            penalite: '',
            joueurs: joueurs,
            donneur: 'b',
          ),
        );
        expect(find.byType(MedaillePin), findsWidgets);
        nav.pop();
        await tester.pumpAndSettle();
      }

      // Préparation : liste, feuille de choix et table
      await ouvrir(
        'preparation',
        Scaffold(
          body: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: BoiteJoueurs(
                      titre: 'Équipe 1',
                      joueurs: joueurs,
                      onRetirer: (_) {},
                      onAjouter: () => choisirJoueur(
                        tester.element(find.byType(BoiteJoueurs).first),
                        comptes: GestionComptes.recupererTousLesComptes(),
                        dejaPris: (id) => id == 'c',
                        onChoisi: (_) {},
                        onCreerCompte: () {},
                        onInvite: () {},
                        onInviteGenerique: () {},
                      ),
                    ),
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
              Row(
                children: [
                  for (final p in joueurs)
                    Expanded(
                      child: SiegeJoueur(
                        id: p['id'],
                        mode: 'jass',
                        nom: p['nom']!,
                        equipe: 1,
                        nomEquipe: 'Les Montagnards',
                        atout: p['id'] == 'b',
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Ajouter'));
      await verifier('choix');
      nav
        ..pop()
        ..pop();
      await tester.pumpAndSettle();

      // Au retour à l'accueil : la fenêtre des nouveaux pins
      await tester.tap(find.text('Joueurs'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => GestionComptes.enregistrerPartie(
          partie('mise', 'ab', 'c', [
            annonce(1, Annonces.deuxCentsBuurs),
            pli(1100, 57),
          ], objectif: 1000, objectif2: 500),
        ),
      );
      nav.pop();
      await verifier('nouveaux');
      expect(find.text('Nouveaux pins'), findsOneWidget);
      expect(find.text('Les Buurs : niveau bois'), findsWidgets);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Nouveaux pins'), findsNothing);
    });
  }

  testWidgets('Toucher un pin obtenu le choisit', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 760);
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await vider();
      await Hive.box('settings_box').put('languageCode', 'fr');
      await GestionComptes.sauvegarderCompte(
        CompteJoueur(id: 'a', prenom: 'Anna', nom: 'Test'),
      );
      await jouer([partie('jass', 'a', 'b', [pli(157, 0)])]);
      CalculPins.prendreNouveaux();
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute(builder: (_) => const Page_Compte()));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Anna'));
    await tester.pumpAndSettle();
    Future<void> toucher(String nom) => tester.runAsync(() async {
      await tester.tap(find.text(nom));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    // Même place pour tous : barres alignées, noms d'une ou deux lignes
    final barres = [
      for (final e in find.byType(LinearProgressIndicator).evaluate().take(3))
        tester.getRect(find.byWidget(e.widget)),
    ];
    expect({for (final r in barres) r.top}.length, 1);
    expect({for (final r in barres) r.width.round()}.length, 1);

    await toucher('Vainqueur');
    await tester.pumpAndSettle();
    expect(find.text('Parties gagnées'), findsOneWidget);
    await toucher('Afficher à côté du nom');
    await tester.pumpAndSettle();
    expect(GestionComptes.trouverJoueurParId('a')!.pinsChoisis, ['vainqueur']);
    await toucher('Ne plus afficher en premier');
    await tester.pumpAndSettle();
    expect(GestionComptes.trouverJoueurParId('a')!.pinsChoisis, isEmpty);
    await toucher('Fermer');
    await tester.pumpAndSettle();

    // Pas obtenu : la description, sans le bouton
    await toucher('Fidèle');
    await tester.pumpAndSettle();
    expect(find.text('Fermer'), findsOneWidget);
    expect(find.text('Afficher à côté du nom'), findsNothing);
    await toucher('Fermer');
    await tester.pumpAndSettle();

    // Recherche sans accents ; un secret pas obtenu ne sort jamais
    await tester.enterText(find.byType(TextField), 'habitue');
    await tester.pumpAndSettle();
    expect(find.text('Habitué'), findsOneWidget);
    expect(find.text('Vainqueur'), findsNothing);
    final l = tester.element(find.byType(Page_Pins)).l10n;
    for (final p in pinsDisponibles.where((p) => p.secret)) {
      await tester.enterText(find.byType(TextField), nomPin(l, p));
      await tester.pumpAndSettle();
      expect(find.text('???'), findsNothing);
    }
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun pin trouvé'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -9000));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('???').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('???').first);
    await tester.pumpAndSettle();
    expect(find.text('Pin secret'), findsOneWidget);
    expect(find.text('Afficher à côté du nom'), findsNothing);
  });
}
