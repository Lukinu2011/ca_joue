/// ============================================================================
/// Page_Comptage.dart — Comptage avancé : les 36 cartes à distribuer.
///
/// Contenu principal :
///  - _buildCartes() / _buildCarte() : une ligne par couleur ; à la taille de
///    l'écran ou à la hauteur choisie (_hauteurCarte).
///  - _buildFigure() / _buildDessin() : carte avec ou sans image.
///  - _buildParticipants() / _buildParticipant() : points, « Reste » et
///    dernier pli de chaque équipe ou joueur.
///  - _texteEtat : ce qu'il reste à faire.
///  - build() : ORDRE des blocs.
///
/// Retourne `true` quand les points doivent être repris dans la partie.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../models/comptage_cartes.dart';
import '../../models/couleur_carte.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../widgets/barre_app.dart';
import '../../widgets/couleurs_cartes.dart';

class Page_Comptage extends StatefulWidget {
  final Comptage comptage; // modifié sur place
  final List<Participant> participants;
  final CouleurCarte? atout;
  final ValueChanged<CouleurCarte?> onAtout;

  /// Pomme : montre qui gagne le point et qui reçoit une pomme.
  final bool pomme;

  const Page_Comptage({
    super.key,
    required this.comptage,
    required this.participants,
    required this.atout,
    required this.onAtout,
    this.pomme = false,
  });

  @override
  State<Page_Comptage> createState() => _Page_ComptageState();
}

class _Page_ComptageState extends State<Page_Comptage> {
  late CouleurCarte? _atout = widget.atout;
  late String _choisi = widget.participants.first.cle;

  // ================= VALEURS CALCULÉES =================
  Comptage get _comptage => widget.comptage;

  Color _teinte(String cle) {
    final i = widget.participants.indexWhere((p) => p.cle == cle);
    return AppColors.participants[i % AppColors.participants.length];
  }

  /// null : les cartes remplissent la place libre.
  double? get _hauteurCarte => switch (AffichageJeu.tailleCartes) {
    TailleCartes.ecran => null,
    TailleCartes.petite => AppSizes.carteComptagePetite,
    TailleCartes.moyenne => AppSizes.carteComptageMoyenne,
    TailleCartes.grande => AppSizes.carteComptageGrande,
  };

  String _lettre(ValeurCarte valeur) => lettreCarte(
    valeur,
    AffichageJeu.cartesAllemandes
        ? lettresAlemaniques
        : context.l10n.lettrescartes,
  );

  String get _texteEtat {
    final l = context.l10n;
    if (_atout == null) return l.choisiratout;
    if (_comptage.restantes > 0) return l.cartesrestantes(_comptage.restantes);
    if (_comptage.dernierPli == null) return l.quidernierpli;
    return l.comptagetermine;
  }

  // ================= ACTIONS =================
  void _choisirAtout(CouleurCarte? couleur) {
    setState(() => _atout = couleur);
    widget.onAtout(couleur);
  }

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildLettre(String lettre) => Text(
    lettre,
    style: AppTypography.bodyStrong.copyWith(color: AppColors.carteNoire),
  );

  Widget _buildPoints(int points) => Text(
    '$points',
    style: AppTypography.micro.copyWith(color: AppColors.statNeutre),
  );

