/// ============================================================================
/// affichage_jeu.dart — Réglages d'affichage propres à chaque mode de jeu.
///
/// Contenu principal :
///  - AffichageJeu.disposition() / definirDisposition() : écran normal, face à
///    face (équipes en miroir) ou même sens.
///  - AffichageJeu.barres() / definirBarres() : points en barres ou en cercles.
///  - AffichageJeu.atout() / definirAtout() : suivi du joueur qui fait atout.
///  - AffichageJeu.suiviBlind / blindParDefaut() : suivi de la blind (Pomme).
///  - AffichageJeu.nomsEquipes / nomsJoueurs : affichés, cachés ou auto.
///  - AffichageJeu.objectifBase() : objectif quand il est laissé vide.
///  - AffichageJeu.atoutObligatoire : choisir l'atout avant de valider.
///  - AffichageJeu.pointsDoubles() : variante, tours comptés double.
///  - AffichageJeu.saisieObjectif : objectif demandé au lancement.
///  - AffichageJeu.cartesAllemandes : symboles des couleurs d'atout.
///  - AffichageJeu.tailleCartes : cartes du comptage avancé.
///  - AffichageJeu.joueursVisibles : lignes des listes de préparation.
///
/// Stockés dans Hive `settings_box`. Ceux qui prennent un mode sont séparés
/// pour 'jass' et 'mise' ; les autres sont communs.
/// ============================================================================
library;

import 'package:hive_flutter/hive_flutter.dart';

import 'couleur_carte.dart';

/// auto : affiché seulement s'il est défini.
enum AffichageNom { actif, desactive, auto }

/// ecran : les cartes remplissent la place libre.
enum TailleCartes { ecran, petite, moyenne, grande }

/// Écran de jeu Jass / Mise. faceAFace et memeSens : une moitié par équipe,
/// celle du haut étant retournée en face à face. Noms enregistrés.
enum Disposition { normal, faceAFace, memeSens }

/// Variante Jass / Mise : couleurs d'atout qui comptent double. Noms
/// enregistrés.
enum PointsDoubles {
  aucun([]),
  pique([CouleurCarte.pique]),
  piqueEtTrefle([CouleurCarte.pique, CouleurCarte.trefle]);

  final List<CouleurCarte> couleurs;
  const PointsDoubles(this.couleurs);
}

abstract final class AffichageJeu {
  static Box get _box => Hive.box('settings_box');

  static Disposition disposition(String mode) => Disposition.values.firstWhere(
    (d) => d.name == _box.get('disposition_$mode'),
    // Ancien réglage : seulement face à face, oui ou non
    orElse: () => _box.get('faceAFace_$mode') == true
        ? Disposition.faceAFace
        : Disposition.normal,
  );

  static Future<void> definirDisposition(String mode, Disposition valeur) =>
      _box.put('disposition_$mode', valeur.name);

  static bool barres(String mode) =>
      _box.get('barres_$mode', defaultValue: false) == true;

  static Future<void> definirBarres(String mode, bool valeur) =>
      _box.put('barres_$mode', valeur);

  static bool atout(String mode) =>
      _box.get('atout_$mode', defaultValue: true) == true;

  static Future<void> definirAtout(String mode, bool valeur) =>
      _box.put('atout_$mode', valeur);

  /// Jass et Mise : les points ne se valident pas sans la couleur d'atout.
  static bool get atoutObligatoire =>
      _box.get('atoutObligatoire', defaultValue: false) == true;
  static Future<void> definirAtoutObligatoire(bool valeur) =>
      _box.put('atoutObligatoire', valeur);

  static PointsDoubles pointsDoubles(String mode) =>
      PointsDoubles.values.firstWhere(
        (v) => v.name == _box.get('pointsDoubles_$mode'),
        orElse: () => PointsDoubles.aucun,
      );
  static Future<void> definirPointsDoubles(String mode, PointsDoubles valeur) =>
      _box.put('pointsDoubles_$mode', valeur.name);

  static AffichageNom _nom(
    String cle, {
    AffichageNom defaut = AffichageNom.actif,
  }) => AffichageNom.values.firstWhere(
    (v) => v.name == _box.get(cle),
    orElse: () => defaut,
  );

  /// Pomme ; auto : selon le nombre de joueurs.
  static AffichageNom get suiviBlind =>
      _nom('suiviBlind', defaut: AffichageNom.auto);
  static Future<void> definirSuiviBlind(AffichageNom valeur) =>
      _box.put('suiviBlind', valeur.name);

  static bool blindParDefaut(int nbJoueurs) => switch (suiviBlind) {
    AffichageNom.actif => true,
    AffichageNom.desactive => false,
    AffichageNom.auto => nbJoueurs <= 3,
  };

  static AffichageNom get nomsEquipes => _nom('affichageNomsEquipes');
  static Future<void> definirNomsEquipes(AffichageNom valeur) =>
      _box.put('affichageNomsEquipes', valeur.name);

  static AffichageNom get nomsJoueurs => _nom('affichageNomsJoueurs');
  static Future<void> definirNomsJoueurs(AffichageNom valeur) =>
      _box.put('affichageNomsJoueurs', valeur.name);

  /// auto : demandé seulement s'il n'a pas été rempli avant.
  static AffichageNom get saisieObjectif => _nom('saisieObjectif');
  static Future<void> definirSaisieObjectif(AffichageNom valeur) =>
      _box.put('saisieObjectif', valeur.name);

  static const int objectifBaseInitial = 1000;

  static int objectifBase(String mode) =>
      (_box.get('objectifBase_$mode', defaultValue: objectifBaseInitial) as num)
          .toInt();
  static Future<void> definirObjectifBase(String mode, int valeur) =>
      _box.put('objectifBase_$mode', valeur);

  static bool get cartesAllemandes =>
      _box.get('cartesAllemandes', defaultValue: false) == true;
  static Future<void> definirCartesAllemandes(bool valeur) =>
      _box.put('cartesAllemandes', valeur);

  static TailleCartes get tailleCartes => TailleCartes.values.firstWhere(
    (v) => v.name == _box.get('tailleCartes'),
    orElse: () => TailleCartes.ecran,
  );
  static Future<void> definirTailleCartes(TailleCartes valeur) =>
      _box.put('tailleCartes', valeur.name);

  static const int joueursVisiblesMin = 2, joueursVisiblesMax = 10;

  /// Joueurs visibles sans défiler dans une liste de préparation.
  static int get joueursVisibles =>
      (_box.get('joueursVisibles', defaultValue: 4) as num).toInt().clamp(
        joueursVisiblesMin,
        joueursVisiblesMax,
      );
  static Future<void> definirJoueursVisibles(int valeur) =>
      _box.put('joueursVisibles', valeur);
}
