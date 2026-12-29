/// ============================================================================
/// l10n_ext.dart — Raccourci de traduction.
///
/// Contenu principal :
///  - context.l10n : équivalent de AppLocalizations.of(context)!.
/// ============================================================================
library;

import 'package:flutter/widgets.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
