/// ============================================================================
/// Page_Regles.dart — Règles et variantes d'un jeu (lecture seule).
///
/// Contenu principal :
///  - Page_Regles.ouvrir() : ouvre la page d'un mode.
///  - BoutonRegles : icône pour la barre des pages de préparation.
///  - _buildAvertissement() : ces règles ne sont pas à suivre à la lettre.
///  - build() : ORDRE des parties.
///
/// Textes : models/regles_jeu.dart et models/variante.dart.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/regles_jeu.dart';
import '../models/variante.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import '../widgets/barre_app.dart';
import '../widgets/choix_variante.dart';

class Page_Regles extends StatelessWidget {
  final String mode; // 'jass' | 'mise' | 'pomme' | 'rams'

  const Page_Regles({super.key, required this.mode});

  static Future<void> ouvrir(BuildContext context, String mode) {
    Sons.jouer(Son.regles);
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Page_Regles(mode: mode)),
    );
  }

  Widget _buildAvertissement(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final texte = couleurs.onPrimaryContainer;
    return Card(
      color: couleurs.primaryContainer,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.campaign, color: texte, size: AppIconSize.xl),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.reglesavertissementtitre,
                    style: AppTypography.title.copyWith(color: texte),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.reglesavertissement,
                    style: AppTypography.bodyStrong.copyWith(color: texte),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitre(String titre) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
    child: Semantics(
      header: true,
      child: Text(titre, style: AppTypography.headline),
    ),
  );

  Widget _buildRegle(TexteRegle regle) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(regle.titre, style: AppTypography.subtitle),
        const SizedBox(height: AppSpacing.xs),
        Text(regle.texte, style: AppTypography.body),
      ],
    ),
  );

  Widget _buildVariante(AppLocalizations l, Variante variante) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: ExpansionTile(
      onExpansionChanged: Sons.deplier,
      shape: const Border(),
      title: Text(variante.titre(l), style: AppTypography.subtitle),
      subtitle: Align(
        alignment: Alignment.centerLeft,
        child: EtiquetteVariante(variante),
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      children: [Text(variante.texte(l), style: AppTypography.body)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final jeu = ReglesJeu.pour(mode, l);
    final variantes = Variante.pour(mode).skip(1);
    return Scaffold(
      appBar: BarreApp('${jeu.nom} - ${l.reglesdujeu}'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAvertissement(context),
              _buildTitre(l.regles),
              for (final r in jeu.regles) _buildRegle(r),
              if (variantes.isNotEmpty) _buildTitre(l.variantes),
              for (final v in variantes) _buildVariante(l, v),
            ],
          ),
        ),
      ),
    );
  }
}

class BoutonRegles extends StatelessWidget {
  final String mode;

  const BoutonRegles(this.mode, {super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => Page_Regles.ouvrir(context, mode),
    tooltip: context.l10n.reglesdujeu,
    icon: Icon(Icons.menu_book, size: AppIconSize.lg),
  );
}
