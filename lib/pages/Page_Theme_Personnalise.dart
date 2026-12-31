/// ============================================================================
/// Page_Theme_Personnalise.dart — Création / modification d'un thème.
///
/// Contenu principal :
///  - _changer() : applique une couleur à l'aperçu.
///  - _enregistrer() : sauvegarde le thème et l'active.
///  - _choisir() : ouvre le sélecteur de couleur.
///  - _ligneCouleur() / _ligneSimple() : une ligne de réglage.
///  - _buildCouleurAtout() : joueur qui fait atout.
///  - _Apercu / _cerclesScore() : rendu du thème avant enregistrement.
///  - SelecteurCouleur, _OngletHex, _OngletCarre, _OngletRvb.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../l10n/l10n_ext.dart';
import '../main.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/retour_haptique.dart';
import '../widgets/barre_app.dart';
import '../widgets/jeu_equipes/ordre_atout.dart';
import '../theme/app_dimensions.dart';

// ============================================================
//        PAGE DE CRÉATION / MODIFICATION D'UN THÈME
// ============================================================
class Page_Theme_Personnalise extends StatefulWidget {
  /// null = création d'un nouveau thème
  final ThemePerso? existant;

  /// Couleurs de départ d'un nouveau thème : celles du thème utilisé.
  final PaletteTheme depart;
  final ValueChanged<ThemeApp> onThemeChanged;

  const Page_Theme_Personnalise({
    super.key,
    this.existant,
    required this.depart,
    required this.onThemeChanged,
  });

  @override
  State<Page_Theme_Personnalise> createState() =>
      _Page_Theme_PersonnaliseState();
}

class _Page_Theme_PersonnaliseState extends State<Page_Theme_Personnalise> {
  late final TextEditingController _nomCtrl;
  late PaletteTheme _p;
  bool _nomPropose = false;

  /// Aussi la palette retrouvée avec « Réinitialiser ».
  PaletteTheme get _depart => widget.existant?.palette ?? widget.depart;

  @visibleForTesting
  PaletteTheme get paletteCourante => _p;

  @override
  void initState() {
    super.initState();
    _p = _depart;
    _nomCtrl = TextEditingController(text: widget.existant?.nom);
  }

