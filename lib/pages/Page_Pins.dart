/// ============================================================================
/// Page_Pins.dart — Tous les pins d'un joueur, obtenus ou non.
///
/// Contenu principal :
///  - _basculer() : pin affiché en premier à côté du nom, ou non.
///  - _buildEntete() : nombre de pins et aide.
///  - _buildGroupe() / _buildRangee() : pins par jeu, trois par ligne.
///  - _buildPin() : médaille, nom, condition et avancée ; un pin secret pas
///    encore obtenu n'est qu'une silhouette.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../calcul_pins.dart';
import '../compte_joueur.dart';
import '../gestionnaire_comptes.dart';
import '../l10n/l10n_ext.dart';
import '../models/pins.dart';
import '../models/textes_pins.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../widgets/barre_app.dart';
import '../widgets/icone_pomme.dart';
import '../widgets/medaille_pin.dart';

class Page_Pins extends StatefulWidget {
  final CompteJoueur compte;

  const Page_Pins({super.key, required this.compte});

  @override
  State<Page_Pins> createState() => _Page_PinsState();
}

class _Page_PinsState extends State<Page_Pins> {
  static const int _parLigne = 3;

  late final Map<String, int> _valeurs = CalculPins.valeurs(widget.compte.id);
  late List<String> _choisis = [...widget.compte.pinsChoisis];

  int _valeur(Pin pin) => _valeurs[pin.id] ?? 0;
  String _texteValeur(Pin pin, int valeur) => pin.texteValeur(
    valeur,
    virgule: context.l10n.localeName == 'en' ? '.' : ',',
  );

  bool _obtenu(Pin pin) => pin.obtenu(_valeur(pin));

  Future<void> _basculer(Pin pin) async {
    // Relu : ne contient que ce qui doit être enregistré
    final compte = GestionComptes.trouverJoueurParId(widget.compte.id);
    if (compte == null) return;
    setState(() {
      _choisis = _choisis.contains(pin.id)
          ? [for (final c in _choisis) if (c != pin.id) c]
          : [..._choisis, pin.id];
    });
    compte.pinsChoisis = _choisis;
    await GestionComptes.sauvegarderCompte(compte);
  }

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildEntete() => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Column(
      children: [
        Text(
          context.l10n.pinsobtenus(
            pinsDisponibles.where(_obtenu).length,
            pinsDisponibles.length,
          ),
          textAlign: TextAlign.center,
          style: AppTypography.headline,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          context.l10n.pinsaide,
          textAlign: TextAlign.center,
          style: AppTypography.caption,
        ),
      ],
    ),
  );

  Widget _buildMedaille(Pin pin) => Stack(
    clipBehavior: Clip.none,
    children: [
      MedaillePin(
        pin: pin,
        niveau: pin.niveau(_valeur(pin)),
        obtenu: _obtenu(pin),
        taille: AppIconSize.pinGrand,
      ),
      if (_choisis.contains(pin.id) && _obtenu(pin))
        Positioned(
          top: 0,
          right: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: AppColors.succes,
              size: AppIconSize.md,
              semanticLabel: context.l10n.pinchoisi,
            ),
          ),
        ),
    ],
  );

  String _texteNiveau(Pin pin) {
    final l = context.l10n;
    if (pin.rarete case final rarete?) return nomRarete(l, rarete);
    final niveau = pin.niveau(_valeur(pin));
    return niveau == null ? '' : nomNiveau(l, niveau);
  }

  /// Barre jusqu'au prochain palier ; rien si tout est atteint.
  Widget _buildAvancee(Pin pin) {
    final valeur = _valeur(pin);
    final prochain = pin.prochainPalier(valeur);
    if (prochain == null) {
      return Text(
        pin.sansNiveau ? '' : context.l10n.niveaumaximum,
        textAlign: TextAlign.center,
        style: AppTypography.captionStrong,
      );
    }
    return Column(
      children: [
        LinearProgressIndicator(
          value: (valeur / prochain).clamp(0.0, 1.0),
          minHeight: AppSpacing.xs,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          backgroundColor: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest,
        ),
        const SizedBox(height: AppSpacing.xxs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${_texteValeur(pin, valeur)} / ${_texteValeur(pin, prochain)}',
            style: AppTypography.caption,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTextes(Pin pin) {
    if (pin.secret && !_obtenu(pin)) {
      return [
        Semantics(
          label: context.l10n.pinsecret,
          excludeSemantics: true,
          child: const Text('???', style: AppTypography.bodyStrong),
        ),
      ];
    }
    final niveau = _texteNiveau(pin);
    return [
      Text(
        nomPin(context.l10n, pin),
        textAlign: TextAlign.center,
        style: AppTypography.bodyStrong,
      ),
      if (niveau.isNotEmpty)
        Text(
          niveau,
          textAlign: TextAlign.center,
          style: AppTypography.captionStrong.copyWith(
            color: AppColors.texteSecondaire,
          ),
        ),
      TextePomme(
        aidePin(context.l10n, pin),
        textAlign: TextAlign.center,
        style: AppTypography.caption,
      ),
      const SizedBox(height: AppSpacing.xs),
      _buildAvancee(pin),
    ];
  }

  Widget _buildPin(Pin pin) => InkWell(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    onTap: _obtenu(pin) ? () => _basculer(pin) : null,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Column(
        children: [
          _buildMedaille(pin),
          const SizedBox(height: AppSpacing.xs),
          ..._buildTextes(pin),
        ],
      ),
    ),
  );

  Widget _buildRangee(List<Pin> pins) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _parLigne; i++)
          Expanded(
            child: i < pins.length
                ? _buildPin(pins[i])
                : const SizedBox.shrink(),
          ),
      ],
    ),
  );

  List<Widget> _buildGroupe(GroupePin groupe) {
    final pins = [
      for (final p in pinsDisponibles)
        if (p.groupe == groupe) p,
    ];
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Semantics(
          header: true,
          child: Text(
            '${nomGroupe(context.l10n, groupe)}'
            ' (${pins.where(_obtenu).length}/${pins.length})',
            style: AppTypography.title,
          ),
        ),
      ),
      for (var i = 0; i < pins.length; i += _parLigne)
        _buildRangee(pins.skip(i).take(_parLigne).toList()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final compte = widget.compte;
    final blocs = [
      _buildEntete(),
      for (final g in GroupePin.values) ..._buildGroupe(g),
    ];
    return Scaffold(
      appBar: BarreApp(
        context.l10n.pinsde('${compte.prenom} ${compte.nom}'.trim()),
      ),
      body: SafeArea(top: false, child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: blocs.length,
        itemBuilder: (_, i) => blocs[i],
      )),
    );
  }
}
