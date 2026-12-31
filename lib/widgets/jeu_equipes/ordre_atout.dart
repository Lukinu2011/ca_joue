/// ============================================================================
/// ordre_atout.dart — Table des joueurs, suivi de l'atout et de la blind.
///
/// Contenu principal :
///  - PuceAtout / EmplacementAtout : nom du joueur qui doit faire atout.
///  - BoutonChibre : passe l'atout au coéquipier.
///  - dialogueTable() : places, équipes, sens, joueur qui fait atout et
///    objectif au lancement.
///  - dialogueBlind() : même table pour la Pomme et le Ram's, sans équipes.
///  - _animer() / _buildMouvement() : montre qui a changé de place.
///  - _DialogueTable._buildContenu() : ORDRE des blocs de la fenêtre.
///  - dialogueCompleterTable() : joueurs manquants, sans équipes.
///  - dialogueNombreJoueurs() : nombre de joueurs qui ne convient pas.
/// ============================================================================
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../models/ordre_atout.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../joueurs.dart';
import 'table_joueurs.dart';

typedef Joueurs = List<Map<String, String>>;

/// Pastille pleine : lisible sur tous les thèmes.
class PuceAtout extends StatelessWidget {
  final String nom;
  final String? message; // null : « … fait atout »
  final bool plot; // Ram's : une autre couleur que la blind

  const PuceAtout({
    super.key,
    required this.nom,
    this.message,
    this.plot = false,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: message ?? context.l10n.faitatout(nom),
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: plot ? context.couleurPlot : context.couleurAtout,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        nom,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.captionStrong.copyWith(
          color: plot ? AppColors.surAccent : context.texteAtout,
        ),
      ),
    ),
  );
}

/// Place réservée à la puce : garde sa hauteur quand c'est à l'autre équipe.
class EmplacementAtout extends StatelessWidget {
  final String? nom;
  final Alignment alignement;

  const EmplacementAtout({
    super.key,
    required this.nom,
    this.alignement = Alignment.center,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.puceAtout,
    child: nom == null
        ? null
        : Align(
            alignment: alignement,
            child: PuceAtout(nom: nom!),
          ),
  );
}

/// Petit bouton à côté des couleurs, avec son nom sous l'icône.
class BoutonChibre extends StatelessWidget {
  final VoidCallback? onPressed; // null : plus personne à qui chibrer

