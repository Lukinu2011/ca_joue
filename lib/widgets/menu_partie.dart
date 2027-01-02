/// ============================================================================
/// menu_partie.dart — Menu « ☰ » des écrans de jeu (Jass, Mise, Pomme, Ram's).
///
/// Contenu principal :
///  - MenuPartie.build() : liste des actions.
///  - _entree() : une ligne icône + libellé.
///  - _option() : une option cochable ; _liste() : un choix déroulant.
///  - _SousMenu : options d'affichage dépliables dans le menu.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import 'choix_affichage.dart';

class MenuPartie extends StatelessWidget {
  final bool peutAnnuler;
  final VoidCallback onAnnuler;
  final VoidCallback onSauvegarder;
  final VoidCallback onCharger;
  final VoidCallback? onSpecial; // absent pour la Pomme
  final VoidCallback onRegles;
  final VoidCallback onTerminer;
  final VoidCallback onQuitterEtSauver;
  final VoidCallback onQuitter;
  // Affichage
  final Disposition disposition;
  final ValueChanged<Disposition>? onDisposition;
  final bool barres;
  final ValueChanged<bool>? onBarres;
  final Progression progression; // Pomme, Ram's
  final ValueChanged<Progression>? onProgression;
  final ValueChanged<SkinPomme>? onSkinPomme; // Pomme, Ram's
  final bool atout; // suivi du joueur qui fait atout
  final VoidCallback? onAtout;
  final VoidCallback? onTable; // null : aucun joueur
  final bool plot; // Ram's : la carte du plot au lieu de la blind
  final bool blind; // Pomme, Ram's : la blind au lieu de l'atout

  const MenuPartie({
    super.key,
    required this.peutAnnuler,
    required this.onAnnuler,
    required this.onSauvegarder,
    required this.onCharger,
    this.onSpecial,
    required this.onRegles,
    required this.onTerminer,
    required this.onQuitterEtSauver,
    required this.onQuitter,
    this.disposition = Disposition.normal,
    this.onDisposition,
    this.barres = false,
    this.onBarres,
    this.progression = Progression.barre,
    this.onProgression,
    this.onSkinPomme,
    this.atout = false,
    this.onAtout,
    this.onTable,
    this.blind = false,
    this.plot = false,
  });

  PopupMenuItem<VoidCallback> _entree(
    IconData icone,
    Color couleur,
    String libelle,
    VoidCallback action, {
    bool actif = true,
    Son? son,
  }) => PopupMenuItem<VoidCallback>(
    value: action,
    onTap: son == null ? null : () => Sons.jouer(son),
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

  /// Choix déroulant ; [construire] reçoit ce qu'il faut faire de la valeur :
  /// fermer le menu, puis l'appliquer.
  Widget _liste<T>(
    String libelle,
    ValueChanged<T> onChoix,
    Widget Function(ValueChanged<T> choisir) construire,
  ) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(libelle, style: AppTypography.caption),
        Builder(
          builder: (menu) => construire(
            (v) => Navigator.of(menu).pop<VoidCallback>(() => onChoix(v)),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final options = [
      if (onDisposition != null)
        _liste<Disposition>(
          l.dispositionecran,
          onDisposition!,
          (choisir) => ListeDisposition(
            valeur: disposition,
            onChoix: choisir,
            large: true,
          ),
        ),
      if (onBarres != null)
        _liste<bool>(
          l.affichagedespoints,
          onBarres!,
          (choisir) =>
              ListeVuePoints(
                barres: barres,
                chiffres: blind,
                onChoix: choisir,
                large: true,
              ),
        ),
      if (onProgression != null)
        _liste<Progression>(
          l.progression,
          onProgression!,
          (choisir) => ListeProgression(
            valeur: progression,
            onChoix: choisir,
            large: true,
          ),
        ),
      if (onSkinPomme != null)
        _liste<SkinPomme>(
          l.skinpommes,
          onSkinPomme!,
          (choisir) => ListeSkinPomme(
            valeur: AffichageJeu.skinPomme,
            onChoix: choisir,
            large: true,
          ),
        ),
      if (onAtout != null)
        _option(blind ? l.suividelablind : l.suividelatout, atout, onAtout!),
    ];
    return PopupMenuButton<VoidCallback>(
      icon: const Icon(Icons.menu),
      tooltip: l.menu,
      onOpened: () => Sons.jouer(Son.menuPartie),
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
          son: Son.sauvegarder,
        ),
        _entree(
          Icons.folder,
          AppColors.menuCharger,
          l.chargerunepartie,
          onCharger,
          son: Son.charger,
        ),
        if (onSpecial != null)
          _entree(
            Icons.stars,
            AppColors.menuSpecial,
            l.annoncepointsspeciaux,
            onSpecial!,
            son: Son.ouvrirAnnonces,
          ),
        _entree(
          Icons.flag,
          AppColors.menuTerminer,
          l.terminerlapartie,
          onTerminer,
          son: Son.terminer,
        ),
        if (onAtout != null || onTable != null)
          _entree(
            Icons.table_restaurant,
            AppColors.atout,
            plot
                ? l.ordreetplot
                : blind
                ? l.ordreetblind
                : l.equipesetatout,
            onTable ?? () {},
            actif: onTable != null,
            son: Son.table,
          ),
        _entree(
          Icons.menu_book,
          AppColors.menuAffichage,
          l.reglesdujeu,
          onRegles,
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
          son: Son.quitter,
        ),
        _entree(
          Icons.exit_to_app,
          AppColors.menuQuitter,
          l.quitterlapartiesanssauvegarder,
          onQuitter,
          son: Son.quitter,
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
    onTap: () {
      setState(() => _ouvert = !_ouvert);
      Sons.deplier(_ouvert);
    },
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