  /// Nom proposé pour un nouveau thème (les traductions ne sont pas
  /// accessibles dans initState).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_nomPropose || widget.existant != null) return;
    _nomPropose = true;
    _nomCtrl.text = context.l10n.themenumero(themesPerso.value.length + 1);
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    super.dispose();
  }

  void _changer({
    Brightness? brightness,
    Color? fond,
    Color? appBar,
    Color? texte,
    Color? boutons,
    Color? accent,
    Color? bordure,
    Color? cerclePropre,
    bool cerclePropreAuto = false, // true = couleur déduite de l'accent
    Color? cercleAdverse,
    bool cercleAdverseAuto = false, // true = couleur déduite de l'accent
    Color? cercleFond,
    bool cercleFondAuto = false, // true = gris par défaut
    Color? atout,
    bool atoutAuto = false, // true = rose par défaut
  }) {
    final d = _depart;
    final f = fond ?? _p.fond;
    final t = texte ?? _p.texte;
    final b = boutons ?? _p.surfaceContainer;
    final a = accent ?? _p.accent;
    final o = bordure ?? _p.bordure;
    // Nuances du thème de départ tant que leur couleur d'origine est la même ;
    // sinon elles sont déduites des couleurs choisies
    Color? nuance(bool inchangee, Color valeur) => inchangee ? valeur : null;
    setState(() {
      _p = PaletteTheme.personnalisee(
        brightness: brightness ?? _p.brightness,
        fond: f,
        appBar: appBar ?? _p.appBar,
        texte: t,
        boutons: b,
        accent: a,
        bordure: o,
        primary: nuance(_memeCouleur(t, d.texte), d.primary),
        surface: nuance(
          _memeCouleur(f, d.fond) && _memeCouleur(b, d.surfaceContainer),
          d.surface,
        ),
        ombres: nuance(_memeCouleur(o, d.bordure), d.ombres),
        texteAccent: nuance(_memeCouleur(a, d.accent), d.texteAccent),
        cerclePropre: cerclePropreAuto ? null : (cerclePropre ?? _p.cerclePropre),
        cercleAdverse: cercleAdverseAuto ? null : (cercleAdverse ?? _p.cercleAdverse),
        cercleFond: cercleFondAuto ? null : (cercleFond ?? _p.cercleFond),
        atout: atoutAuto ? null : (atout ?? _p.atout),
      );
    });
  }

  Future<void> _enregistrer() async {
    final saisi = _nomCtrl.text.trim();
    final nom = saisi.isEmpty ? context.l10n.montheme : saisi;
    final liste = [...themesPerso.value];

    final String id = widget.existant?.id ??
        DateTime.now().millisecondsSinceEpoch.toString();
    final theme = ThemePerso(id: id, nom: nom, palette: _p);

    final index = liste.indexWhere((t) => t.id == id);
    if (index >= 0) {
      liste[index] = theme;
    } else {
      liste.add(theme);
    }

    themesPerso.value = liste;
    idThemePersoActif.value = id;
    await sauvegarderThemesPerso();
    widget.onThemeChanged(ThemeApp.personnalise);

    if (mounted) Navigator.of(context).pop(id);
  }

  Future<void> _choisir(String titre, Color actuelle, void Function(Color) on) async {
    final couleur = await showModalBottomSheet<Color>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SelecteurCouleur(titre: titre, initiale: actuelle),
    );
    if (couleur != null) on(couleur);
  }

  static bool _memeCouleur(Color? a, Color? b) =>
      a?.toARGB32() == b?.toARGB32();

  /// Une couleur à régler, avec un bouton pour retrouver celle de [_depart].
  /// [choix] et [base] sont null quand la couleur est automatique.
  Widget _ligneCouleur(
    String label,
    IconData icone,
    Color couleur, {
    required Color? choix,
    required Color? base,
    String? texteAuto,
    required void Function(Color) onChoisi,
    required VoidCallback onBase,
  }) {
    final l = context.l10n;
    final estBase = _memeCouleur(choix, base);
    return ListTile(
      dense: true,
      leading: Icon(icone),
      title: Text(label),
      subtitle: texteAuto == null
          ? null
          : Text(
              choix == null
                  ? texteAuto
                  : (estBase ? l.couleurdebase : l.couleurpersonnalisee),
              style: AppTypography.caption,
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!estBase)
            IconButton(
              tooltip: l.remettrecouleurdebase,
              icon: const Icon(Icons.restore),
              onPressed: onBase,
            ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: couleur,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.discret, width: 2),
            ),
          ),
        ],
      ),
      onTap: () => _choisir(label, couleur, onChoisi),
    );
  }

  /// Couleur toujours choisie (pas de mode automatique).
  Widget _ligneSimple(
    String label,
    IconData icone,
    Color Function(PaletteTheme p) lire,
    void Function(Color) appliquer,
  ) => _ligneCouleur(
    label,
    icone,
    lire(_p),
    choix: lire(_p),
    base: lire(_depart),
    onChoisi: appliquer,
    onBase: () => appliquer(lire(_depart)),
  );

  // ================= ÉLÉMENTS VISUELS =================
  /// Aperçu du thème (n'affecte pas le reste de l'application).
  List<Widget> _buildApercu() => [
    Text(context.l10n.apercu, style: AppTypography.bodyStrong),
    const SizedBox(height: AppSpacing.sm),
    _Apercu(palette: _p),
  ];

  Widget _buildNom() => TextField(
    controller: _nomCtrl,
    maxLength: 24,
    decoration: InputDecoration(
      labelText: context.l10n.nomdutheme,
      border: const OutlineInputBorder(),
    ),
  );

  Widget _buildModeSombre() => SwitchListTile(
    secondary: const Icon(Icons.dark_mode),
    title: Text(context.l10n.themeSombre),
    value: _p.brightness == Brightness.dark,
    onChanged: (sombre) {
      _changer(brightness: sombre ? Brightness.dark : Brightness.light);
      RetourHaptique.vibrer();
    },
  );

  List<Widget> _buildCouleursGenerales() {
    final l = context.l10n;
    return [
      _ligneSimple(l.fonddespages, Icons.wallpaper, (p) => p.fond,
          (c) => _changer(fond: c)),
      _ligneSimple(l.barreduhaut, Icons.web_asset, (p) => p.appBar,
          (c) => _changer(appBar: c)),
      _ligneSimple(l.texteeticones, Icons.text_fields, (p) => p.texte,
          (c) => _changer(texte: c)),
      _ligneSimple(l.boutonsetcartes, Icons.smart_button, (p) => p.surfaceContainer,
          (c) => _changer(boutons: c)),
      _ligneSimple(l.elementselectionne, Icons.check_circle, (p) => p.accent,
          (c) => _changer(accent: c)),
    ];
  }

  /// Cercles de score : automatiques (déduits de l'accent) ou choisis.
  List<Widget> _buildCouleursCercles() {
    final l = context.l10n;
    return [
      _ligneCouleur(
        l.cercleequipe,
        Icons.donut_small,
        _p.cerclePropreEffectif,
        choix: _p.cerclePropre,
        base: _depart.cerclePropre,
        texteAuto: l.autoaccent,
        onChoisi: (c) => _changer(cerclePropre: c),
        onBase: () =>
            _changer(cerclePropre: _depart.cerclePropre, cerclePropreAuto: _depart.cerclePropre == null),
      ),
      _ligneCouleur(
        l.cercleadversaire,
        Icons.donut_large,
        _p.cercleAdverseEffectif,
        choix: _p.cercleAdverse,
        base: _depart.cercleAdverse,
        texteAuto: l.autooppose,
        onChoisi: (c) => _changer(cercleAdverse: c),
        onBase: () =>
            _changer(cercleAdverse: _depart.cercleAdverse, cercleAdverseAuto: _depart.cercleAdverse == null),
      ),
      _ligneCouleur(
        l.fonddescercles,
        Icons.circle_outlined,
        _p.cercleFondEffectif,
        choix: _p.cercleFond,
        base: _depart.cercleFond,
        texteAuto: l.autogris,
        onChoisi: (c) => _changer(cercleFond: c),
        onBase: () =>
            _changer(cercleFond: _depart.cercleFond, cercleFondAuto: _depart.cercleFond == null),
      ),
    ];
  }

  Widget _buildCouleurAtout() => _ligneCouleur(
    context.l10n.joueuratout,
    Icons.star,
    _p.atoutEffectif,
    choix: _p.atout,
    base: _depart.atout,
    texteAuto: context.l10n.autorose,
    onChoisi: (c) => _changer(atout: c),
    onBase: () =>
        _changer(atout: _depart.atout, atoutAuto: _depart.atout == null),
  );

  Widget _buildBordures() => _ligneSimple(
    context.l10n.bordures,
    Icons.border_style,
    (p) => p.bordure,
    (c) => _changer(bordure: c),
  );

  Widget _buildBoutonEnregistrer() => FilledButton.icon(
    icon: const Icon(Icons.save),
    label: Text(context.l10n.enregistrer),
    onPressed: _enregistrer,
  );

  Widget _buildBoutonReinitialiser() => TextButton.icon(
    icon: const Icon(Icons.restore),
    label: Text(context.l10n.reinitialisercouleurs),
    onPressed: () => setState(() => _p = _depart),
  );

  /// ORDRE des blocs : déplacer une ligne pour réorganiser la page.
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(
      widget.existant == null
          ? context.l10n.nouveautheme
          : context.l10n.modifiertheme,
    ),
    body: SafeArea(top: false, child: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        ..._buildApercu(),
        const SizedBox(height: AppSpacing.lg),
        _buildNom(),
        _buildModeSombre(),
        const Divider(),
        ..._buildCouleursGenerales(),
        ..._buildCouleursCercles(),
        _buildCouleurAtout(),
        _buildBordures(),
        const SizedBox(height: AppSpacing.lg),
        _buildBoutonEnregistrer(),
        const SizedBox(height: AppSpacing.sm),
        _buildBoutonReinitialiser(),
      ],
    )),
  );
}

