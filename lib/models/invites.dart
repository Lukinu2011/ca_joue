/// ============================================================================
/// invites.dart — Invités génériques : « Invité 1 », « Invité 2 »…
///
/// Contenu principal :
///  - inviteGenerique() : le prochain invité sans nom d'une partie.
/// ============================================================================
library;

import '../l10n/l10n_ext.dart';

/// [presents] : joueurs déjà choisis ; prend le premier numéro libre.
Map<String, String> inviteGenerique(
  AppLocalizations l,
  Iterable<Map<String, String>> presents,
) {
  final noms = {for (final j in presents) j['nom']};
  var numero = 1;
  while (noms.contains('${l.invite} $numero')) {
    numero++;
  }
  // Les ids des invités commencent toujours par « invite_ »
  return {
    'id': 'invite_${DateTime.now().microsecondsSinceEpoch}_$numero',
    'nom': '${l.invite} $numero',
  };
}