  const BoutonChibre({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.chibreraide,
    child: SizedBox(
      width: AppSizes.boutonChibre,
      height: AppSizes.boutonCouleur,
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.redo, size: AppIconSize.md),
              Text(context.l10n.chibrer, style: AppTypography.micro),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Un objectif vide ou nul n'est pas un objectif.
bool objectifRempli(String texte) => (int.tryParse(texte.trim()) ?? 0) > 0;

/// Choix validé dans [dialogueTable] ; `joueur` est null si personne
/// n'est désigné : l'atout (ou la blind) n'est alors pas suivi.
typedef ChoixTable = ({
  Joueurs equipe1,
  Joueurs equipe2,
  bool antiHoraire,
  Siege? joueur,
  Map<int, String> objectifs, // textes saisis, par numéro de champ
});

/// Objectif demandé au lancement. [champ] : 1, ou 2 pour l'équipe 2 (Mise).
typedef ChampObjectif = ({
  int champ,
  String libelle,
  String valeur,
  bool obligatoire,
});

/// Ajoute un joueur à une des listes, puis appelle `apres`.
typedef AjoutJoueur =
    void Function(Joueurs equipe, List<Joueurs> equipes, VoidCallback apres);

/// Fenêtre de la table. Retourne `null` si elle est annulée.
///
///  - [avecAtout] : on peut désigner le joueur qui fait atout (en partie) ;
///  - [seulementAtout] : on ne peut faire que ça (lancement, revanche) ;
///  - [onAjouter] : présent en préparation, permet d'ajouter et de retirer ;
///  - [objectifs] : champs à remplir ; vides, ils valent [objectifBase] sauf
///    s'ils sont obligatoires ;
///  - [avecTable] : false pour demander seulement les objectifs ;
///  - [changerEquipe] : cadenas ouvert dès le départ ;
///  - [blind] : Pomme, un seul groupe de joueurs (voir [dialogueBlind]) ;
///  - [plot] : avec [blind], on désigne celui qui a la carte du plot ;
///  - [avecPins] : en partie seulement (trop lent pendant la préparation).
Future<ChoixTable?> dialogueTable(
  BuildContext context, {
  required String mode, // pins à afficher
  required Joueurs equipe1,
  required Joueurs equipe2,
  required String nom1,
  required String nom2,
  required bool antiHoraire,
  bool avecAtout = true,
  bool seulementAtout = false,
  String? idAtout,
  AjoutJoueur? onAjouter,
  List<ChampObjectif> objectifs = const [],
  int objectifBase = AffichageJeu.objectifBaseInitial,
  bool avecTable = true,
  int placesMin = 4,
  bool changerEquipe = false,
  bool blind = false,
  bool plot = false,
  bool avecPins = false,
}) => showDialog<ChoixTable>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _DialogueTable(
    mode: mode,
    equipe1: equipe1,
    equipe2: equipe2,
    nom1: nom1,
    nom2: nom2,
    antiHoraire: antiHoraire,
    avecAtout: avecAtout,
    seulementAtout: seulementAtout,
    idAtout: idAtout,
    onAjouter: onAjouter,
    objectifs: objectifs,
    objectifBase: objectifBase,
    avecTable: avecTable,
    placesMin: placesMin,
    changerEquipe: changerEquipe,
    blind: blind,
    plot: plot,
    avecPins: avecPins,
  ),
);

typedef ChoixBlind = ({Joueurs joueurs, bool antiHoraire, String? idBlind});

/// Pomme et Ram's : ordre des joueurs, sens et joueur qui peut prendre la blind.
/// Retourne `null` si la fenêtre est annulée.
Future<ChoixBlind?> dialogueBlind(
  BuildContext context, {
  required String mode, // pins à afficher
  required Joueurs joueurs,
  required bool antiHoraire,
  String? idBlind,
  bool seulementBlind = false, // lancement, revanche
  bool plot = false, // Ram's : désigne celui qui a la carte du plot
  int placesMin = 3, // en préparation, places vides comprises
  bool avecPins = false,
  AjoutJoueur? onAjouter, // préparation : joueurs, sans désigner la blind
}) async {
  // Un joueur sur deux dans chaque liste : le tour de table suit leur ordre
  final choix = await dialogueTable(
    context,
    mode: mode,
    equipe1: [for (var i = 0; i < joueurs.length; i += 2) joueurs[i]],
    equipe2: [for (var i = 1; i < joueurs.length; i += 2) joueurs[i]],
    nom1: '',
    nom2: '',
    antiHoraire: antiHoraire,
    idAtout: idBlind,
    changerEquipe: true,
    blind: true,
    plot: plot,
    avecAtout: onAjouter == null,
    seulementAtout: seulementBlind,
    onAjouter: onAjouter,
    placesMin: placesMin,
    avecPins: avecPins,
  );
  if (choix == null) return null;
  Map<String, String> assis(Siege s) =>
      (s.equipe == 1 ? choix.equipe1 : choix.equipe2)[s.index];
  final places = OrdreAtout.sieges(choix.equipe1.length, choix.equipe2.length);
  final joueur = choix.joueur;
  return (
    joueurs: places.map(assis).toList(),
    antiHoraire: choix.antiHoraire,
    idBlind: joueur == null ? null : assis(joueur)['id'],
  );
}

class _DialogueTable extends StatefulWidget {
  final String mode;
  final Joueurs equipe1;
  final Joueurs equipe2;
  final String nom1;
  final String nom2;
  final bool antiHoraire;
  final bool avecAtout;
  final bool seulementAtout;
  final String? idAtout;
  final AjoutJoueur? onAjouter;
  final List<ChampObjectif> objectifs;
  final int objectifBase;
  final bool avecTable;
  final int placesMin; // en préparation, places vides comprises
  final bool changerEquipe;
  final bool blind;
  final bool plot;
  final bool avecPins;

  const _DialogueTable({
    required this.mode,
    required this.equipe1,
    required this.equipe2,
    required this.nom1,
    required this.nom2,
    required this.antiHoraire,
    required this.avecAtout,
    required this.seulementAtout,
    required this.idAtout,
    required this.onAjouter,
    required this.objectifs,
    required this.objectifBase,
    required this.avecTable,
    required this.placesMin,
    required this.changerEquipe,
    required this.blind,
    required this.plot,
    required this.avecPins,
  });

  @override
  State<_DialogueTable> createState() => _DialogueTableState();
}

class _DialogueTableState extends State<_DialogueTable> {
  // Copies : rien ne change si la fenêtre est annulée
  late final Joueurs _equipe1 = [...widget.equipe1];
  late final Joueurs _equipe2 = [...widget.equipe2];
  late bool _antiHoraire = widget.antiHoraire;
  late String? _idAtout = widget.idAtout;

  /// Toucher un joueur le désigne pour l'atout (sinon : le déplace).
  late bool _modeAtout = widget.seulementAtout || widget.avecAtout;
  late bool _changerEquipe = widget.changerEquipe;
  late final Map<int, TextEditingController> _objectifs = {
    for (final o in widget.objectifs)
      o.champ: TextEditingController(text: o.valeur),
  };
  Siege? _choisi; // premier joueur touché pour un échange

  /// Dernier changement : id du joueur -> écart avec son ancienne place.
  Map<String?, Offset> _mouvements = {};
  int _numeroMouvement = 0; // relance l'animation à chaque changement
  final Map<int, GlobalKey> _clesPlaces = {};
  static const Duration _dureeMouvement = Duration(milliseconds: 700);

  @override
  void initState() {
    super.initState();
    // Un seul choix possible : déjà fait
    if (widget.avecAtout && _petiteEquipeSeule && _designables.length == 1) {
      _idAtout ??= _joueur(_designables.single)!['id'];
    }
  }

  @override
  void dispose() {
    for (final c in _objectifs.values) {
      c.dispose();
    }
    super.dispose();
  }

  // ================= VALEURS CALCULÉES =================
  bool _manque(ChampObjectif o) =>
      o.obligatoire && !objectifRempli(_objectifs[o.champ]!.text);

  int get _total => _equipe1.length + _equipe2.length;

  Joueurs _liste(int equipe) => equipe == 1 ? _equipe1 : _equipe2;
  String _nomEquipe(int equipe) => equipe == 1 ? widget.nom1 : widget.nom2;

  /// Joueur assis, ou null si la place est libre.
  Map<String, String>? _joueur(Siege s) =>
      s.index < _liste(s.equipe).length ? _liste(s.equipe)[s.index] : null;

  Joueurs get _plusPetite =>
      _equipe2.length < _equipe1.length ? _equipe2 : _equipe1;

  List<Siege> get _occupees =>
      OrdreAtout.sieges(_equipe1.length, _equipe2.length);

  /// Joueurs qu'on peut désigner.
  List<Siege> get _designables =>
      OrdreAtout.quiFaitAtout(widget.mode, _equipe1.length, _equipe2.length);

  /// À la Mise, seule la plus petite équipe fait atout.
  bool get _petiteEquipeSeule => _designables.length < _total;

  /// Joueur désigné, s'il y en a un. À la Mise, s'il est passé dans la grande
  /// équipe, le premier de la petite prend sa place.
  Siege? get _siegeAtout => _idAtout == null
      ? null
      : _designables.where((s) => _joueur(s)!['id'] == _idAtout).firstOrNull ??
            (_petiteEquipeSeule ? _designables.first : null);

  /// Il manque le joueur désigné, et le réglage l'exige.
  bool get _designationManquante =>
      AffichageJeu.designationObligatoire &&
      widget.avecAtout &&
      widget.avecTable &&
      _total > 0 &&
      _siegeAtout == null;

  /// Places occupées, complétées par des places libres en préparation.
  List<Siege> get _places {
    var nb1 = _equipe1.length, nb2 = _equipe2.length;
    if (widget.onAjouter != null && !widget.seulementAtout) {
      while (nb1 + nb2 < widget.placesMin) {
        nb2 < nb1 ? nb2++ : nb1++;
      }
      // Cadenas ouvert : de la place pour rejoindre la plus petite équipe
      if (_changerEquipe) nb1 = nb2 = max(nb1, nb2);
    }
    return OrdreAtout.sieges(nb1, nb2);
  }

  // ================= ANIMATION =================
  /// Position dans l'app (et non sur l'écran, qui est mis à l'échelle).
  Offset _positionPlace(int place) {
    final boite = _clesPlaces[place]?.currentContext?.findRenderObject();
    return boite is RenderBox
        ? boite.localToGlobal(
            Offset.zero,
            ancestor: Overlay.of(context).context.findRenderObject(),
          )
        : Offset.zero;
  }

  /// Position de chaque joueur à l'écran, d'après l'ordre actuel des places.
  Map<String?, Offset> _positions() => {
    for (final (i, s) in _places.indexed)
      if (_joueur(s) != null) _joueur(s)!['id']: _positionPlace(i),
  };

  /// Applique [changement] ; les joueurs déplacés glissent vers leur place.
  /// [tous] : anime aussi ceux qui n'ont pas bougé (mélange).
  void _animer(VoidCallback changement, {bool tous = false}) {
    final nbPlaces = _places.length;
    final avant = _positions();
    setState(() {
      changement();
      _choisi = null;
      _numeroMouvement++;
      // La table change de forme : les anciennes positions ne valent plus rien
      if (_places.length != nbPlaces) {
        _mouvements = {};
        return;
      }
      _mouvements = {
        for (final MapEntry(key: id, value: apres) in _positions().entries)
          if (tous || avant[id] != apres) id: avant[id]! - apres,
      };
    });
  }

  // ================= LOGIQUE =================
  void _ajouter(Joueurs equipe) =>
      widget.onAjouter!(equipe, [_equipe1, _equipe2], () {
        if (!mounted) return;
        setState(() {
          _choisi = null;
          _mouvements = {};
        });
      });

  void _retirer(int equipe, int index) => setState(() {
    _liste(equipe).removeAt(index);
    _choisi = null;
    _mouvements = {};
  });

  /// Sans équipes : [place] dans l'ordre de la table. Les autres gardent leur
  /// ordre, un sur deux dans chaque liste.
  void _retirerPlace(int place) => setState(() {
    final tous = _occupees.map((s) => _joueur(s)!).toList()..removeAt(place);
    _equipe1.clear();
    _equipe2.clear();
    for (final (i, j) in tous.indexed) {
      (i.isEven ? _equipe1 : _equipe2).add(j);
    }
    _choisi = null;
    _mouvements = {};
  });

  /// Cadenas fermé : chacun reste dans son équipe, seules les places changent.
  /// Cadenas ouvert : nouvelles équipes. Les tailles sont gardées (en Mise,
  /// l'objectif dépend d'elles), sauf si l'écart dépasse un joueur.
  void _melanger() => _animer(tous: true, () {
    if (!_changerEquipe) {
      _equipe1.shuffle();
      _equipe2.shuffle();
      return;
    }
    final tous = [..._equipe1, ..._equipe2]..shuffle();
    final nb1 = (_equipe1.length - _equipe2.length).abs() <= 1
        ? _equipe1.length
        : (tous.length + 1) ~/ 2;
    _equipe1
      ..clear()
      ..addAll(tous.take(nb1));
    _equipe2
      ..clear()
      ..addAll(tous.skip(nb1));
  });

  /// Cadenas fermé : il faut au moins deux joueurs dans une même équipe.
  bool get _melangeable =>
      _changerEquipe ? _total >= 2 : max(_equipe1.length, _equipe2.length) >= 2;

  void _echanger(Siege a, Siege b) {
    final joueur = _liste(a.equipe)[a.index];
    _liste(a.equipe)[a.index] = _liste(b.equipe)[b.index];
    _liste(b.equipe)[b.index] = joueur;
  }

  /// Le joueur choisi peut s'asseoir à une place libre de l'autre équipe.
  bool _peutRejoindre(int equipe) =>
      !widget.blind &&
      _changerEquipe && _choisi != null && _choisi!.equipe != equipe;

  void _rejoindre(int equipe) => setState(() {
    final s = _choisi!;
    _liste(equipe).add(_liste(s.equipe).removeAt(s.index));
    _choisi = null;
    _mouvements = {};
  });

  void _toucher(Siege siege) {
    final premier = _choisi;
    if (_modeAtout) {
      if (!_designables.contains(siege)) return;
      // Toucher le joueur désigné l'enlève
      final id = _siegeAtout == siege ? null : _joueur(siege)!['id'];
      setState(() => _idAtout = id);
    } else if (premier != null &&
        premier != siege &&
        (_changerEquipe || premier.equipe == siege.equipe)) {
      _animer(() => _echanger(premier, siege));
    } else {
      // Autre équipe verrouillée : le joueur touché devient le premier choix
      setState(() => _choisi = premier == siege ? null : siege);
    }
  }

  void _valider() => Navigator.of(context).pop((
    equipe1: _equipe1,
    equipe2: _equipe2,
    antiHoraire: _antiHoraire,
    joueur: _siegeAtout,
    objectifs: {
      for (final MapEntry(:key, :value) in _objectifs.entries)
        key: value.text.trim(),
    },
  ));

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildChoixMode() => SegmentedButton<bool>(
    showSelectedIcon: false,
    segments: [
      ButtonSegment(
        value: false,
        icon: Icon(Icons.swap_horiz, size: AppIconSize.md),
        label: Text(context.l10n.deplacer, style: AppTypography.body),
      ),
      ButtonSegment(
        value: true,
        icon: Icon(Icons.star, size: AppIconSize.md),
        label: Text(
          widget.plot
              ? context.l10n.plot
              : widget.blind
              ? context.l10n.blind
              : context.l10n.atout,
          style: AppTypography.body,
        ),
      ),
    ],
    selected: {_modeAtout},
    onSelectionChanged: (choix) => setState(() {
      _modeAtout = choix.first;
      _choisi = null;
    }),
  );

  /// Cadenas (changer d'équipe) et mélange, au-dessus des équipes.
  Widget _buildOutils() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (!widget.blind)
        IconButton.filledTonal(
          tooltip: context.l10n.changerdequipe,
          style: context.boutons.iconeCarree,
          icon: Icon(
            _changerEquipe ? Icons.lock_open : Icons.lock,
            size: AppIconSize.md,
          ),
          onPressed: () => setState(() {
            _changerEquipe = !_changerEquipe;
            _choisi = null;
          }),
        ),
      if (!widget.blind) const SizedBox(width: AppSpacing.lg),
      IconButton.filledTonal(
        tooltip: widget.blind
            ? context.l10n.melanger
            : context.l10n.melangerlesequipes,
        style: context.boutons.iconeCarree,
        icon: Icon(Icons.shuffle, size: AppIconSize.md),
        onPressed: _melangeable ? _melanger : null,
      ),
    ],
  );

