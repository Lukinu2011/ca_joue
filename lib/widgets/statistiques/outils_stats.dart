/// ============================================================================
/// outils_stats.dart — Commandes au-dessus des statistiques.
///
/// Contenu principal :
///  - Appui : rétrécit un peu dès que le doigt touche.
///  - MenuStats : bouton à deux lignes (nom, choix) qui ouvre un menu.
///  - BarrePeriode : période affichée, avec la précédente et la suivante.
///  - RechercheStats : champ arrondi et bouton des filtres.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/periode.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';

class Appui extends StatefulWidget {
  final Widget child;

  const Appui({super.key, required this.child});

  @override
  State<Appui> createState() => _AppuiState();
}

class _AppuiState extends State<Appui> {
  bool _appuye = false;

  void _changer(bool valeur) {
    if (_appuye != valeur) setState(() => _appuye = valeur);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _changer(true),
    onPointerUp: (_) => _changer(false),
    onPointerCancel: (_) => _changer(false),
    child: AnimatedScale(
      // Animations réduites : l'encre du bouton suffit
      scale: _appuye && !MediaQuery.disableAnimationsOf(context) ? 0.97 : 1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// Une ligne du menu. [separe] : trait au-dessus.
typedef ChoixMenu<T> = ({T valeur, String texte, IconData? icone, bool separe});

class MenuStats<T> extends StatelessWidget {
  final String nom; // « Trier par »
  final String choix; // « Victoires »
  final IconData icone;
  final bool actif; // autre que le choix habituel
  final List<ChoixMenu<T>> lignes;
  final bool Function(T valeur) coche;
  final ValueChanged<T> onChoix;

  const MenuStats({
    super.key,
    required this.nom,
    required this.choix,
    required this.icone,
    this.actif = false,
    required this.lignes,
    required this.coche,
    required this.onChoix,
  });

  PopupMenuItem<T> _buildLigne(BuildContext context, ChoixMenu<T> ligne) {
    final choisie = coche(ligne.valeur);
    return PopupMenuItem<T>(
      value: ligne.valeur,
      height: AppSizes.ligneMenu,
      child: Semantics(
        selected: choisie,
        child: Row(
          children: [
            SizedBox(
              width: AppIconSize.lg + AppSpacing.xs,
              child: choisie
                  ? const Icon(Icons.check, size: AppIconSize.md)
                  : null,
            ),
            Expanded(
              child: Text(
                ligne.texte,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: choisie ? AppTypography.bodyStrong : AppTypography.body,
              ),
            ),
            if (ligne.icone case final i?) ...[
              const SizedBox(width: AppSpacing.md),
              Icon(i, size: AppIconSize.md),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBouton(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final fond = actif
        ? couleurs.primaryContainer
        : couleurs.surfaceContainerHighest;
    final texte = actif ? couleurs.onPrimaryContainer : couleurs.onSurface;
    return Ink(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      // Le choix a toute la largeur : il reste lisible à trois boutons
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, size: AppIconSize.sm, color: texte),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: texte.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  choix,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyStrong.copyWith(color: texte),
                ),
              ),
              Icon(Icons.expand_more, size: AppIconSize.sm, color: texte),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Appui(
    child: Material(
      type: MaterialType.transparency,
      child: PopupMenuButton<T>(
        tooltip: '$nom : $choix',
        position: PopupMenuPosition.under, // s'ouvre depuis son bouton
        borderRadius: BorderRadius.circular(AppRadius.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        onSelected: onChoix,
        itemBuilder: (context) => [
          for (final ligne in lignes) ...[
            if (ligne.separe) const PopupMenuDivider(),
            _buildLigne(context, ligne),
          ],
        ],
        child: _buildBouton(context),
      ),
    ),
  );
}

/// La nouvelle période arrive du côté de la flèche touchée.
class BarrePeriode extends StatefulWidget {
  final Periode periode;
  final VoidCallback? onPrecedente; // null : aucune partie avant
  final VoidCallback? onSuivante; // null : pas encore commencée
  final VoidCallback onChoisir;

  const BarrePeriode({
    super.key,
    required this.periode,
    required this.onPrecedente,
    required this.onSuivante,
    required this.onChoisir,
  });

  @override
  State<BarrePeriode> createState() => _BarrePeriodeState();
}

class _BarrePeriodeState extends State<BarrePeriode> {
  int _sens = 1;

  @override
  void didUpdateWidget(BarrePeriode ancien) {
    super.didUpdateWidget(ancien);
    final (avant, apres) = (ancien.periode, widget.periode);
    if (avant.debut != apres.debut) {
      _sens = apres.debut.isAfter(avant.debut) ? 1 : -1;
    }
  }

  Widget _buildFleche(IconData icone, String aide, VoidCallback? action) =>
      IconButton(tooltip: aide, onPressed: action, icon: Icon(icone));

  Widget _buildTransition(Widget child, Animation<double> animation) {
    final fondu = FadeTransition(opacity: animation, child: child);
    if (MediaQuery.disableAnimationsOf(context)) return fondu;
    final arrive = child.key == ValueKey(widget.periode.debut);
    return SlideTransition(
      position: Tween(
        begin: Offset((arrive ? _sens : -_sens) * 0.4, 0),
        end: Offset.zero,
      ).animate(animation),
      child: fondu,
    );
  }

  Widget _buildTitre() => TextButton(
    onPressed: widget.onChoisir,
    child: ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: _buildTransition,
        child: SizedBox(
          key: ValueKey(widget.periode.debut),
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.periode.titre(MaterialLocalizations.of(context)),
              style: AppTypography.subtitle,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _buildFleche(
        Icons.chevron_left,
        context.l10n.periodeprecedente,
        widget.onPrecedente,
      ),
      Expanded(child: _buildTitre()),
      _buildFleche(
        Icons.chevron_right,
        context.l10n.periodesuivante,
        widget.onSuivante,
      ),
    ],
  );
}

class RechercheStats extends StatelessWidget {
  final String indice;
  final ValueChanged<String> onRecherche;
  final String aideFiltres;
  final int nbFiltres;
  final VoidCallback onFiltrer;

  const RechercheStats({
    super.key,
    required this.indice,
    required this.onRecherche,
    required this.aideFiltres,
    required this.nbFiltres,
    required this.onFiltrer,
  });

  Widget _buildChamp(BuildContext context) => TextField(
    style: AppTypography.body,
    onChanged: onRecherche,
    decoration: InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      prefixIcon: const Icon(Icons.search, size: AppIconSize.md),
      hintText: indice,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: BorderSide.none,
      ),
    ),
  );

  Widget _buildFiltres(BuildContext context) => Badge(
    isLabelVisible: nbFiltres > 0,
    label: Text('$nbFiltres'),
    child: IconButton.filledTonal(
      tooltip: aideFiltres,
      style: context.boutons.iconeCarree,
      icon: const Icon(Icons.tune, size: AppIconSize.md),
      onPressed: onFiltrer,
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: _buildChamp(context)),
      const SizedBox(width: AppSpacing.sm),
      _buildFiltres(context),
    ],
  );
}
