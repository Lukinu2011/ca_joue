/// ============================================================================
/// saisie.dart — Éléments d'action de l'écran de jeu Jass / Mise.
///
/// Contenu principal :
///  - CarteEquipe : nom, joueurs et leurs pins (carte qui se déplie), atout dessous.
///  - ChampPoints : saisie des points de plis.
///  - BoutonValider : valide les points saisis.
///  - ZoneAnnonces : un bouton d'annonce par équipe.
///  - BoutonDernierPli : l'équipe a fait le dernier pli.
///  - BoutonHistorique : ouvre le panneau latéral, ou le graphique.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n_ext.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../boutons.dart';
import '../pins_joueur.dart';
import 'ordre_atout.dart';

/// Une seule carte : elle s'agrandit pour montrer les joueurs sous le nom de
/// l'équipe. Le joueur qui doit faire atout est dessous, hors de la carte.
class CarteEquipe extends StatefulWidget {
  final int equipe;
  final String? nom; // null : caché
  final List<Map<String, String>>? joueurs; // null : cachés
  final String mode; // pins à afficher
  final bool suiviAtout;
  final String? joueurAtout; // joueur de l'équipe qui doit faire atout

  const CarteEquipe({
    super.key,
    required this.equipe,
    required this.nom,
    required this.joueurs,
    required this.mode,
    this.suiviAtout = false,
    this.joueurAtout,
  });

  @override
  State<CarteEquipe> createState() => _CarteEquipeState();
}

class _CarteEquipeState extends State<CarteEquipe> {
  static const Duration _dureeOuverture = Duration(milliseconds: 250);
  bool _ouvert = false;

  bool get _depliable => widget.joueurs != null;
  bool get _deplie => _ouvert && _depliable;

  Alignment get _cote =>
      widget.equipe == 1 ? Alignment.centerLeft : Alignment.centerRight;

  // Animations réduites dans le téléphone : ouverture immédiate
  Duration get _duree =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : _dureeOuverture;

  void _fermer() {
    if (_ouvert) setState(() => _ouvert = false);
  }

  Widget _buildTitre() => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: _cote,
    child: Text(
      widget.nom ?? context.l10n.joueurs,
      style: AppTypography.subtitle,
    ),
  );

  Widget _buildFleche() => AnimatedRotation(
    turns: _deplie ? 0.5 : 0,
    duration: _duree,
    child: Icon(Icons.expand_more, size: AppIconSize.lg),
  );

  Widget _buildEntete() => Row(
    children: [
      if (_depliable && widget.equipe == 2) _buildFleche(),
      Expanded(child: _buildTitre()),
      if (_depliable && widget.equipe == 1) _buildFleche(),
    ],
  );

  /// Nom, puis ses pins dessous.
  List<Widget> _buildJoueur(Map<String, String> joueur) => [
    Text(
      joueur['nom'] ?? '',
      textAlign: widget.equipe == 1 ? TextAlign.left : TextAlign.right,
      style: AppTypography.body,
    ),
    PinsJoueur(id: joueur['id'], mode: widget.mode, alignement: _cote),
  ];

  Widget _buildListe() {
    final joueurs = widget.joueurs!;
    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: _deplie ? 1 : 0,
        duration: _duree,
        curve: Curves.easeInOutCubic,
        child: ExcludeSemantics(
          excluding: !_deplie,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: widget.equipe == 1
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                if (joueurs.isEmpty)
                  Text(context.l10n.aucunjoueur, style: AppTypography.body),
                for (final j in joueurs) ..._buildJoueur(j),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _basculer() {
    setState(() => _ouvert = !_ouvert);
    Sons.deplier(_ouvert);
  }

  Widget _buildCarte() => TapRegion(
    onTapOutside: (_) => _fermer(),
    child: Material(
      // Dépliée, elle passe au-dessus de la suite de la page
      elevation: _ouvert ? AppElevation.haute : 0,
      shadowColor: AppColors.ombreForte,
      color: Theme.of(context).colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.carte),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _depliable ? _basculer : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_buildEntete(), if (_depliable) _buildListe()],
          ),
        ),
      ),
    ),
  );

  Widget _buildAtout() => Padding(
    padding: const EdgeInsets.only(
      top: AppSpacing.sm,
      left: AppSpacing.sm,
      right: AppSpacing.sm,
    ),
    child: EmplacementAtout(nom: widget.joueurAtout, alignement: _cote),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (widget.nom != null || _depliable) _buildCarte(),
      if (widget.suiviAtout) _buildAtout(),
    ],
  );
}