  /// Glissement depuis l'ancienne place, avec un contour vert qui s'efface.
  Widget _buildMouvement(
    Offset ecart,
    Widget Function(double reste) construire,
  ) {
    // Animations réduites dans le téléphone : seulement le contour
    final glisse = !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(_numeroMouvement),
      tween: Tween(begin: 1, end: 0),
      duration: _dureeMouvement,
      builder: (context, reste, _) {
        final trajet = Curves.easeInOutCubic.transform(reste);
        return Transform.translate(
          offset: glisse ? ecart * trajet : Offset.zero,
          child: Transform.scale(
            // Léger soulèvement au milieu du trajet
            scale: glisse ? 1 + 0.08 * sin(pi * reste) : 1,
            child: construire(reste),
          ),
        );
      },
    );
  }

  Widget _buildPlace(int place, Siege s) {
    final ecart = _mouvements[_joueur(s)?['id']];
    return KeyedSubtree(
      key: _clesPlaces.putIfAbsent(place, GlobalKey.new),
      child: ecart == null
          ? _buildSiege(s)
          : _buildMouvement(ecart, (reste) => _buildSiege(s, reste: reste)),
    );
  }

  Widget _buildSiege(Siege s, {double reste = 0}) {
    final joueur = _joueur(s);
    if (joueur == null) {
      return CadreSiege(
        bordure: AppColors.discret,
        fond: AppColors.transparent,
        onTap: () => _peutRejoindre(s.equipe)
            ? _rejoindre(s.equipe)
            : _ajouter(_liste(s.equipe)),
        haut: Icon(
          _peutRejoindre(s.equipe) ? Icons.swap_horiz : Icons.person_add,
          size: AppIconSize.md,
        ),
        nomEquipe: widget.blind ? null : _nomEquipe(s.equipe),
      );
    }
    final siege = SiegeJoueur(
      id: widget.avecPins ? joueur['id'] : null,
      mode: widget.mode,
      nom: joueur['nom'] ?? '',
      equipe: widget.blind ? 1 : s.equipe, // Pomme : même contour pour tous
      nomEquipe: widget.blind ? null : _nomEquipe(s.equipe),
      atout: widget.avecAtout && _siegeAtout == s,
      plot: widget.plot,
      choisi: _choisi == s,
      reste: reste,
      onTap: () => _toucher(s),
    );
    return _modeAtout && !_designables.contains(s)
        ? Opacity(opacity: 0.45, child: siege)
        : siege;
  }

