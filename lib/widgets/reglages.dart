/// ============================================================================
/// reglages.dart — Lignes de la page des paramètres.
///
/// Contenu principal :
///  - Reglage : une ligne et les textes dans lesquels la recherche la trouve.
///  - TitreReglage : nom, et icône « i » qui ouvre l'explication.
///  - LigneChoix : le choix actuel sous le nom ; toute la ligne ouvre le menu.
///  - LigneInterrupteur : activé ou non.
///  - LigneCurseur : nombre à régler en glissant.
///  - LigneNombre : nombre à écrire dans une fenêtre.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_ext.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import '../theme/retour_haptique.dart';

class Reglage {
  final String titre;
  final String aide;
  final Widget ligne;

  const Reglage({required this.titre, this.aide = '', required this.ligne});
}

class TitreReglage extends StatelessWidget {
  final String titre;
  final String aide; // vide : pas d'icône

  const TitreReglage(this.titre, {super.key, this.aide = ''});

  void _ouvrirAide(BuildContext context) => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titre),
      content: SingleChildScrollView(child: Text(aide)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(ctx.l10n.ok),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(
        child: Text(
          titre,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body,
        ),
      ),
      if (aide.isNotEmpty)
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.info_outline, size: AppIconSize.md),
          onPressed: () => _ouvrirAide(context),
        ),
    ],
  );
}

class LigneChoix<T> extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String aide;
  final T? valeur; // null : différente selon le jeu
  final List<T> valeurs;
  final String Function(T valeur) nom;
  final Widget Function(T valeur)? dessin; // avant le nom
  final ValueChanged<T> onChoix;
  final bool actif;

  const LigneChoix({
    super.key,
    required this.icone,
    required this.titre,
    this.aide = '',
    required this.valeur,
    required this.valeurs,
    required this.nom,
    this.dessin,
    required this.onChoix,
    this.actif = true,
  });

  Widget _buildNom(T v, TextStyle style) => Row(
    children: [
      if (dessin case final dessin?) ...[
        dessin(v),
        const SizedBox(width: AppSpacing.sm),
      ],
      Flexible(
        child: Text(
          nom(v),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    ],
  );

  PopupMenuItem<int> _buildEntree(int i) {
    final choisi = valeurs[i] == valeur;
    return PopupMenuItem(
      value: i,
      height: AppSizes.ligneMenu,
      child: Semantics(
        selected: choisi,
        child: Row(
          children: [
            SizedBox(
              width: AppIconSize.lg + AppSpacing.xs,
              child: choisi ? Icon(Icons.check, size: AppIconSize.md) : null,
            ),
            Expanded(
              child: _buildNom(
                valeurs[i],
                choisi ? AppTypography.bodyStrong : AppTypography.body,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValeur(BuildContext context) {
    final style = AppTypography.captionStrong.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final valeur = this.valeur;
    return valeur == null
        ? Text(context.l10n.selonlejeu, style: style)
        : _buildNom(valeur, style);
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<int>(
    tooltip: '',
    enabled: actif,
    onOpened: () => Sons.jouer(Son.liste),
    position: PopupMenuPosition.under,
    // Les positions : une valeur null fermerait le menu sans rien choisir
    onSelected: (i) => onChoix(valeurs[i]),
    itemBuilder: (_) => [
      for (var i = 0; i < valeurs.length; i++) _buildEntree(i),
    ],
    child: ListTile(
      enabled: actif,
      leading: Icon(icone),
      title: TitreReglage(titre, aide: aide),
      subtitle: _buildValeur(context),
      trailing: Icon(Icons.unfold_more, size: AppIconSize.md),
    ),
  );
}

class LigneInterrupteur extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String aide;
  final bool valeur;
  final ValueChanged<bool> onChanged;

  const LigneInterrupteur({
    super.key,
    required this.icone,
    required this.titre,
    this.aide = '',
    required this.valeur,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: Icon(icone),
    title: TitreReglage(titre, aide: aide),
    value: valeur,
    onChanged: (v) {
      onChanged(v);
      RetourHaptique.basculer();
    },
  );
}

class LigneCurseur extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String aide;
  final int valeur;
  final int min;
  final int max;
  final int pas;
  final String texte; // valeur affichée
  final ValueChanged<int> onChanged;
  final VoidCallback? onFini; // curseur relâché

  const LigneCurseur({
    super.key,
    required this.icone,
    required this.titre,
    this.aide = '',
    required this.valeur,
    required this.min,
    required this.max,
    required this.pas,
    required this.texte,
    required this.onChanged,
    this.onFini,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icone),
    title: Row(
      children: [
        Expanded(child: TitreReglage(titre, aide: aide)),
        Text(texte, style: AppTypography.bodyStrong),
      ],
    ),
    subtitle: Slider(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      value: valeur.toDouble(),
      min: min.toDouble(),
      max: max.toDouble(),
      divisions: (max - min) ~/ pas,
      semanticFormatterCallback: (v) => '$titre ${v.round()}',
      onChanged: (v) => onChanged(v.round()),
      onChangeEnd: (_) => onFini?.call(),
    ),
  );
}

class LigneNombre extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String aide;
  final int? valeur; // null : différente selon le jeu
  final int origine; // si le champ est laissé vide
  final ValueChanged<int> onChoix;

  const LigneNombre({
    super.key,
    required this.icone,
    required this.titre,
    this.aide = '',
    required this.valeur,
    required this.origine,
    required this.onChoix,
  });

  Future<void> _ouvrir(BuildContext context) async {
    var texte = '${valeur ?? ''}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: TextFormField(
          initialValue: texte,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: '$origine',
            suffixText: ctx.l10n.pts,
          ),
          onChanged: (v) => texte = v,
          onFieldSubmitted: (_) => Navigator.of(ctx).pop(true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.annuler),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.l10n.valider),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final n = int.tryParse(texte) ?? 0;
    onChoix(n > 0 ? n : origine);
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icone),
    title: TitreReglage(titre, aide: aide),
    subtitle: Text(
      valeur == null ? context.l10n.selonlejeu : '$valeur ${context.l10n.pts}',
      style: AppTypography.captionStrong.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
    trailing: Icon(Icons.edit, size: AppIconSize.md),
    onTap: () => _ouvrir(context),
  );
}
