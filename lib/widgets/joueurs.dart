/// ============================================================================
/// joueurs.dart — Sélection et affichage des joueurs d'une partie.
///
/// Contenu principal :
///  - nomsDe() : noms des joueurs d'une liste sauvegardée.
///  - nomParId() : nom d'un joueur d'après son id.
///  - BoiteJoueurs : cadre compact (titre, liste avec pins, bouton « Ajouter »).
///  - choisirJoueur() : feuille de choix (recherche, compte, invité).
///  - saisirInvite() : saisie du prénom d'un invité.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../compte_joueur.dart';
import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'pins_joueur.dart';

List<String> nomsDe(dynamic liste) => ((liste as List?) ?? const [])
    .map((j) => (j['nom'] ?? '').toString())
    .where((n) => n.trim().isNotEmpty)
    .toList();

String? nomParId(String? id, Iterable<Map<String, String>> joueurs) {
  if (id == null) return null;
  for (final j in joueurs) {
    if (j['id'] == id) return j['nom'];
  }
  return null;
}

class BoiteJoueurs extends StatelessWidget {
  final String titre;
  final List<Map<String, String>> joueurs;
  final int? lignes; // null : réglage « joueurs visibles »
  final ValueChanged<int>? onRetirer; // null : pas de suppression
  final VoidCallback? onAjouter; // null : pas d'ajout
  final String mode; // pins à afficher

  const BoiteJoueurs({
    super.key,
    required this.titre,
    required this.joueurs,
    this.lignes,
    this.onRetirer,
    this.onAjouter,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTitre(),
          const Divider(height: AppSpacing.sm),
          _buildListe(context),
          if (onAjouter != null) _buildBoutonAjouter(context),
        ],
      ),
    );
  }

  Widget _buildTitre() => Text(
    titre,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.bodyStrong,
  );

  Widget _buildListe(BuildContext context) {
    // Suit la taille de texte du téléphone
    final avecPins = PinsJoueur.presents(
      joueurs.map((j) => j['id']),
      mode: mode,
    );
    final hauteur =
        MediaQuery.textScalerOf(context).scale(AppSizes.ligneJoueur) +
        (avecPins ? AppIconSize.sm + AppSpacing.xxs : 0);
    return SizedBox(
      height: hauteur * (lignes ?? AffichageJeu.joueursVisibles),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: joueurs.length,
        itemExtent: hauteur,
        itemBuilder: (context, i) => _buildLigneJoueur(context, i),
      ),
    );
  }

  /// Étiquette en relief, détachée du fond de la boîte.
  Widget _buildLigneJoueur(BuildContext context, int i) => Card(
    elevation: AppElevation.moyenne,
    margin: const EdgeInsets.symmetric(
      horizontal: AppSpacing.xxs,
      vertical: AppSpacing.xxs,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      side: BorderSide(
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.4),
      ),
    ),
    child: _buildContenuLigne(i),
  );

  Widget _buildContenuLigne(int i) => Row(
    children: [
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              joueurs[i]['nom']!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body,
            ),
            PinsJoueur(
              id: joueurs[i]['id'],
              mode: mode,
              taille: AppIconSize.sm,
            ),
          ],
        ),
      ),
      if (onRetirer != null)
        InkResponse(
          onTap: () => onRetirer!(i),
          radius: AppSizes.ligneJoueur / 2,
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.xs),
            child: FaIcon(
              FontAwesomeIcons.solidTrashAlt,
              color: AppColors.danger,
              size: AppIconSize.sm,
            ),
          ),
        ),
    ],
  );

  Widget _buildBoutonAjouter(BuildContext context) => ElevatedButton.icon(
    onPressed: onAjouter,
    style: context.boutons.ajouter.merge(
      ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.ligneJoueur),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    icon: const Icon(Icons.person_add, size: AppIconSize.sm),
    label: Text(
      context.l10n.ajouter,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.body,
    ),
  );
}