  Widget _buildBoutonSens() => OutlinedButton.icon(
    onPressed: () => setState(() => _antiHoraire = !_antiHoraire),
    icon: Icon(
      _antiHoraire ? Icons.rotate_left : Icons.rotate_right,
      size: AppIconSize.lg,
    ),
    label: Text(
      _antiHoraire ? context.l10n.antihoraire : context.l10n.horaire,
      style: AppTypography.body,
    ),
  );

  Widget _buildBoutonAjouter() => TextButton.icon(
    onPressed: () => _ajouter(_plusPetite),
    icon: Icon(Icons.person_add, size: AppIconSize.md),
    label: Text(context.l10n.ajouterunjoueur, style: AppTypography.body),
  );

  Widget _buildTable() => DispositionTable(
    places: _places,
    construirePlace: _buildPlace,
    plateau: PlateauTable(
      child: Column(
        children: [
          _buildBoutonSens(),
          if (widget.onAjouter != null && !widget.seulementAtout)
            _buildBoutonAjouter(),
        ],
      ),
    ),
  );

  Widget _buildObjectif(ChampObjectif o) => TextField(
    controller: _objectifs[o.champ],
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    style: AppTypography.body,
    onChanged: (_) => setState(() {}), // « Valider » dépend des champs
    decoration: InputDecoration(
      isDense: true,
      labelText: o.libelle,
      // Toujours en haut : la valeur de base reste visible dans le champ
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintText: o.obligatoire ? null : '${widget.objectifBase}',
      hintStyle: AppTypography.body.copyWith(color: AppColors.discret),
      suffixText: context.l10n.pts,
      errorText: _manque(o) ? context.l10n.obligatoire : null,
    ),
  );

