/// ============================================================================
/// Page_compte.dart — Gestion des joueurs (comptes).
///
/// Contenu principal :
///  - _chargerComptes() : lit les comptes enregistrés.
///  - _confirmerSuppression() : supprime un joueur.
///  - _ouvrirPins() : pins d'un joueur, en touchant sa carte.
///  - _ouvrirPopupCompte() : création / modification.
///  - _buildRecherche() / _buildListe() / _buildCarteJoueur()
///  - _buildBoutonAjout() : bouton flottant « + ».
/// ============================================================================
library;

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../compte_joueur.dart';
import '../gestionnaire_comptes.dart';
import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/barre_app.dart';
import '../widgets/confirmation.dart';
import '../widgets/pins_joueur.dart';
import 'Page_Pins.dart';

class Page_Compte extends StatefulWidget {
  final bool ouvrirCreationAuto;

  const Page_Compte({super.key, this.ouvrirCreationAuto = false});

  @override
  State<Page_Compte> createState() => _Page_CompteState();
}

class _Page_CompteState extends State<Page_Compte> {
  List<CompteJoueur> _listeComptes = [];
  bool _chargementEnCours = true;
  String _recherche = ''; // recherche d'un joueur par son nom

  @override
  void initState() {
    super.initState();
    _chargerComptes();

    if (widget.ouvrirCreationAuto) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _ouvrirPopupCompte();
      });
    }
  }

  Future<void> _chargerComptes() async {
    try {
      setState(() {
        _listeComptes = GestionComptes.recupererTousLesComptes();
        _chargementEnCours = false;
      });
    } catch (e) {
      setState(() {
        _chargementEnCours = false;
      });
      debugPrint("Erreur lors du chargement des joueurs : $e");
    }
  }

  // ================= ACTIONS =================
  Future<void> _ouvrirPins(CompteJoueur compte) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Page_Pins(compte: compte)),
    );
    if (mounted) _chargerComptes();
  }

  Future<void> _confirmerSuppression(CompteJoueur compte) async {
    final l = context.l10n;
    final ok = await confirmer(
      context,
      titre: l.supprimerlejoueur,
      message: l.supprimerjoueurmessage('${compte.prenom} ${compte.nom}'),
      action: l.supprimer,
      destructif: true,
    );
    if (!ok) return;
    await GestionComptes.supprimerCompte(compte.id);
    if (mounted) _chargerComptes();
  }

  Future<void> _enregistrer(
    CompteJoueur? compte,
    String prenom,
    String nom,
  ) async {
    if (compte == null) {
      await GestionComptes.sauvegarderCompte(
        CompteJoueur(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          nom: nom,
          prenom: prenom,
        ),
      );
    } else {
      compte.nom = nom;
      compte.prenom = prenom;
      await GestionComptes.sauvegarderCompte(compte);
    }
  }

  bool _existe(String prenom, String nom, CompteJoueur? sauf) =>
      _listeComptes.any(
        (c) =>
            c.id != sauf?.id &&
            c.nom.toLowerCase() == nom.toLowerCase() &&
            c.prenom.toLowerCase() == prenom.toLowerCase(),
      );

  // ================= FORMULAIRE =================
  InputDecoration _decoration(String libelle) {
    final contour = Theme.of(context).colorScheme.outline;
    OutlineInputBorder bordure(Color c, [double largeur = 1]) =>
        OutlineInputBorder(borderSide: BorderSide(color: c, width: largeur));
    return InputDecoration(
      labelText: libelle,
      enabledBorder: bordure(contour),
      focusedBorder: bordure(contour, 2),
      errorBorder: bordure(AppColors.danger),
      focusedErrorBorder: bordure(AppColors.danger, 2),
    );
  }

  void _ouvrirPopupCompte({CompteJoueur? compteAModifier}) {
    final l = context.l10n;
    final formKey = GlobalKey<FormState>();
    String nom = compteAModifier?.nom ?? '';
    String prenom = compteAModifier?.prenom ?? '';
    String? obligatoire(String? v) => (v == null || v.trim().isEmpty)
        ? l.cechampsnepeutpasetrevide
        : null;

    Widget champs() => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          initialValue: prenom,
          decoration: _decoration(l.prenom),
          validator: obligatoire,
          onChanged: (v) => prenom = v.trim(),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          initialValue: nom,
          decoration: _decoration(l.nom),
          validator: (v) =>
              obligatoire(v) ??
              (_existe(prenom, v!.trim(), compteAModifier)
                  ? l.cejoueurexistedeja
                  : null),
          onChanged: (v) => nom = v.trim(),
        ),
      ],
    );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(
          compteAModifier == null
              ? l.ajouterunnouveaujoueur
              : l.modifierunjoueur,
        ),
        content: Form(key: formKey, child: champs()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              l.annuler,
              style: AppTypography.button.copyWith(color: AppColors.danger),
            ),
          ),
          FilledButton(
            style: ctx.boutons.valider,
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await _enregistrer(compteAModifier, prenom, nom);
              if (!mounted) return;
              _chargerComptes();
              if (ctx.mounted) Navigator.of(ctx).pop();
              // Ouverte depuis une préparation de partie : on y retourne
              if (widget.ouvrirCreationAuto && mounted) {
                Navigator.of(context).pop();
              }
            },
            child: Text(
              compteAModifier == null ? l.ajouter : l.modifier,
              style: AppTypography.button.copyWith(color: AppColors.succes),
            ),
          ),
        ],
      ),
    );
  }

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildRecherche() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      0,
    ),
    child: TextField(
      decoration: InputDecoration(
        isDense: true,
        prefixIcon: const Icon(Icons.search, size: AppIconSize.md),
        hintText: context.l10n.rechercherjoueur,
        border: const OutlineInputBorder(),
      ),
      onChanged: (v) => setState(() => _recherche = v),
    ),
  );

  Widget _buildCarteJoueur(CompteJoueur compte) => Card(
    margin: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    child: ListTile(
      leading: _buildAvatar(compte),
      title: Text(
        '${compte.prenom}\n${compte.nom}'.trim(),
        style: AppTypography.bodyStrong,
        softWrap: false,
      ),
      subtitle: PinsJoueur.presents([compte.id])
          ? PinsJoueur(id: compte.id)
          : null,
      onTap: AffichageJeu.pins ? () => _ouvrirPins(compte) : null,
      trailing: _buildActions(compte),
    ),
  );

  Widget _buildAvatar(CompteJoueur compte) => CircleAvatar(
    radius: 22,
    child: Text(
      (compte.prenom.isNotEmpty ? compte.prenom[0] : '') +
          (compte.nom.isNotEmpty ? compte.nom[0] : ''),
      style: AppTypography.body,
    ),
  );

  Widget _buildActions(CompteJoueur compte) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.edit, color: AppColors.edition),
        onPressed: () => _ouvrirPopupCompte(compteAModifier: compte),
      ),
      IconButton(
        padding: EdgeInsets.zero,
        icon: const FaIcon(
          FontAwesomeIcons.solidTrashAlt,
          color: AppColors.danger,
          size: AppIconSize.md,
        ),
        onPressed: () => _confirmerSuppression(compte),
      ),
    ],
  );

  Widget _buildListe() {
    final recherche = _recherche.trim().toLowerCase();
    final filtres = _listeComptes
        .where((c) => '${c.prenom} ${c.nom}'.toLowerCase().contains(recherche))
        .toList();
    if (filtres.isEmpty) {
      return Center(
        child: Text(
          _listeComptes.isEmpty
              ? context.l10n.aucunjoueurcreepourlemoment
              : context.l10n.aucunjoueurtrouve,
          style: AppTypography.body.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }
    return ListView.builder(
      itemCount: filtres.length,
      itemBuilder: (_, i) => _buildCarteJoueur(filtres[i]),
    );
  }

  Widget _buildBoutonAjout() => Align(
    alignment: const AlignmentDirectional(0.9, 0.8),
    child: IconButton.filled(
      onPressed: _ouvrirPopupCompte,
      icon: const Icon(Icons.add, size: 48),
      tooltip: context.l10n.ajouterunnouveaujoueur,
      style: context.boutons.iconeCarree.merge(
        IconButton.styleFrom(
          fixedSize: const Size(72, 72),
          minimumSize: Size.zero,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(context.l10n.joueurs),
    body: _chargementEnCours
        ? const Center(child: CircularProgressIndicator())
        : Stack(
            children: [
              Column(
                children: [
                  if (_listeComptes.isNotEmpty) _buildRecherche(),
                  Expanded(child: _buildListe()),
                ],
              ),
              _buildBoutonAjout(),
            ],
          ),
  );
}
