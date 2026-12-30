/// ============================================================================
/// etat_config_equipes.dart — Préparation d'une partie en équipes (Jass, Mise).
///
/// Contenu principal :
///  - construireChampsNomsEquipes() : noms des deux équipes.
///  - construireEquipes() : les deux boîtes de joueurs (+ « Mélanger »).
///  - construireBoutonMelanger() / melangerEquipes()
///  - construireBoutonTable() / _ouvrirTable() : joueurs autour de la table.
///  - avantDeCommencer() : nombre de joueurs, puis qui fait atout.
///  - petiteEquipe / objectifPour() / _objectifsADemander() : objectifs.
///  - _completerEquipes() : ajoute les invités manquants.
///  - lignesResume() / encadreResume() : résumé d'une configuration.
///  - construireElements() : ORDRE des blocs à l'écran.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../models/ordre_atout.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../widgets/jeu_equipes/ordre_atout.dart';
import '../../widgets/joueurs.dart';
import 'etat_config_partie.dart';

abstract class EtatConfigEquipes<T extends StatefulWidget>
    extends EtatConfigPartie<T> {
  List<Map<String, String>> equipe1 = [];
  List<Map<String, String>> equipe2 = [];
  bool atoutAntiHoraire = false;

  /// Choisi au lancement ; null = la partie ne suit pas l'atout.
  OrdreAtout? atout;
  String? _idAtout; // joueur désigné au lancement
  final TextEditingController nomEquipe1 = TextEditingController();
  final TextEditingController nomEquipe2 = TextEditingController();

  /// Champ(s) d'objectif propre(s) au mode.
  Widget construireChampsObjectif();
  Map<String, dynamic> donneesObjectif();

  /// Un champ commun, ou un par équipe (équipe 1 puis 2).
  List<TextEditingController> get champsObjectif;
  void appliquerObjectif(Map<String, dynamic> data);
  List<String> lignesObjectif(Map<String, dynamic> data);
  bool get avecMelange => false;

  @override
  List<List<Map<String, String>>> get listesJoueurs => [equipe1, equipe2];

  @override
  void dispose() {
    nomEquipe1.dispose();
    nomEquipe2.dispose();
    super.dispose();
  }

  @override
  Map<String, dynamic> donneesSpecifiques() => {
    ...donneesObjectif(),
    'nomequipe1': nomEquipe1.text.trim(),
    'nomequipe2': nomEquipe2.text.trim(),
    'joueurequipe1': equipe1,
    'joueurequipe2': equipe2,
    if (atoutAntiHoraire) 'atoutAntiHoraire': true,
  };

  @override
  void appliquerSpecifiques(Map<String, dynamic> data) {
    appliquerObjectif(data);
    nomEquipe1.text = data['nomequipe1'] ?? '';
    nomEquipe2.text = data['nomequipe2'] ?? '';
    equipe1 = traiterJoueurs(data['joueurequipe1']);
    equipe2 = traiterJoueurs(data['joueurequipe2']);
    atoutAntiHoraire = data['atoutAntiHoraire'] == true;
  }

  @override
  List<String> lignesResume(Map<String, dynamic> data) =>
      resumeEquipes(context.l10n, data);

  @override
  String encadreResume(Map<String, dynamic> data) =>
      lignesObjectif(data).join('\n');

  // ================= ATOUT =================
  String _nomOuDefaut(TextEditingController nom, String defaut) =>
      nom.text.trim().isEmpty ? defaut : nom.text.trim();
  String get _nomAffiche1 => _nomOuDefaut(nomEquipe1, context.l10n.equipe1);
  String get _nomAffiche2 => _nomOuDefaut(nomEquipe2, context.l10n.equipe2);

  String get _messageNombreJoueurs {
    final l = context.l10n;
    final mise = mode == 'mise';
    if (equipe1.length + equipe2.length >= OrdreAtout.minimum(mode)) {
      return mise ? l.nombredejoueursmise : l.nombredejoueursjass;
    }
    return [
      mise ? l.joueursminimummise : l.joueursminimumjass,
      // Un contre un au Jass : l'atout peut quand même être suivi
      if (!OrdreAtout.possible(mode, equipe1.length, equipe2.length))
        l.continuersanssuivi,
    ].join('\n\n');
  }

  /// Ajoute des invités dans la plus petite équipe jusqu'au bon nombre.
  void _completerEquipes() {
    final l = context.l10n;
    final instant = DateTime.now().millisecondsSinceEpoch;
    setState(() {
      while (OrdreAtout.nombreInvalide(mode, equipe1.length, equipe2.length)) {
        final numero = equipe1.length + equipe2.length + 1;
        (equipe2.length < equipe1.length ? equipe2 : equipe1).add({
          'id': 'invite_${instant}_$numero',
          'nom': '${l.joueur} $numero [${l.invite}]',
        });
      }
    });
  }

  // ================= OBJECTIF =================
  /// Mise : équipe qui a le moins de joueurs ; son objectif est obligatoire.
  int? get petiteEquipe =>
      champsObjectif.length < 2 || equipe1.length == equipe2.length
      ? null
      : (equipe1.length < equipe2.length ? 1 : 2);

  /// Objectif envoyé à la partie : la valeur de base s'il est vide.
  String objectifPour(TextEditingController champ) => objectifRempli(champ.text)
      ? champ.text.trim()
      : '${AffichageJeu.objectifBase(mode)}';

  /// Exemple affiché dans un champ vide de la page.
  String indiceObjectif(int champ) => petiteEquipe == champ
      ? context.l10n.obligatoire
      : '${AffichageJeu.objectifBase(mode)}';

  /// Objectifs à demander au lancement. Sans la fenêtre de l'atout, seulement
  /// celui qui est obligatoire et encore vide.
  List<ChampObjectif> _objectifsADemander({required bool avecAtout}) => [
    for (final (i, c) in champsObjectif.indexed)
      if (avecAtout
          ? switch (AffichageJeu.saisieObjectif) {
              AffichageNom.actif => true,
              AffichageNom.desactive => petiteEquipe == i + 1,
              AffichageNom.auto => !objectifRempli(c.text),
            }
          : petiteEquipe == i + 1 && !objectifRempli(c.text))
        (
          champ: i + 1,
          libelle: champsObjectif.length < 2
              ? context.l10n.objectif
              : '${context.l10n.objectif} ${i == 0 ? _nomAffiche1 : _nomAffiche2}',
          valeur: c.text.trim(),
          obligatoire: petiteEquipe == i + 1,
        ),
  ];

  /// Fenêtre de la table ; `false` si elle est annulée.
  Future<bool> _ouvrirTable({
    bool seulementAtout = false,
    bool changerEquipe = false,
    bool avecTable = true,
    List<ChampObjectif> objectifs = const [],
  }) async {
    final choix = await dialogueTable(
      context,
      mode: mode,
      equipe1: equipe1,
      equipe2: equipe2,
      nom1: _nomAffiche1,
      nom2: _nomAffiche2,
      antiHoraire: atoutAntiHoraire,
      // L'atout se choisit au lancement, pas pendant la préparation
      avecAtout: seulementAtout,
      seulementAtout: seulementAtout,
      idAtout: _idAtout,
      objectifs: objectifs,
      objectifBase: AffichageJeu.objectifBase(mode),
      avecTable: avecTable,
      placesMin: OrdreAtout.minimum(mode),
      changerEquipe: changerEquipe,
      onAjouter: (equipe, equipes, apres) =>
          ajouterJoueur(equipe, listes: equipes, apres: apres),
    );
    if (choix == null || !mounted) return false;
    setState(() {
      equipe1 = choix.equipe1;
      equipe2 = choix.equipe2;
      atoutAntiHoraire = choix.antiHoraire;
      for (final MapEntry(:key, :value) in choix.objectifs.entries) {
        champsObjectif[key - 1].text = value;
      }
      if (!seulementAtout) return;
      final s = choix.joueur;
      _idAtout = s == null
          ? null
          : (s.equipe == 1 ? equipe1 : equipe2)[s.index]['id'];
    });
    return true;
  }

  /// Partie lancée sans suivi de l'atout.
  Future<bool> _commencerSansAtout() async {
    final objectifs = _objectifsADemander(avecAtout: false);
    return objectifs.isEmpty ||
        await _ouvrirTable(
          seulementAtout: true,
          avecTable: false,
          objectifs: objectifs,
        );
  }

  @override
  Future<bool> avantDeCommencer() async {
    atout = null;
    if (!AffichageJeu.atout(mode)) return _commencerSansAtout();
    while (OrdreAtout.nombreInvalide(mode, equipe1.length, equipe2.length)) {
      final choix = await dialogueNombreJoueurs(
        context,
        message: _messageNombreJoueurs,
        equipesAChanger: OrdreAtout.equipesAChanger(
          mode,
          equipe1.length,
          equipe2.length,
        ),
      );
      if (choix == null || !mounted) return false;
      if (choix == ChoixNombreJoueurs.continuer) break;
      if (choix == ChoixNombreJoueurs.completer) {
        _completerEquipes();
      } else {
        // Le nombre est revérifié après la fenêtre
        await _ouvrirTable(changerEquipe: true);
        if (!mounted) return false;
      }
    }
    if (!OrdreAtout.possible(mode, equipe1.length, equipe2.length)) {
      return _commencerSansAtout();
    }
    final valide = await _ouvrirTable(
      seulementAtout: true,
      objectifs: _objectifsADemander(avecAtout: true),
    );
    if (!valide) return false;
    if (_idAtout == null) return true; // personne : pas de suivi
    final joueur = OrdreAtout.sieges(equipe1.length, equipe2.length).firstWhere(
      (s) => (s.equipe == 1 ? equipe1 : equipe2)[s.index]['id'] == _idAtout,
    );
    atout = OrdreAtout.pour(
      joueur,
      nb1: equipe1.length,
      nb2: equipe2.length,
      tours: 0,
      antiHoraire: atoutAntiHoraire,
    );
    return true;
  }

  // ================= ÉLÉMENTS VISUELS =================
  /// Suivi de l'atout activé : les joueurs se gèrent dans la fenêtre.
  Widget construireBoutonTable() => OutlinedButton.icon(
    onPressed: _ouvrirTable,
    icon: const Icon(Icons.table_restaurant, size: AppIconSize.md),
    label: Text(
      '${context.l10n.equipesetatout} (${equipe1.length + equipe2.length})',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.button,
    ),
  );

  Widget construireChampsNomsEquipes() => Row(
    children: [
      Expanded(
        child: construireChampTexte(
          nomEquipe1,
          context.l10n.nomequipe1,
          context.l10n.equipe1,
          Icons.group,
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: construireChampTexte(
          nomEquipe2,
          context.l10n.nomequipe2,
          context.l10n.equipe2,
          Icons.group,
        ),
      ),
    ],
  );

  Widget _construireBoiteEquipe(int numero, List<Map<String, String>> liste) =>
      Expanded(
        child: BoiteJoueurs(
          titre: context.l10n.joueursequipenumero(numero),
          joueurs: liste,
          mode: mode,
          onRetirer: (i) => setState(() => liste.removeAt(i)),
          onAjouter: () => ajouterJoueur(liste),
        ),
      );

  Widget construireBoutonMelanger() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.filledTonal(
        onPressed: equipe1.length + equipe2.length < 2 ? null : melangerEquipes,
        icon: const Icon(Icons.shuffle, size: AppIconSize.md),
        style: context.boutons.iconeCarree,
        tooltip: context.l10n.melangerlesequipes,
      ),
      Text(context.l10n.melanger, style: AppTypography.micro),
    ],
  );

  void melangerEquipes() {
    final tous = [...equipe1, ...equipe2]..shuffle();
    setState(() {
      equipe1 = [for (var i = 0; i < tous.length; i += 2) tous[i]];
      equipe2 = [for (var i = 1; i < tous.length; i += 2) tous[i]];
    });
  }

  Widget construireEquipes() => Row(
    children: [
      _construireBoiteEquipe(1, equipe1),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: avecMelange ? construireBoutonMelanger() : null,
      ),
      _construireBoiteEquipe(2, equipe2),
    ],
  );

  /// ORDRE des blocs : déplacer une ligne pour réorganiser la page.
  @override
  List<Widget> construireElements(BuildContext context) => [
    construireChampNom(),
    espace,
    construireChampsObjectif(),
    espace,
    construireChampsNomsEquipes(),
    espace,
    AffichageJeu.atout(mode) ? construireBoutonTable() : construireEquipes(),
    espace,
    construireActionsPartie(),
    espace,
    construireActionsConfig(),
    espace,
    construireChoixVariante(),
  ];
}
