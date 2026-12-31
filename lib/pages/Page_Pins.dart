/// ============================================================================
/// Page_Pins.dart — Tous les pins d'un joueur, obtenus ou non.
///
/// Contenu principal :
///  - _basculer() : pin affiché en premier à côté du nom, ou non.
///  - _buildEntete() : nombre de pins et aide ; _buildRecherche().
///  - _buildGroupe() / _buildRangee() : pins par jeu, trois par ligne.
///  - _buildPin() : case de taille fixe (médaille, nom, barre, avancée).
///  - _ouvrirPin() : description, et choix de l'afficher à côté du nom ; un
///    pin secret pas encore obtenu n'est qu'une silhouette.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../calcul_pins.dart';
import '../compte_joueur.dart';
import '../gestionnaire_comptes.dart';
import '../l10n/l10n_ext.dart';
import '../models/pins.dart';
import '../models/recherche.dart';
import '../models/textes_pins.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../widgets/barre_app.dart';
import '../widgets/champ_recherche.dart';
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
  String _recherche = '';

  int _valeur(Pin pin) => _valeurs[pin.id] ?? 0;
  String _texteValeur(Pin pin, int valeur) => pin.texteValeur(
    valeur,
    virgule: context.l10n.localeName == 'en' ? '.' : ',',
  );

  bool _obtenu(Pin pin) => pin.obtenu(_valeur(pin));

  /// Pin secret pas encore obtenu : rien ne doit le dévoiler.
  bool _cache(Pin pin) => pin.secret && !_obtenu(pin);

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

  Widget _buildRecherche() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.xs,
    ),
    child: ChampRecherche(
      indice: context.l10n.rechercherpin,
      onChanged: (v) => setState(() => _recherche = v),
    ),
  );

  Widget _buildMedaille(Pin pin, double taille) => Stack(
    clipBehavior: Clip.none,
    children: [
      // La médaille annonce son nom aux lecteurs d'écran
      ExcludeSemantics(
        excluding: _cache(pin),
        child: MedaillePin(
          pin: pin,
          niveau: pin.niveau(_valeur(pin)),
          obtenu: _obtenu(pin),
          taille: taille,
        ),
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

  String _nom(Pin pin) => _cache(pin) ? '???' : nomPin(context.l10n, pin);

  String _texteNiveau(Pin pin) {
    final l = context.l10n;
    if (pin.rarete case final rarete?) return nomRarete(l, rarete);
    final niveau = pin.niveau(_valeur(pin));
    return niveau == null ? '' : nomNiveau(l, niveau);
  }

  /// « 3 / 5 » ; au dernier niveau, le total. Rien pour un secret caché.
  String _texteAvancee(Pin pin) {
    if (_cache(pin)) return '';
    final valeur = _valeur(pin);
    final prochain = pin.prochainPalier(valeur);
    if (prochain != null) {
      return '${_texteValeur(pin, valeur)}/${_texteValeur(pin, prochain)}';
    }
    final total = _texteValeur(
      pin,
      pin.sansNiveau ? pin.paliers.single : valeur,
    );
    return pin.sansNiveau ? '$total/$total' : total;
  }

  /// Barre jusqu'au prochain palier, pleine si tout est atteint.
  Widget _buildAvancee(Pin pin) {
    final valeur = _valeur(pin);
    final prochain = pin.prochainPalier(valeur);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: _cache(pin)
              ? 0
              : prochain == null
              ? 1
              : (valeur / prochain).clamp(0.0, 1.0),
          minHeight: AppSizes.barrePin,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          color: Theme.of(context).colorScheme.secondary,
          backgroundColor: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest,
        ),
        const SizedBox(height: AppSpacing.xxs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(_texteAvancee(pin), style: AppTypography.caption),
        ),
      ],
    );
  }

  /// Toujours la place de deux lignes : les barres restent alignées.
  Widget _buildNom(Pin pin) {
    const style = AppTypography.bodyStrong;
    return SizedBox(
      height:
          MediaQuery.textScalerOf(context).scale(style.fontSize!) *
          style.height! *
          2,
      child: Text(
        _nom(pin),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }

  Widget _buildPin(Pin pin) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => _ouvrirPin(pin),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            _buildMedaille(pin, AppIconSize.pinGrand),
            const SizedBox(height: AppSpacing.xs),
            _buildNom(pin),
            const SizedBox(height: AppSpacing.xs),
            _buildAvancee(pin),
          ],
        ),
      ),
    ),
  );

  // ================= DESCRIPTION =================
  Widget _buildDescription(Pin pin) {
    final cache = _cache(pin);
    final niveau = cache ? '' : _texteNiveau(pin);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildMedaille(pin, AppIconSize.pinFenetre),
        const SizedBox(height: AppSpacing.md),
        Text(
          _nom(pin),
          textAlign: TextAlign.center,
          style: AppTypography.headline,
        ),
        if (niveau.isNotEmpty)
          Text(
            niveau,
            style: AppTypography.captionStrong.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        TextePomme(
          cache ? context.l10n.pinsecret : aidePin(context.l10n, pin),
          textAlign: TextAlign.center,
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildAvancee(pin),
      ],
    );
  }

  Widget _buildBoutonChoix(Pin pin, StateSetter rafraichir) {
    final choisi = _choisis.contains(pin.id);
    void changer() {
      _basculer(pin);
      rafraichir(() {});
    }

    final texte = Text(
      choisi ? context.l10n.retirerpin : context.l10n.afficherpin,
      textAlign: TextAlign.center,
    );
    return choisi
        ? ElevatedButton(onPressed: changer, child: texte)
        : FilledButton(onPressed: changer, child: texte);
  }

  void _ouvrirPin(Pin pin) => showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, rafraichir) => AlertDialog(
        content: SingleChildScrollView(child: _buildDescription(pin)),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowAlignment: OverflowBarAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.l10n.fermer),
          ),
          if (_obtenu(pin)) _buildBoutonChoix(pin, rafraichir),
        ],
      ),
    ),
  );

  // ================= LISTE =================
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

  /// Un secret pas obtenu ne se trouve pas : la recherche le dévoilerait.
  bool _trouve(Pin pin) =>
      _recherche.trim().isEmpty ||
      (!_cache(pin) &&
          correspond(_recherche, [
            nomPin(context.l10n, pin),
            aidePin(context.l10n, pin),
          ]));

  List<Widget> _buildGroupe(GroupePin groupe) {
    final tous = [
      for (final p in pinsDisponibles)
        if (p.groupe == groupe) p,
    ];
    final pins = tous.where(_trouve).toList();
    if (pins.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Semantics(
          header: true,
          child: Text(
            '${nomGroupe(context.l10n, groupe)}'
            ' (${tous.where(_obtenu).length}/${tous.length})',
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
    final groupes = [for (final g in GroupePin.values) ..._buildGroupe(g)];
    final blocs = [
      if (_recherche.trim().isEmpty) _buildEntete(),
      ...groupes,
      if (groupes.isEmpty)
        Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            context.l10n.aucunpin,
            textAlign: TextAlign.center,
            style: AppTypography.body,
          ),
        ),
    ];
    return Scaffold(
      appBar: BarreApp(
        context.l10n.pinsde('${compte.prenom} ${compte.nom}'.trim()),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildRecherche(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: blocs.length,
                itemBuilder: (_, i) => blocs[i],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
