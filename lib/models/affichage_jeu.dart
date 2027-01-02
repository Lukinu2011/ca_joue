/// ============================================================================
/// affichage_jeu.dart — Réglages d'affichage propres à chaque mode de jeu.
///
/// Contenu principal :
///  - AffichageJeu.tailleTexte / tailleIcones : toute l'application.
///  - AffichageJeu.commun() : réglage partagé par plusieurs jeux.
///  - AffichageJeu.disposition() / definirDisposition() : écran normal, face à
///    face (équipes en miroir) ou même sens.
///  - AffichageJeu.barres() / definirBarres() : points en barres, ou en
///    cercles (Jass, Mise) et en chiffres (Pomme, Ram's).
///  - AffichageJeu.skinPomme : pommes ou patates.
///  - AffichageJeu.barresAnnulees : points perdus à cause des pommes en rouge.
///  - AffichageJeu.tartesEtChips : pommes regroupées en affichage barres.
///  - AffichageJeu.graphiqueParActions : unité des graphiques.
///  - AffichageJeu.progression() : avancée des joueurs (Pomme, Ram's).
///  - AffichageJeu.atout() / definirAtout() : suivi du joueur qui fait atout.
///  - AffichageJeu.nomsEquipes / nomsJoueurs : affichés, cachés ou auto.
///  - AffichageJeu.objectifBase() : objectif quand il est laissé vide.
///  - AffichageJeu.atoutObligatoire : choisir l'atout avant de valider.
///  - AffichageJeu.designationObligatoire : désigner l'atout ou la blind.
///  - AffichageJeu.demandeNoms : qui annonce, qui fait le dernier pli.
///  - AffichageJeu.blindObligatoire : Pomme, dire qui a pris la blind.
///  - AffichageJeu.forcerInfos : les deux réglages précédents ensemble.
///  - AffichageJeu.variante() / definirVariante() : variante du jeu.
///  - AffichageJeu.saisieObjectif : objectif demandé au lancement.
///  - AffichageJeu.cartesAllemandes : symboles des couleurs d'atout.
///  - AffichageJeu.tailleCartes : cartes du comptage avancé.
///  - AffichageJeu.pins / nombrePins : pins à côté des noms.
///  - AffichageJeu.joueursVisibles : lignes des listes de préparation.
///
/// Stockés dans Hive `settings_box`. Ceux qui prennent un mode sont séparés
/// pour chaque jeu ; les autres sont communs.
/// ============================================================================
library;

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'variante.dart';

/// auto : affiché seulement s'il est défini.
enum AffichageNom { actif, desactive, auto }

/// ecran : les cartes remplissent la place libre.
enum TailleCartes { ecran, petite, moyenne, grande }

/// Dessin des pommes de pénalité (Pomme, Ram's). Noms enregistrés.
enum SkinPomme { pomme, patate }

/// Avancée d'un joueur sur sa carte (Pomme, Ram's). Noms enregistrés.
enum Progression { barre, fond, desactivee }

/// Écran de jeu Jass / Mise. faceAFace et memeSens : une moitié par équipe,
/// celle du haut étant retournée en face à face. Noms enregistrés.
enum Disposition { normal, faceAFace, memeSens }

/// Texte et icônes de toute l'application. Noms enregistrés.
enum TailleInterface {
  petite(0.85),
  moyenne(1),
  grande(1.15);

  final double facteur;
  const TailleInterface(this.facteur);
}

/// Jass et Mise : demander qui annonce et qui fait le dernier pli. Noms
/// enregistrés.
enum DemandeNoms { jamais, facultatif, obligatoire }

abstract final class AffichageJeu {
  static Box get _box => Hive.box('settings_box');

  static TailleInterface _taille(String cle) =>
      TailleInterface.values.asNameMap()[_box.get(cle)] ??
      TailleInterface.moyenne;

  static TailleInterface get tailleTexte => _taille('tailleTexte');
  static Future<void> definirTailleTexte(TailleInterface valeur) =>
      _box.put('tailleTexte', valeur.name);

  static TailleInterface get tailleIcones => _taille('tailleIcones');
  static Future<void> definirTailleIcones(TailleInterface valeur) =>
      _box.put('tailleIcones', valeur.name);

  /// Prévient toute l'application.
  static Listenable get taillesChange =>
      _box.listenable(keys: const ['tailleTexte', 'tailleIcones']);

  /// Réglage de plusieurs jeux à la fois ; null s'ils n'ont pas le même.
  static T? commun<T>(List<String> modes, T Function(String mode) lire) {
    final valeurs = {for (final m in modes) lire(m)};
    return valeurs.length == 1 ? valeurs.single : null;
  }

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

