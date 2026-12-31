/// ============================================================================
/// recherche.dart — Recherche de texte (réglages, pins).
///
/// Contenu principal :
///  - correspond() : tous les mots cherchés sont présents, sans tenir compte
///    des accents ni des majuscules.
/// ============================================================================
library;

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', //
  'ë': 'e', 'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u',
  'ü': 'u', 'œ': 'oe', '’': "'",
};

String _simplifier(String texte) => texte
    .toLowerCase()
    .split('')
    .map((c) => _accents[c] ?? c)
    .join();

/// Vide : tout correspond.
bool correspond(String recherche, Iterable<String> textes) {
  final contenu = _simplifier(textes.join(' '));
  return _simplifier(
    recherche,
  ).split(RegExp(r'\s+')).every((mot) => contenu.contains(mot));
}