void choisirJoueur(
  BuildContext context, {
  required List<CompteJoueur> comptes,
  required bool Function(String id) dejaPris,
  required ValueChanged<CompteJoueur> onChoisi,
  required VoidCallback onCreerCompte,
  required VoidCallback onInvite,
  required String mode, // pins à afficher
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      String recherche = '';
      return StatefulBuilder(
        builder: (ctx, maj) {
          final filtres = comptes.where(
            (c) => '${c.prenom} ${c.nom}'.toLowerCase().contains(
              recherche.trim().toLowerCase(),
            ),
          );
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
            ),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(ctx.l10n.choisissezunjoueur, style: AppTypography.title),
                const SizedBox(height: AppSpacing.sm),
                _champRecherche(ctx, (v) => maj(() => recherche = v)),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: ListView(
                    children: [
                      _ligneAction(
                        Icons.person_add,
                        ctx.l10n.ajouterunjoueur,
                        onCreerCompte,
                      ),
                      const Divider(),
                      for (final c in filtres)
                        _ligneCompte(ctx, c, mode, dejaPris(c.id), onChoisi),
                      _ligneAction(Icons.person, ctx.l10n.ajouteruninvite, () {
                        Navigator.pop(ctx);
                        onInvite();
                      }),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Widget _champRecherche(BuildContext context, ValueChanged<String> onChanged) =>
    TextField(
      decoration: InputDecoration(
        isDense: true,
        prefixIcon: const Icon(Icons.search),
        hintText: context.l10n.rechercherjoueur,
        border: const OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );

Widget _ligneAction(IconData icone, String libelle, VoidCallback onTap) =>
    ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppColors.annonce,
        child: Icon(icone, color: AppColors.surAccent, size: AppIconSize.md),
      ),
      title: Text(
        libelle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.bodyStrong,
      ),
    );

Widget _ligneCompte(
  BuildContext context,
  CompteJoueur compte,
  String mode,
  bool pris,
  ValueChanged<CompteJoueur> onChoisi,
) {
  final initiales =
      (compte.prenom.isNotEmpty ? compte.prenom[0] : '') +
      (compte.nom.isNotEmpty ? compte.nom[0] : '');
  return ListTile(
    leading: CircleAvatar(child: Text(initiales, style: AppTypography.body)),
    title: Text(
      '${compte.prenom} ${compte.nom}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.body,
    ),
    subtitle: PinsJoueur.presents([compte.id], mode: mode)
        ? PinsJoueur(id: compte.id, mode: mode)
        : null,
    enabled: !pris,
    trailing: pris
        ? const Icon(Icons.check_circle, color: AppColors.discret)
        : null,
    onTap: () {
      onChoisi(compte);
      Navigator.pop(context);
    },
  );
}

void saisirInvite(
  BuildContext context,
  ValueChanged<Map<String, String>> onAjouter,
) {
  String nom = '';
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.nomdelinvite, style: AppTypography.title),
      content: TextField(
        autofocus: true,
        decoration: InputDecoration(labelText: ctx.l10n.prenom),
        onChanged: (v) => nom = v.trim(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(ctx.l10n.annuler),
        ),
        ElevatedButton(
          onPressed: () {
            if (nom.isEmpty) return;
            onAjouter({
              'id': 'invite_${DateTime.now().millisecondsSinceEpoch}',
              'nom': '$nom [${ctx.l10n.invite}]',
            });
            Navigator.pop(ctx);
          },
          child: Text(ctx.l10n.ajouter),
        ),
      ],
    ),
  );
}

/// Résumé « nom de partie + équipes » d'une sauvegarde Jass / Mise.
List<String> resumeEquipes(AppLocalizations l, Map<String, dynamic> data) {
  String ligne(int i) {
    final brut = (data['nomequipe$i'] ?? '').toString();
    final equipe = brut.isEmpty ? (i == 1 ? l.equipe1 : l.equipe2) : brut;
    final noms = nomsDe(data['joueurequipe$i']);
    final joueurs = noms.isEmpty
        ? l.aucunjoueur
        : '\n     ${noms.join(',\n     ')}';
    return '• $equipe : $joueurs';
  }

  final nom = (data['nompartie'] ?? '').toString();
  return [
    '${l.nompartie} : ${nom.isEmpty ? l.nouvellepartie : nom}',
    ligne(1),
    ligne(2),
  ];
}