  static SkinPomme get skinPomme => SkinPomme.values.firstWhere(
    (s) => s.name == _box.get('skinPomme'),
    orElse: () => SkinPomme.pomme,
  );
  /// Prévient les icônes déjà affichées.
  static Listenable get skinPommeChange =>
      _box.listenable(keys: const ['skinPomme']);
  static Future<void> definirSkinPomme(SkinPomme valeur) =>
      _box.put('skinPomme', valeur.name);

  /// Graphiques : une action par pas au lieu du temps de jeu.
  static bool get graphiqueParActions =>
      _box.get('graphiqueParActions', defaultValue: false) == true;
  static Future<void> definirGraphiqueParActions(bool valeur) =>
      _box.put('graphiqueParActions', valeur);

  /// Prévient les graphiques déjà affichés.
  static Listenable get uniteGraphiqueChange =>
      _box.listenable(keys: const ['graphiqueParActions']);

  /// Affichage barres : plusieurs pommes regroupées (tarte, chips).
  static bool get tartesEtChips =>
      _box.get('tartesEtChips', defaultValue: true) == true;
  static Future<void> definirTartesEtChips(bool valeur) =>
      _box.put('tartesEtChips', valeur);

  /// Affichage barres : points annulés par les pommes dans leur couleur.
  static bool get barresAnnulees =>
      _box.get('barresAnnulees', defaultValue: false) == true;
  static Future<void> definirBarresAnnulees(bool valeur) =>
      _box.put('barresAnnulees', valeur);

  static Progression progression(String mode) => Progression.values.firstWhere(
    (p) => p.name == _box.get('progression_$mode'),
    orElse: () => mode == 'rams' ? Progression.barre : Progression.fond,
  );
  static Future<void> definirProgression(String mode, Progression valeur) =>
      _box.put('progression_$mode', valeur.name);

  static bool atout(String mode) =>
      _box.get('atout_$mode', defaultValue: true) == true;

  static Future<void> definirAtout(String mode, bool valeur) =>
      _box.put('atout_$mode', valeur);

  /// Jass et Mise : les points ne se valident pas sans la couleur d'atout.
  static bool get atoutObligatoire =>
      _box.get('atoutObligatoire', defaultValue: false) == true;
  static Future<void> definirAtoutObligatoire(bool valeur) =>
      _box.put('atoutObligatoire', valeur);

  /// Tous les jeux : pas de partie sans désigner qui a l'atout ou la blind.
  static bool get designationObligatoire =>
      _box.get('designationObligatoire', defaultValue: false) == true;
  static Future<void> definirDesignationObligatoire(bool valeur) =>
      _box.put('designationObligatoire', valeur);

  static DemandeNoms get demandeNoms => DemandeNoms.values.firstWhere(
    (d) => d.name == _box.get('demandeNoms'),
    orElse: () => DemandeNoms.facultatif,
  );
  static Future<void> definirDemandeNoms(DemandeNoms valeur) =>
      _box.put('demandeNoms', valeur.name);

  /// Pomme : pas de tour suivant sans dire qui a pris la blind.
  static bool get blindObligatoire =>
      _box.get('blindObligatoire', defaultValue: false) == true;
  static Future<void> definirBlindObligatoire(bool valeur) =>
      _box.put('blindObligatoire', valeur);

  /// Atout et désignation obligatoires ensemble.
  static bool get forcerInfos => atoutObligatoire && designationObligatoire;
  static Future<void> definirForcerInfos(bool valeur) => Future.wait([
    definirAtoutObligatoire(valeur),
    definirDesignationObligatoire(valeur),
  ]);

  /// Variante choisie en préparation ; la partie garde ensuite la sienne.
  static Variante variante(String mode) =>
      Variante.depuis(mode, _box.get('variante_$mode'));
  static Future<void> definirVariante(String mode, Variante valeur) =>
      _box.put('variante_$mode', valeur.name);

  static AffichageNom _nom(
    String cle, {
    AffichageNom defaut = AffichageNom.actif,
  }) => AffichageNom.values.firstWhere(
    (v) => v.name == _box.get(cle),
    orElse: () => defaut,
  );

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

  /// Pins à côté des noms et annonces des nouveaux ; leur page s'ouvre
  /// toujours.
  static bool get pins => _box.get('pinsJoueurs', defaultValue: true) == true;
  static Future<void> definirPins(bool valeur) =>
      _box.put('pinsJoueurs', valeur);

  static const int nombrePinsMin = 1, nombrePinsMax = 5;

  /// Pins à côté d'un nom ; les autres sont résumés par « +N ».
  static int get nombrePins => (_box.get('nombrePins', defaultValue: 3) as num)
      .toInt()
      .clamp(nombrePinsMin, nombrePinsMax);
  static Future<void> definirNombrePins(int valeur) =>
      _box.put('nombrePins', valeur);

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