  Widget _buildObjectifs() => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, o) in widget.objectifs.indexed) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(child: _buildObjectif(o)),
        ],
      ],
    ),
  );

  String get _texteAide {
    final l = context.l10n;
    if (_modeAtout) {
      return [
        widget.plot
            ? l.toucherjoueurplot
            : widget.blind
            ? l.toucherjoueurblind
            : l.toucherjoueuratout,
        if (_petiteEquipeSeule) l.atoutpetiteequipe,
        if (!AffichageJeu.designationObligatoire) l.sansdesignation,
      ].join('\n');
    }
    return !widget.blind &&
            _changerEquipe && _places.length > _total
        ? l.toucherplacelibre
        : l.toucherdeuxjoueurs;
  }

  Widget _buildAide() => Text(
    _texteAide,
    textAlign: TextAlign.center,
    style: AppTypography.caption,
  );

  Widget _buildBoiteEquipe(int equipe) => Expanded(
    child: BoiteJoueurs(
      titre: _nomEquipe(equipe),
      joueurs: _liste(equipe),
      // Pas de lignes vides : la fenêtre reste courte
      lignes: min(
        AffichageJeu.joueursVisibles,
        max(1, max(_equipe1.length, _equipe2.length)),
      ),
      onRetirer: widget.onAjouter == null ? null : (i) => _retirer(equipe, i),
    ),
  );

  /// Sans équipes : une seule liste, pour retirer des joueurs.
  Widget _buildListeJoueurs() => BoiteJoueurs(
    titre: context.l10n.joueurs,
    joueurs: [for (final s in _occupees) _joueur(s)!],
    lignes: min(AffichageJeu.joueursVisibles, max(1, _total)),
    onRetirer: _retirerPlace,
  );

  Widget _buildEquipes() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildBoiteEquipe(1),
      const SizedBox(width: AppSpacing.sm),
      _buildBoiteEquipe(2),
    ],
  );

  /// ORDRE des blocs : déplacer une ligne pour réorganiser la fenêtre.
  Widget _buildContenu() {
    const petit = SizedBox(height: AppSpacing.xs);
    final complet = !widget.seulementAtout;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (complet && widget.avecAtout) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildChoixMode(),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (widget.avecTable) ...[_buildTable(), petit, _buildAide()],
        if (widget.objectifs.isNotEmpty) _buildObjectifs(),
        if (complet) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildOutils(),
          if (!widget.blind) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildEquipes(),
          ] else if (widget.onAjouter != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildListeJoueurs(),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    // Marges réduites : toute la largeur sert sur les petits téléphones
    insetPadding: const EdgeInsets.all(AppSpacing.md),
    titlePadding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.lg,
      AppSpacing.sm,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    actionsPadding: const EdgeInsets.all(AppSpacing.sm),
    title: Text(
      widget.blind
          ? widget.onAjouter != null
                ? context.l10n.joueurs
                : widget.seulementAtout
                ? (widget.plot
                      ? context.l10n.quiaplot
                      : context.l10n.quiprendblind)
                : (widget.plot
                      ? context.l10n.ordreetplot
                      : context.l10n.ordreetblind)
          : !widget.avecTable
          ? context.l10n.objectif
          : widget.seulementAtout
          ? context.l10n.quifaitatoutenpremier
          : context.l10n.equipesetatout,
      style: AppTypography.title,
    ),
    content: SizedBox(
      width: double.maxFinite,
      child: SingleChildScrollView(child: _buildContenu()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.annuler),
      ),
      FilledButton(
        onPressed: widget.objectifs.any(_manque) || _designationManquante
            ? null : _valider,
        child: Text(context.l10n.valider),
      ),
    ],
  );
}

