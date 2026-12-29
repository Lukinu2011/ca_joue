/// ============================================================================
/// menu_partie.dart — Menu « ☰ » des écrans de jeu (Jass, Mise, Pomme).
///
/// Contenu principal :
///  - MenuPartie.build() : liste des actions.
///  - _entree() : une ligne icône + libellé.
///  - _option() : une option d'affichage cochable.
///  - _SousMenu : options d'affichage dépliables dans le menu.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../l10n/l10n_ext.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class MenuPartie extends StatelessWidget {
  final bool peutAnnuler;
  final VoidCallback onAnnuler;
  final VoidCallback onSauvegarder;
  final VoidCallback onCharger;
  final VoidCallback? onSpecial; // absent pour la Pomme
  final VoidCallback onTerminer;
  final VoidCallback onQuitterEtSauver;
  final VoidCallback onQuitter;
  // Affichage (Pomme : seulement le suivi de la blind)
  final bool faceAFace;
  final VoidCallback? onFaceAFace;
  final bool barres;
  final VoidCallback? onBarres;
  final bool atout; // suivi du joueur qui fait atout
  final VoidCallback? onAtout;
  final VoidCallback? onTable; // null : aucun joueur
  final bool blind; // Pomme : la blind au lieu de l'atout

  const MenuPartie({
    super.key,
    required this.peutAnnuler,
    required this.onAnnuler,
    required this.onSauvegarder,
    required this.onCharger,
    this.onSpecial,
    required this.onTerminer,
    required this.onQuitterEtSauver,
    required this.onQuitter,
    this.faceAFace = false,
    this.onFaceAFace,
    this.barres = false,
    this.onBarres,
    this.atout = false,
    this.onAtout,
    this.onTable,
    this.blind = false,
  });

  PopupMenuItem<VoidCallback> _entree(
    IconData icone,
    Color couleur,
    String libelle,
    VoidCallback action, {
    bool actif = true,
  }) => PopupMenuItem<VoidCallback>(
    value: action,
    enabled: actif,
    child: Row(
      children: [
        Icon(icone, color: couleur),
        const SizedBox(width: AppSpacing.md),
        Flexible(child: Text(libelle)),
      ],
    ),
  );

  /// Option d'affichage cochable.
  PopupMenuItem<VoidCallback> _option(
    String libelle,
    bool coche,
    VoidCallback action,
  ) => CheckedPopupMenuItem<VoidCallback>(
    value: action,
    checked: coche,
    child: Text(libelle),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final options = [
      if (onFaceAFace != null)
        _option(l.modefaceaface, faceAFace, onFaceAFace!),
      if (onBarres != null) _option(l.pointsavecbarres, barres, onBarres!),
      if (onAtout != null)
        _option(blind ? l.suividelablind : l.suividelatout, atout, onAtout!),
    ];
    return PopupMenuButton<VoidCallback>(
      icon: const Icon(Icons.menu),
      tooltip: l.menu,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        _entree(
          Icons.undo,
          AppColors.menuAnnuler,
          l.annulerladerniereaction,
          onAnnuler,
          actif: peutAnnuler,
        ),
        _entree(
          Icons.save,
          AppColors.menuSauver,
          l.sauvegarderlapartie,
          onSauvegarder,
        ),
        _entree(
          Icons.folder,
          AppColors.menuCharger,
          l.chargerunepartie,
          onCharger,
        ),
        if (onSpecial != null)
          _entree(
            Icons.stars,
            AppColors.menuSpecial,
            l.annoncepointsspeciaux,
            onSpecial!,
          ),
        _entree(
          Icons.flag,
          AppColors.menuTerminer,
          l.terminerlapartie,
          onTerminer,
        ),
        if (onAtout != null)
          _entree(
            Icons.table_restaurant,
            AppColors.atout,
            blind ? l.ordreetblind : l.equipesetatout,
            onTable ?? () {},
            actif: onTable != null,
          ),
        if (options.isNotEmpty) ...[
          const PopupMenuDivider(),
          _SousMenu(
            icone: Icons.visibility,
            libelle: l.affichage,
            options: options,
          ),
        ],
        const PopupMenuDivider(),
        _entree(
          Icons.home,
          AppColors.menuAccueil,
          l.quitterlapartieetsauvegarder,
          onQuitterEtSauver,
        ),
        _entree(
          Icons.exit_to_app,
          AppColors.menuQuitter,
          l.quitterlapartiesanssauvegarder,
          onQuitter,
        ),
      ],
    );
  }
}

/// Ligne qui déplie ses options sans fermer le menu.
class _SousMenu extends PopupMenuEntry<VoidCallback> {
  final IconData icone;
  final String libelle;
  final List<Widget> options;

  const _SousMenu({
    required this.icone,
    required this.libelle,
    required this.options,
  });

  @override
  double get height => kMinInteractiveDimension;

  @override
  bool represents(VoidCallback? value) => false;

  @override
  State<_SousMenu> createState() => _SousMenuState();
}

class _SousMenuState extends State<_SousMenu> {
  static const Duration _duree = Duration(milliseconds: 200);
  bool _ouvert = false;

  Widget _buildEntete() => InkWell(
    onTap: () => setState(() => _ouvert = !_ouvert),
    child: Container(
      constraints: BoxConstraints(minHeight: widget.height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Icon(widget.icone, color: AppColors.menuAffichage),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            // Même style que les autres lignes du menu
            child: Text(
              widget.libelle,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          AnimatedRotation(
            turns: _ouvert ? 0.5 : 0,
            duration: _duree,
            child: const Icon(Icons.expand_more),
          ),
        ],
      ),
    ),
  );

  /// Repliées, les options gardent leur largeur : le menu ne s'élargit pas.
  Widget _buildOptions() => ClipRect(
    child: AnimatedAlign(
      alignment: Alignment.topCenter,
      heightFactor: _ouvert ? 1 : 0,
      duration: _duree,
      child: ExcludeSemantics(
        excluding: !_ouvert,
        child: ExcludeFocus(
          excluding: !_ouvert,
          child: Column(children: widget.options),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: _ouvert,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [_buildEntete(), _buildOptions()],
    ),
  );
}