class ChampPoints extends StatelessWidget {
  final TextEditingController controleur;
  final bool invalide;
  final ValueChanged<String> onChanged;
  final String? libelle;

  const ChampPoints({
    super.key,
    required this.controleur,
    required this.invalide,
    required this.onChanged,
    this.libelle,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controleur,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      maxLength: 3,
      buildCounter:
          (context, {required currentLength, required isFocused, maxLength}) =>
              null,
      style: AppTypography.body,
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        labelText: libelle ?? context.l10n.pointsdesplies,
        suffixText: context.l10n.pts,
        errorText: invalide ? context.l10n.invalide : null,
      ),
    );
  }
}

class BoutonValider extends StatelessWidget {
  final bool actif;
  final String? raison; // pourquoi il est bloqué ; null : points incorrects
  final VoidCallback onPressed;

  const BoutonValider({
    super.key,
    required this.actif,
    this.raison,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.sizeOf(context).width * 0.7,
    height: 48,
    child: Appui(child: ElevatedButton.icon(
      onPressed: actif ? onPressed : null,
      style: context.boutons.validerPoints,
      icon: Icon(Icons.add_circle_outline, size: AppIconSize.md),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          actif
              ? context.l10n.validerlespoints
              : raison ?? context.l10n.valeurnulleouinvalide,
          style: AppTypography.button,
        ),
      ),
    )),
  );
}

class ZoneAnnonces extends StatelessWidget {
  final ValueChanged<int> onAnnonce;

  const ZoneAnnonces({super.key, required this.onAnnonce});

  Widget _buildBouton(BuildContext context, int equipe) => Expanded(
    child: Appui(child: ElevatedButton(
      onPressed: () {
        Sons.jouer(Son.ouvrirAnnonces);
        onAnnonce(equipe);
      },
      style: context.boutons.annonce.merge(
        ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      ),
      child: FittedBox(
        child: Text(context.l10n.annonces, style: AppTypography.button),
      ),
    )),
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(context.l10n.annonces, style: AppTypography.title),
      const SizedBox(height: AppSpacing.sm),
      Row(
        children: [
          _buildBouton(context, 1),
          const SizedBox(width: AppSpacing.lg),
          _buildBouton(context, 2),
        ],
      ),
    ],
  );
}

class BoutonDernierPli extends StatelessWidget {
  final bool choisi;
  final VoidCallback onPressed;

  const BoutonDernierPli({
    super.key,
    required this.choisi,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Semantics(
      selected: choisi,
      child: OutlinedButton(
        onPressed: () {
          Sons.jouer(Son.dernierPli);
          onPressed();
        },
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.boutonCouleur),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          backgroundColor: choisi ? couleurs.primaryContainer : null,
          foregroundColor: choisi
              ? couleurs.onPrimaryContainer
              : couleurs.onSurface,
          side: BorderSide(color: couleurs.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              choisi ? Icons.check_circle : Icons.circle_outlined,
              size: AppIconSize.sm,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.dernierplibouton,
                  style: AppTypography.body,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Historique, et graphique des points, en bas de l'écran.
class BoutonHistorique extends StatelessWidget {
  final VoidCallback onPressed;
  final VoidCallback onGraphique;

  const BoutonHistorique({
    super.key,
    required this.onPressed,
    required this.onGraphique,
  });

  Widget _buildBouton(
    BuildContext context,
    IconData icone,
    String texte,
    VoidCallback action,
  ) => Expanded(
    child: ElevatedButton.icon(
      onPressed: action,
      style: context.boutons.transparent,
      icon: Icon(icone, size: AppIconSize.lg),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(texte, style: AppTypography.subtitle),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.carte),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildBouton(
          context,
          Icons.history_edu,
          context.l10n.historique,
          () {
            Sons.jouer(Son.historique);
            onPressed();
          },
        ),
        _buildBouton(
          context,
          Icons.show_chart,
          context.l10n.graphique,
          onGraphique,
        ),
      ],
    ),
  );
}
