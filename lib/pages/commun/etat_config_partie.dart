/// ============================================================================
/// etat_config_partie.dart — Base des pages de préparation (Jass, Mise, Pomme).
///
/// Contenu principal :
///  - initState() / chargerComptes() / verifierSauvegardes()
///  - ajouterJoueur() : choix d'un compte ou d'un invité.
///  - appliquerConfiguration() / traiterJoueurs() : recharge une configuration.
///  - construireChampNom() / construireChampNombre() / construireChampTexte()
///  - construireActionsPartie() : « Commencer » et « Charger ».
///  - construireActionsConfig() : « Sauvegarder » et « Charger ».
///  - construireChoixVariante() : variante du jeu, sous les boutons.
///  - build() : barre avec l'accès aux règles du jeu.
///
/// Les sous-classes fournissent les données propres au mode et l'ordre des
/// éléments dans construireElements().
/// ============================================================================
library;

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../compte_joueur.dart';
import '../../gestionnaire_comptes.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/affichage_jeu.dart';
import '../../models/invites.dart';
import '../../models/variante.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../../widgets/barre_app.dart';
import '../../widgets/boutons.dart';
import '../../widgets/choix_variante.dart';
import '../../widgets/etiquette.dart';
import '../../widgets/icone_pomme.dart';
import '../../widgets/joueurs.dart';
import '../../widgets/messages.dart';
import '../../widgets/sauvegardes.dart';
import '../Page_Regles.dart';
import '../Page_compte.dart';

abstract class EtatConfigPartie<T extends StatefulWidget> extends State<T> {
  List<CompteJoueur> comptes = [];
  bool _partieChargeable = false;
  bool _configChargeable = false;
  final TextEditingController nomPartie = TextEditingController();

  // ================= À FOURNIR PAR LA PAGE =================
  String get mode; // 'jass' | 'mise' | 'pomme' | 'rams'
  String get titre;
  List<List<Map<String, String>>> get listesJoueurs;
  Map<String, dynamic> donneesSpecifiques();
  void appliquerSpecifiques(Map<String, dynamic> data);
  List<String> lignesResume(Map<String, dynamic> data);
  String encadreResume(Map<String, dynamic> data);
  Future<bool> peutChargerPartie();
  bool get peutCommencer => true;

  /// Dernières questions avant de lancer ; `false` = ne pas lancer.
  Future<bool> avantDeCommencer() async => true;
  Widget construirePartie({required bool chargementAuto});
  Future<void> sauvegarderConfigAuto();
  List<Widget> construireElements(BuildContext context);

  // ================= CYCLE DE VIE =================
  @override
  void initState() {
    super.initState();
    chargerComptes();
    verifierSauvegardes();
  }

  @override
  void dispose() {
    nomPartie.dispose();
    super.dispose();
  }

  ClesSauvegarde get _cles => ClesSauvegarde.config(mode);

  Future<void> verifierSauvegardes() async {
    final partie = await peutChargerPartie();
    final config = await aDesSauvegardes(_cles);
    if (!mounted) return;
    setState(() {
      _partieChargeable = partie;
      _configChargeable = config;
    });
  }

  void chargerComptes() {
    try {
      setState(() => comptes = GestionComptes.recupererTousLesComptes());
    } catch (e) {
      debugPrint('Hive accounts error: $e');
    }
  }

