/// ============================================================================
/// variante.dart — Variantes à choisir pour chaque jeu.
///
/// Contenu principal :
///  - Variante.pour() : variantes d'un mode ('jass', 'mise', 'pomme').
///  - Variante.depuis() : lecture d'une valeur enregistrée.
///  - titre() / texte() : nom et explication traduits.
///
/// Pour ajouter une variante : une valeur ici, dans pour(), titre() et texte(),
/// et ses textes dans les .arb.
/// ============================================================================
library;

import '../l10n/l10n_ext.dart';
import 'couleur_carte.dart';

/// Les noms sont enregistrés (réglages, parties) : ne pas les renommer.
enum Variante {
  classique,
  piqueDouble([CouleurCarte.pique]),
  noirsDouble([CouleurCarte.pique, CouleurCarte.trefle]),
  obenabe,
  slalom,
  coiffeur,
  differentiel,
  sidiBarrani,
  molotow,
  miseTrois,
  miseCinq,
  miseSecret,
  miseRenoncer,
  pommeDeux,
  pommeTrois,
  pommeQuatre,
  troisPommes;

  /// Couleurs d'atout qui comptent double (Jass et Mise).
  final List<CouleurCarte> doubles;
  const Variante([this.doubles = const []]);

  /// L'app change le calcul des points ; sinon la variante est un rappel.
  bool get comptee => doubles.isNotEmpty;

  /// [classique] en premier.
  static List<Variante> pour(String mode) => switch (mode) {
    'mise' => const [
      classique,
      piqueDouble,
      noirsDouble,
      miseTrois,
      miseCinq,
      miseSecret,
      miseRenoncer,
    ],
    'pomme' => const [
      classique,
      pommeDeux,
      pommeTrois,
      pommeQuatre,
      troisPommes,
    ],
    _ => const [
      classique,
      piqueDouble,
      noirsDouble,
      obenabe,
      slalom,
      coiffeur,
      differentiel,
      sidiBarrani,
      molotow,
    ],
  };

  static Variante depuis(String mode, dynamic nom) =>
      pour(mode).where((v) => v.name == nom).firstOrNull ?? classique;

  String titre(AppLocalizations l) => switch (this) {
    classique => l.varianteclassique,
    piqueDouble => l.variantepiquedouble,
    noirsDouble => l.variantenoirsdouble,
    obenabe => l.varianteobenabe,
    slalom => l.varianteslalom,
    coiffeur => l.variantecoiffeur,
    differentiel => l.variantedifferentiel,
    sidiBarrani => l.variantesidi,
    molotow => l.variantemolotow,
    miseTrois => l.variantemisetrois,
    miseCinq => l.variantemisecinq,
    miseSecret => l.variantemisesecret,
    miseRenoncer => l.variantemiserenoncer,
    pommeDeux => l.variantepommedeux,
    pommeTrois => l.variantepommetrois,
    pommeQuatre => l.variantepommequatre,
    troisPommes => l.variantetroispommes,
  };

  String texte(AppLocalizations l) => switch (this) {
    classique => l.varianteclassiquetexte,
    piqueDouble => l.variantepiquedoubletexte,
    noirsDouble => l.variantenoirsdoubletexte,
    obenabe => l.varianteobenabetexte,
    slalom => l.varianteslalomtexte,
    coiffeur => l.variantecoiffeurtexte,
    differentiel => l.variantedifferentieltexte,
    sidiBarrani => l.variantesiditexte,
    molotow => l.variantemolotowtexte,
    miseTrois => l.variantemisetroistexte,
    miseCinq => l.variantemisecinqtexte,
    miseSecret => l.variantemisesecrettexte,
    miseRenoncer => l.variantemiserenoncertexte,
    pommeDeux => l.variantepommedeuxtexte,
    pommeTrois => l.variantepommetroistexte,
    pommeQuatre => l.variantepommequatretexte,
    troisPommes => l.variantetroispommestexte,
  };
}
