/// ============================================================================
/// confirmation.dart — Dialogue de confirmation commun.
///
/// Contenu principal :
///  - confirmer() : question oui / non (variante destructive en rouge).
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../l10n/l10n_ext.dart';
import '../theme/app_theme.dart';

Future<bool> confirmer(
  BuildContext context, {
  required String titre,
  required String message,
  required String action,
  bool destructif = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titre),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(ctx.l10n.annuler),
        ),
        FilledButton(
          style: destructif ? ctx.boutons.suppression : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok ?? false;
}