// ============================================================
//                         APERÇU
// ============================================================
/// Mini-écran dessiné avec la palette en cours de création.
class _Apercu extends StatelessWidget {
  final PaletteTheme palette;
  const _Apercu({required this.palette});

  // Cercle de score : anneau du dessous = avancement de l'adversaire,
  // anneau du dessus = avancement de l'équipe (comme dans les parties).
  Widget _cerclesScore(
    PaletteTheme p,
    String libelle, {
    required double propre,
    required double adverse,
    required String score,
  }) {
    const double rayon = 32;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            CircularPercentIndicator(
              percent: adverse,
              radius: rayon,
              lineWidth: 11,
              progressColor: p.cercleAdverseEffectif,
              backgroundColor: p.cercleFondEffectif,
            ),
            CircularPercentIndicator(
              percent: propre,
              radius: rayon,
              lineWidth: 11,
              progressColor: p.cerclePropreEffectif,
              backgroundColor: AppColors.transparent,
              center: Text(
                score,
                style: TextStyle(
                  color: p.texte,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(libelle, style: AppTypography.caption.copyWith(color: p.texte)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Theme(
      data: construireTheme(p),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: p.bordure),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Material(
            color: p.fond,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Fausse barre du haut
                Container(
                  width: double.infinity,
                  color: p.appBar,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_back, color: p.texte),
                      const SizedBox(width: 10),
                      Text(
                        context.l10n.joueurs,
                        style: AppTypography.title.copyWith(color: p.texte),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: p.accent,
                            child: Text(
                              'LL',
                              style: TextStyle(color: p.texteAccent),
                            ),
                          ),
                          title: Text(
                            'Luka Läderach',
                            style: TextStyle(
                              color: p.texte,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: Icon(Icons.edit, color: p.texte),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () {},
                            child: Text(context.l10n.apercubouton),
                          ),
                          FilledButton(
                            onPressed: () {},
                            child: Text(context.l10n.valider),
                          ),
                          OutlinedButton(
                            onPressed: () {},
                            child: Text(context.l10n.apercubordure),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<int>(
                        segments: [
                          ButtonSegment(value: 0, label: Text(context.l10n.apercuchoisi)),
                          ButtonSegment(value: 1, label: Text(context.l10n.apercuautre)),
                        ],
                        selected: const {0},
                        onSelectionChanged: (_) {},
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _cerclesScore(p, context.l10n.equipe1, propre: 0.45, adverse: 0.7, score: '450'),
                          _cerclesScore(p, context.l10n.equipe2, propre: 0.7, adverse: 0.45, score: '700'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // Même puce que dans les parties
                      PuceAtout(nom: context.l10n.faitatout('Luka')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
//        SÉLECTEUR DE COULEUR (3 méthodes, onglets)
//   1) Code hexadécimal  2) Carré + teinte  3) Curseurs RVB
// ============================================================
class SelecteurCouleur extends StatefulWidget {
  final String titre;
  final Color initiale;

  const SelecteurCouleur({
    super.key,
    required this.titre,
    required this.initiale,
  });

  @override
  State<SelecteurCouleur> createState() => _SelecteurCouleurState();
}

class _SelecteurCouleurState extends State<SelecteurCouleur> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initiale);
  }

  Color get _couleur => _hsv.toColor();

  /// Met à jour depuis une couleur RVB / hex en gardant la teinte quand la
  /// couleur est grise ou noire (sinon le curseur de teinte sauterait).
  void _depuisCouleur(Color c) {
    final n = HSVColor.fromColor(c);
    setState(() {
      if (n.saturation == 0 || n.value == 0) {
        _hsv = _hsv.withSaturation(n.saturation).withValue(n.value);
      } else {
        _hsv = n;
      }
    });
  }

  static String hex(Color c) =>
      c.toARGB32().toRadixString(16).substring(2).toUpperCase();

  @override
  Widget build(BuildContext context) {
    final c = _couleur;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: SingleChildScrollView(
        child: DefaultTabController(
          length: 3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.titre,
                style: AppTypography.title,
              ),
              const SizedBox(height: 10),

              // Couleur actuelle (à gauche) et nouvelle (à droite)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: widget.initiale,
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(10),
                        ),
                        border: Border.all(color: AppColors.discret),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        context.l10n.avant,
                        style: TextStyle(
                          color: widget.initiale.computeLuminance() > 0.5
                              ? AppColors.noir
                              : AppColors.blanc,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(10),
                        ),
                        border: Border.all(color: AppColors.discret),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '#${hex(c)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: c.computeLuminance() > 0.5
                              ? AppColors.noir
                              : AppColors.blanc,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              TabBar(
                tabs: [
                  Tab(text: context.l10n.onglethex),
                  Tab(text: context.l10n.ongletcarre),
                  Tab(text: context.l10n.ongletrvb),
                ],
              ),
              SizedBox(
                height: 270,
                child: TabBarView(
                  // Pas de balayage : il gênerait le glissé dans le carré
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _OngletHex(couleur: c, onChange: _depuisCouleur),
                    _OngletCarre(
                      hsv: _hsv,
                      onChange: (h) => setState(() => _hsv = h),
                    ),
                    _OngletRvb(couleur: c, onChange: _depuisCouleur),
                  ],
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(context.l10n.annuler),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(_couleur),
                      child: Text(context.l10n.choisir),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Méthode 1 : code hexadécimal ----------
class _OngletHex extends StatefulWidget {
  final Color couleur;
  final ValueChanged<Color> onChange;
  const _OngletHex({required this.couleur, required this.onChange});

  @override
  State<_OngletHex> createState() => _OngletHexState();
}

class _OngletHexState extends State<_OngletHex> {
  late final TextEditingController _ctrl;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _SelecteurCouleurState.hex(widget.couleur));
  }

  @override
  void didUpdateWidget(covariant _OngletHex old) {
    super.didUpdateWidget(old);
    // Synchronise le champ quand la couleur change depuis un autre onglet
    if (!_focus.hasFocus) {
      _ctrl.text = _SelecteurCouleurState.hex(widget.couleur);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valide = _ctrl.text.length == 6;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            focusNode: _focus,
            maxLength: 6,
            textCapitalization: TextCapitalization.characters,
            keyboardType: TextInputType.visiblePassword, // clavier simple
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
            ],
            decoration: InputDecoration(
              labelText: context.l10n.codehexadecimal,
              prefixText: '#',
              border: const OutlineInputBorder(),
              errorText: valide ? null : context.l10n.erreurhex,
            ),
            onChanged: (t) {
              setState(() {});
              if (t.length == 6) {
                widget.onChange(Color(int.parse('FF$t', radix: 16)));
              }
            },
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.exemplehex,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

// ---------- Méthode 2 : carré saturation / luminosité + teinte ----------
class _OngletCarre extends StatelessWidget {
  final HSVColor hsv;
  final ValueChanged<HSVColor> onChange;
  const _OngletCarre({required this.hsv, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          const hCarre = 190.0;
          const hBarre = 28.0;

          void majCarre(Offset o) {
            final s = (o.dx / w).clamp(0.0, 1.0).toDouble();
            final v = 1 - (o.dy / hCarre).clamp(0.0, 1.0).toDouble();
            onChange(hsv.withSaturation(s).withValue(v));
          }

          void majTeinte(Offset o) {
            final t = (o.dx / w).clamp(0.0, 1.0).toDouble() * 360;
            onChange(hsv.withHue(t));
          }

          final teinteUnie = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor();

          Widget curseur(Color remplissage) => Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: remplissage,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.blanc, width: 3),
              boxShadow: const [
                BoxShadow(color: AppColors.ombreForte, blurRadius: 3),
              ],
            ),
          );

          return Column(
            children: [
              // Carré : x = saturation, y = luminosité
              GestureDetector(
                onPanDown: (d) => majCarre(d.localPosition),
                onPanUpdate: (d) => majCarre(d.localPosition),
                child: SizedBox(
                  width: w,
                  height: hCarre,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              colors: [AppColors.blanc, teinteUnie],
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [AppColors.transparent, AppColors.noir],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: hsv.saturation * w - 11,
                        top: (1 - hsv.value) * hCarre - 11,
                        child: curseur(hsv.toColor()),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Curseur de teinte (arc-en-ciel)
              GestureDetector(
                onPanDown: (d) => majTeinte(d.localPosition),
                onPanUpdate: (d) => majTeinte(d.localPosition),
                child: SizedBox(
                  width: w,
                  height: hBarre,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(hBarre / 2),
                            gradient: LinearGradient(
                              colors: [
                                for (int i = 0; i <= 6; i++)
                                  HSVColor.fromAHSV(1, i * 60.0, 1, 1)
                                      .toColor(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: hsv.hue / 360 * w - 11,
                        top: (hBarre - 22) / 2,
                        child: curseur(teinteUnie),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------- Méthode 3 : 3 curseurs rouge / vert / bleu ----------
class _OngletRvb extends StatelessWidget {
  final Color couleur;
  final ValueChanged<Color> onChange;
  const _OngletRvb({required this.couleur, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final r = (couleur.r * 255).round();
    final v = (couleur.g * 255).round();
    final b = (couleur.b * 255).round();

    Widget curseur(String lettre, int valeur, Color teinte, Color Function(int) maj) {
      return Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(lettre, style: AppTypography.bodyStrong),
          ),
          Expanded(
            child: Slider(
              value: valeur.toDouble(),
              min: 0,
              max: 255,
              divisions: 255,
              activeColor: teinte,
              onChanged: (x) => onChange(maj(x.round())),
            ),
          ),
          SizedBox(width: 32, child: Text('$valeur', textAlign: TextAlign.end)),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          curseur('R', r, AppColors.canalRouge, (x) => Color.fromARGB(255, x, v, b)),
          curseur('V', v, AppColors.canalVert, (x) => Color.fromARGB(255, r, x, b)),
          curseur('B', b, AppColors.canalBleu, (x) => Color.fromARGB(255, r, v, x)),
        ],
      ),
    );
  }
}