  // ================= JOUEURS =================
  /// [listes] : joueurs déjà pris (par défaut ceux de la page) ; [apres] :
  /// appelé après l'ajout, pour rafraîchir une fenêtre.
  void ajouterJoueur(
    List<Map<String, String>> liste, {
    List<List<Map<String, String>>>? listes,
    VoidCallback? apres,
  }) {
    void ajouter(Map<String, String> joueur) {
      setState(() => liste.add(joueur));
      apres?.call();
    }

    choisirJoueur(
      context,
      comptes: comptes,
      dejaPris: (id) =>
          (listes ?? listesJoueurs).any((l) => l.any((j) => j['id'] == id)),
      onChoisi: (c) =>
          ajouter({'id': c.id, 'nom': '${c.prenom} ${c.nom}'.trim()}),
      onCreerCompte: () {
        Navigator.pop(context); // ferme la feuille de choix
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const Page_Compte(ouvrirCreationAuto: true),
          ),
        ).then((_) => chargerComptes());
      },
      onInvite: () => saisirInvite(context, ajouter),
      onInviteGenerique: () => ajouter(
        inviteGenerique(
          context.l10n,
          (listes ?? listesJoueurs).expand((l) => l),
        ),
      ),
    );
  }

  /// Un compte supprimé depuis la sauvegarde est converti en invité.
  List<Map<String, String>> traiterJoueurs(dynamic brut) {
    final resultat = <Map<String, String>>[];
    for (final item in (brut as List?) ?? const []) {
      final map = Map<String, String>.from(item);
      final id = map['id'] ?? '';
      if (id.startsWith('invite_') || comptes.any((c) => c.id == id)) {
        resultat.add(map);
        continue;
      }
      var nom = (map['nom'] ?? '')
          .replaceAll(RegExp(r'\s*\[.*?\]'), '')
          .trim();
      if (nom.isEmpty) nom = context.l10n.joueur;
      resultat.add({
        'id':
            'invite_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}',
        'nom': '$nom [${context.l10n.invite}]',
      });
    }
    return resultat;
  }

  // ================= CONFIGURATIONS =================
  Map<String, dynamic> donneesConfig(String nomSauvegarde) => {
    'nomSauvegarde': nomSauvegarde,
    'nompartie': nomPartie.text.trim(),
    ...donneesSpecifiques(),
    'variante': AffichageJeu.variante(mode).name,
    'dateModification': horodatage(),
  };

  void appliquerConfiguration(Map<String, dynamic> data) {
    setState(() {
      nomPartie.text = data['nompartie'] ?? '';
      appliquerSpecifiques(data);
      // Absente des anciennes configurations : on garde le choix actuel
      if (data['variante'] case final nom?) {
        AffichageJeu.definirVariante(mode, Variante.depuis(mode, nom));
      }
    });
    afficherSucces(context, context.l10n.configurationchargeeavecsucces);
  }

  Future<void> _sauvegarderConfig() async {
    final l = context.l10n;
    final nom = nomPartie.text.trim();
    final ok = await dialogueSauvegarde(
      context,
      cles: _cles,
      titre: l.sauvegarderlaconfiguration,
      message: l.choisirnomconfiguration,
      nomInitial: nom.isEmpty ? l.nouvellepartie : nom,
      messageSucces: l.configurationsauvegardee,
      donnees: donneesConfig,
    );
    if (ok) await verifierSauvegardes();
  }

  Future<void> _chargerConfig() => dialogueChargement(
    context,
    cles: _cles,
    titre: context.l10n.chargeruneconfiguration,
    lignes: lignesResume,
    encadre: encadreResume,
    onCharger: appliquerConfiguration,
  );

  // ================= NAVIGATION =================
  Future<void> _commencer() async {
    if (!await avantDeCommencer() || !mounted) return;
    await sauvegarderConfigAuto();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => construirePartie(chargementAuto: false),
      ),
    );
    if (mounted) await verifierSauvegardes();
  }

  void _chargerPartie() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => construirePartie(chargementAuto: true)),
    ).then((_) => verifierSauvegardes());
  }

  // ================= ÉLÉMENTS VISUELS =================
  InputDecoration _decorationChamp(
    String label,
    String indice,
    IconData icone,
    String? suffixe,
  ) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xxs,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      // Rétrécit au lieu d'être coupé
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: TextePomme(label, maxLines: 1),
      ),
      hintText: indice,
      suffixText: suffixe,
      prefixIcon: Icon(icone, size: AppIconSize.md),
      prefixIconConstraints: const BoxConstraints(
        minWidth: AppSizes.iconeChamp,
        minHeight: kMinInteractiveDimension,
      ),
    );
  }

  Widget construireChampTexte(
    TextEditingController controleur,
    String label,
    String indice,
    IconData icone,
  ) => TextFormField(
    controller: controleur,
    style: AppTypography.body,
    decoration: _decorationChamp(label, indice, icone, null),
  );

  Widget construireChampNom() => construireChampTexte(
    nomPartie,
    context.l10n.nompartie,
    context.l10n.nouvellepartie,
    Icons.label,
  );

  Widget construireChampNombre(
    TextEditingController controleur,
    String indice, {
    String? label, // null : objectif
    IconData icone = Icons.emoji_events,
  }) => TextFormField(
    controller: controleur,
    style: AppTypography.body,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: _decorationChamp(
      label ?? context.l10n.objectif,
      indice,
      icone,
      context.l10n.pts,
    ),
  );

  Widget _construireBouton(
    String libelle,
    IconData icone,
    Son son,
    VoidCallback? onPressed, {
    bool principal = false,
  }) {
    final action = onPressed == null
        ? null
        : () {
            Sons.jouer(son);
            onPressed();
          };
    final image = Icon(icone, size: AppIconSize.md);
    final texte = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(libelle, style: AppTypography.button),
    );
    const taille = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size.fromHeight(kMinInteractiveDimension),
      ),
    );
    return Expanded(
      child: Appui(
        child: principal
            ? FilledButton.icon(
                onPressed: action,
                style: taille,
                icon: image,
                label: texte,
              )
            : ElevatedButton.icon(
                onPressed: action,
                style: taille,
                icon: image,
                label: texte,
              ),
      ),
    );
  }

  Widget _construireGroupe(String titreGroupe, Widget a, Widget b) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TitreGroupe(titreGroupe),
      Row(children: [a, const SizedBox(width: AppSpacing.md), b]),
    ],
  );

  Widget construireActionsPartie() => _construireGroupe(
    context.l10n.partie,
    _construireBouton(
      context.l10n.commencer,
      Icons.flag,
      Son.commencer,
      peutCommencer ? _commencer : null,
      principal: true,
    ),
    _construireBouton(
      context.l10n.charger,
      Icons.folder,
      Son.charger,
      _partieChargeable ? _chargerPartie : null,
    ),
  );

  Widget construireActionsConfig() => _construireGroupe(
    context.l10n.configuration,
    _construireBouton(
      context.l10n.sauvegarder,
      Icons.save,
      Son.sauvegarder,
      _sauvegarderConfig,
    ),
    _construireBouton(
      context.l10n.charger,
      Icons.folder,
      Son.charger,
      _configChargeable ? _chargerConfig : null,
    ),
  );

  Widget construireChoixVariante() => ChoixVariante(
    mode: mode,
    valeur: AffichageJeu.variante(mode),
    onChoix: (v) => setState(() {
      AffichageJeu.definirVariante(mode, v);
    }),
  );

  Widget get espace => const SizedBox(height: AppSpacing.sm);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(titre, actions: [BoutonRegles(mode)]),
    body: SafeArea(top: false, child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: construireElements(context),
      ),
    )),
  );
}