  /// Carte sans image : lettre et symbole, à la taille de la carte.
  Widget _buildDessin(Carte carte, String lettre) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xxs),
    child: FittedBox(
      child: SizedBox(
        width: AppIconSize.md, // même agrandissement pour toutes les lettres
        child: Column(
          children: [
            _buildLettre(lettre),
            SymboleCouleur(carte.couleur, taille: AppIconSize.sm),
          ],
        ),
      ),
    ),
  );

  /// Figure : le haut de la carte.
  Widget _buildFigure(String image, Color? teinte) => Image.asset(
    image,
    width: double.infinity,
    fit: BoxFit.cover,
    alignment: Alignment.topCenter,
    filterQuality: FilterQuality.medium,
    // Même teinte que le fond des autres cartes distribuées
    color: teinte?.withValues(alpha: 0.35),
    colorBlendMode: BlendMode.srcATop,
  );

  Widget _buildCarte(Carte carte) {
    final proprietaire = _comptage.proprietaire(carte);
    final teinte = proprietaire == null ? null : _teinte(proprietaire);
    final points = carte.valeur.points(atout: carte.couleur == _atout);
    final lettre = _lettre(carte.valeur);
    final image = imageCarte(carte, allemandes: AffichageJeu.cartesAllemandes);
    return Semantics(
      button: true,
      selected: proprietaire != null,
      label: '${nomCouleur(context.l10n, carte.couleur)} $lettre',
      excludeSemantics: true,
      child: Material(
        // Fond blanc teinté : les symboles restent lisibles
        color: teinte == null
            ? AppColors.blanc
            : Color.lerp(AppColors.blanc, teinte, 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(
            color: teinte ?? AppColors.bordureNeutre,
            width: teinte == null ? 1 : 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _comptage.basculer(carte, _choisi)),
          child: Column(
            children: [
              Expanded(
                child: image == null
                    ? _buildDessin(carte, lettre)
                    : _buildFigure(image, teinte),
              ),
              // Même hauteur et même taille sur toutes les cartes
              _buildPoints(points),
              const SizedBox(height: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLigne(CouleurCarte couleur) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final valeur in ValeurCarte.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: _buildCarte((couleur: couleur, valeur: valeur)),
            ),
          ),
      ],
    ),
  );

  Widget _buildCartes() {
    final hauteur = _hauteurCarte;
    return Column(
      children: [
        for (final couleur in CouleurCarte.values)
          if (hauteur != null)
            SizedBox(
              height: hauteur + AppSpacing.xs,
              child: _buildLigne(couleur),
            )
          else
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.carteComptageMoyenne + AppSpacing.xs,
                ),
                // Stack : le contenu ne compte pas dans la hauteur minimale
                child: Stack(
                  children: [Positioned.fill(child: _buildLigne(couleur))],
                ),
              ),
            ),
      ],
    );
  }

  /// Cartes puis équipes ; défile seulement si tout ne tient pas.
  Widget _buildContenu() => CustomScrollView(
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Column(
          children: [
            if (_hauteurCarte == null)
              Expanded(child: _buildCartes())
            else
              _buildCartes(),
            _buildParticipants(),
          ],
        ),
      ),
    ],
  );

  Widget _buildBoutonParticipant({
    required String libelle,
    required bool actif,
    required Color teinte,
    required VoidCallback? onPressed,
  }) => Expanded(
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        backgroundColor: actif ? teinte : null,
        foregroundColor: actif ? AppColors.surAccent : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(libelle, maxLines: 1, style: AppTypography.captionStrong),
      ),
    ),
  );

  /// Nombre de cartes, match, ou résultat du tour à la Pomme.
  Widget _buildDetail(String cle) {
    final l = context.l10n;
    Widget texte(String t, Color? couleur) => Text(
      t,
      style: couleur == null
          ? AppTypography.caption
          : AppTypography.captionStrong.copyWith(color: couleur),
    );
    if (widget.pomme && _comptage.complet(_atout)) {
      final cles = widget.participants.map((p) => p.cle);
      if (_comptage.meilleurs(cles, _atout).contains(cle)) {
        return texte('+1 ${l.point}', AppColors.succes);
      }
      if (_comptage.aPomme(cle, _atout)) {
        return texte('+1 ${l.pomme}', AppColors.danger);
      }
    }
    return _comptage.aMatch(cle)
        ? texte(l.annoncematch, AppColors.annonce)
        : texte(l.nombrecartes(_comptage.nombre(cle)), null);
  }

  Widget _buildParticipant(Participant p) {
    final l = context.l10n;
    final teinte = _teinte(p.cle);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: teinte, width: _choisi == p.cle ? 4 : 1),
      ),
      child: InkWell(
        onTap: () => setState(() => _choisi = p.cle),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    _choisi == p.cle
                        ? Icons.radio_button_checked
                        : Icons.circle,
                    size: AppIconSize.sm,
                    color: teinte,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      // Sans « [Invité] » : les cadres sont étroits
                      p.nom.replaceAll(RegExp(r'\s*\[.*?\]'), ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyStrong,
                    ),
                  ),
                ],
              ),
              Text(
                '${_comptage.points(p.cle, _atout)} ${l.pts}',
                style: AppTypography.score,
              ),
              _buildDetail(p.cle),
              Row(
                children: [
                  _buildBoutonParticipant(
                    libelle: l.restedescartes,
                    actif: false,
                    teinte: teinte,
                    onPressed: _comptage.restantes == 0
                        ? null
                        : () => setState(() => _comptage.donnerReste(p.cle)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _buildBoutonParticipant(
                    libelle: l.dernierpli,
                    actif: _comptage.dernierPli == p.cle,
                    teinte: teinte,
                    onPressed: () =>
                        setState(() => _comptage.basculerDernierPli(p.cle)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Deux cadres par ligne.
  Widget _buildParticipants() {
    final liste = widget.participants;
    return Column(
      children: [
        for (var i = 0; i < liste.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(child: _buildParticipant(liste[i])),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: i + 1 < liste.length
                      ? _buildParticipant(liste[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildEtat() => Text(
    _texteEtat,
    textAlign: TextAlign.center,
    style: AppTypography.bodyStrong,
  );

  Widget _buildBoutonTerminer() => SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      style: context.boutons.validerPoints,
      onPressed: _comptage.complet(_atout)
          ? () => Navigator.of(context).pop(true)
          : null,
      icon: const Icon(Icons.check, size: AppIconSize.md),
      label: Text(context.l10n.utiliserpoints, style: AppTypography.button),
    ),
  );

  /// ORDRE des blocs : déplacer une ligne pour réorganiser la page.
  @override
  Widget build(BuildContext context) {
    const petit = SizedBox(height: AppSpacing.sm);
    return Scaffold(
      appBar: BarreApp(
        context.l10n.comptageavance,
        actions: [
          IconButton(
            tooltip: context.l10n.effacer,
            icon: const Icon(Icons.delete_sweep, size: AppIconSize.lg),
            onPressed: () => setState(_comptage.effacer),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              ChoixCouleur(choisie: _atout, onChoix: _choisirAtout),
              petit,
              Expanded(child: _buildContenu()),
              _buildEtat(),
              petit,
              _buildBoutonTerminer(),
            ],
          ),
        ),
      ),
    );
  }
}