enum ChoixNombreJoueurs { continuer, completer, changerEquipes }

/// Le nombre de joueurs ne convient pas ; `null` = annuler.
/// [equipesAChanger] : propose aussi de déplacer les joueurs.
Future<ChoixNombreJoueurs?> dialogueNombreJoueurs(
  BuildContext context, {
  required String message,
  bool equipesAChanger = false,
}) => showDialog<ChoixNombreJoueurs>(
  context: context,
  builder: (ctx) => AlertDialog(
    title: Text(ctx.l10n.nombredejoueurs),
    content: Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(),
        child: Text(ctx.l10n.annuler),
      ),
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(ChoixNombreJoueurs.continuer),
        child: Text(ctx.l10n.continuer),
      ),
      if (equipesAChanger)
        TextButton(
          onPressed: () =>
              Navigator.of(ctx).pop(ChoixNombreJoueurs.changerEquipes),
          child: Text(ctx.l10n.changerlesequipes),
        ),
      FilledButton(
        onPressed: () => Navigator.of(ctx).pop(ChoixNombreJoueurs.completer),
        child: Text(ctx.l10n.completer),
      ),
    ],
  ),
);

/// [nombre] : compléter jusqu'à ce nombre ; null : choisir les joueurs.
typedef ChoixCompleter = ({int? nombre});

/// Pomme et Ram's : pas assez de joueurs ; `null` = annuler.
Future<ChoixCompleter?> dialogueCompleterTable(
  BuildContext context, {
  required int minimum,
  required int maximum,
}) {
  var nombre = 4; // une table habituelle
  return showDialog<ChoixCompleter>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, maj) => AlertDialog(
        title: Text(ctx.l10n.nombredejoueurs),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ctx.l10n.completertable(minimum)),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  tooltip: ctx.l10n.moins,
                  onPressed: nombre > minimum ? () => maj(() => nombre--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  child: Text('$nombre', style: AppTypography.headline),
                ),
                IconButton.filledTonal(
                  tooltip: ctx.l10n.plus,
                  onPressed: nombre < maximum ? () => maj(() => nombre++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.l10n.annuler),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop((nombre: null)),
            child: Text(ctx.l10n.choisirjoueurs),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop((nombre: nombre)),
            child: Text(ctx.l10n.completer),
          ),
        ],
      ),
    ),
  );
}
