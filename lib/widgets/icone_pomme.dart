/// ============================================================================
/// icone_pomme.dart — La pomme de pénalité (Pomme et Ram's).
///
/// Contenu principal :
///  - IconePomme : icône rouge.
///  - symbolePomme / TextePomme : texte dont le symbole devient l'icône.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../l10n/l10n_ext.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class IconePomme extends StatelessWidget {
  final double taille;

  const IconePomme({super.key, this.taille = AppIconSize.md});

  @override
  Widget build(BuildContext context) => FaIcon(
    FontAwesomeIcons.appleWhole,
    size: taille,
    color: AppColors.danger,
    semanticLabel: context.l10n.pomme,
  );
}

/// Utilisé dans les traductions (« 2 🍎 ») ; jamais affiché tel quel.
const String symbolePomme = '🍎';

class TextePomme extends StatelessWidget {
  final String texte;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TextePomme(
    this.texte, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final taille =
        (style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize)!;
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, partie) in texte.split(symbolePomme).indexed) ...[
            if (i > 0)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: IconePomme(taille: taille),
              ),
            if (partie.isNotEmpty) TextSpan(text: partie),
          ],
        ],
      ),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
