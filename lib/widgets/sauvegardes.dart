/// ============================================================================
/// sauvegardes.dart — Sauvegarde / chargement (parties et configurations).
///
/// Contenu principal :
///  - ClesSauvegarde : clés SharedPreferences d'une famille de sauvegardes.
///  - aDesSauvegardes() : y a-t-il quelque chose à charger ?
///  - horodatage() : date « jj/mm/aaaa hh:mm:ss ».
///  - ecrireSauvegardeAuto() / supprimerSauvegardeAuto()
///  - dialogueSauvegarde() : demande un nom, gère les doublons, enregistre.
///  - dialogueChargement() : liste, supprime et charge les sauvegardes.
///  - _CarteSauvegarde : une sauvegarde de la liste.
/// ============================================================================
library;

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/l10n_ext.dart';
import '../models/variante.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import 'choix_variante.dart';
import 'icone_pomme.dart';
import 'messages.dart';

/// ⚠️ Les valeurs des clés ne doivent pas changer (données déjà enregistrées).
class ClesSauvegarde {
  final String index; // liste des noms
  final String auto; // sauvegarde automatique
  final String prefixe; // préfixe d'une sauvegarde nommée

  const ClesSauvegarde({
    required this.index,
    required this.auto,
    required this.prefixe,
  });

  /// Partie Jass / Mise / Ram's.
  factory ClesSauvegarde.partie(String mode) => ClesSauvegarde(
    index: '${mode}_saved_games_index',
    auto: '${mode}_auto_save',
    prefixe: '${mode}_save_',
  );

  /// Partie de Pomme.
  static const ClesSauvegarde partiePomme = ClesSauvegarde(
    index: 'sauvegarde_partie_pomme',
    auto: 'sauvegarde_auto_pomme',
    prefixe: 'pomme_save_',
  );

  /// Configuration d'une page de préparation.
  factory ClesSauvegarde.config(String mode) => ClesSauvegarde(
    index: '${mode}_config_saves_index',
    auto: '${mode}_config_auto_save',
    prefixe: '${mode}_config_save_',
  );
}

Future<bool> aDesSauvegardes(ClesSauvegarde cles) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.containsKey(cles.auto)) return true;
  return prefs.getStringList(cles.index)?.isNotEmpty ?? false;
}

String horodatage() {
  final d = DateTime.now();
  String deux(int n) => n.toString().padLeft(2, '0');
  return '${deux(d.day)}/${deux(d.month)}/${d.year} '
      '${deux(d.hour)}:${deux(d.minute)}:${deux(d.second)}';
}

Future<void> ecrireSauvegardeAuto(
  ClesSauvegarde cles,
  Map<String, dynamic> donnees,
) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cles.auto, jsonEncode(donnees));
  } catch (e) {
    debugPrint('Auto-save error: $e');
  }
}

Future<void> supprimerSauvegardeAuto(ClesSauvegarde cles) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cles.auto);
  } catch (e) {
    debugPrint('Auto-save removal error: $e');
  }
}

String _nomAvecSuffixe(List<String> noms, String base) {
  int i = 1;
  while (noms.contains('$base ($i)')) {
    i++;
  }
  return '$base ($i)';
}

/// Retourne true si une sauvegarde a été enregistrée.
Future<bool> dialogueSauvegarde(
  BuildContext context, {
  required ClesSauvegarde cles,
  required String titre,
  required String message,
  required String nomInitial,
  required String Function(String nom) messageSucces,
  required Map<String, dynamic> Function(String nom) donnees,
}) async {
  final l = context.l10n;
  final controleur = TextEditingController(text: nomInitial);

  Future<bool> enregistrer(String nom) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final noms = prefs.getStringList(cles.index) ?? [];
      if (!noms.contains(nom)) {
        noms.add(nom);
        await prefs.setStringList(cles.index, noms);
      }
      await prefs.setString('${cles.prefixe}$nom', jsonEncode(donnees(nom)));
      if (context.mounted) afficherSucces(context, messageSucces(nom));
      return true;
    } catch (e) {
      if (context.mounted) {
        afficherErreur(context, l.erreursauvegardedetail(e.toString()));
      }
      return false;
    }
  }

  /// Nom déjà pris : retourne le nom à utiliser, ou null pour rester.
  Future<String?> resoudreDoublon(
    BuildContext ctx,
    List<String> noms,
    String nom,
  ) {
    final propose = _nomAvecSuffixe(noms, nom);
    return showDialog<String>(
      context: ctx,
      builder: (c) => AlertDialog(
        title: Text(l.lenomdelasauvegardeexistedeja),
        content: Text(l.sauvegardeexistemessage(nom)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(),
            child: Text(l.annuler),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(propose),
            child: Text(l.sauvegardersous(propose)),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(nom),
            child: Text(l.remplacer),
          ),
        ],
      ),
    );
  }

  final resultat = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text(titre),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controleur,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l.nomdelasauvegarde,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.annuler),
        ),
        FilledButton(
          onPressed: () async {
            final saisi = controleur.text.trim();
            if (saisi.isEmpty) return;
            final prefs = await SharedPreferences.getInstance();
            final noms = prefs.getStringList(cles.index) ?? [];
            String? nom = saisi;
            if (noms.contains(saisi)) {
              if (!ctx.mounted) return;
              nom = await resoudreDoublon(ctx, noms, saisi);
            }
            if (nom == null) return;
            final ok = await enregistrer(nom);
            if (ctx.mounted) Navigator.of(ctx).pop(ok);
          },
          child: Text(l.sauvegarder),
        ),
      ],
    ),
  );
  return resultat ?? false;
}

/// [onApercu] : ouvert en touchant une sauvegarde ; sinon elle se déplie.
Future<void> dialogueChargement(
  BuildContext context, {
  required ClesSauvegarde cles,
  required String titre,
  required List<String> Function(Map<String, dynamic> data) lignes,
  required String Function(Map<String, dynamic> data) encadre,
  required void Function(Map<String, dynamic> data) onCharger,
  VoidCallback? onAnnuler,
  void Function(BuildContext context, Map<String, dynamic> data)? onApercu,
  bool bloquant = false,
}) async {
  final l = context.l10n;
  final prefs = await SharedPreferences.getInstance();
  final noms = prefs.getStringList(cles.index) ?? [];
  final sauvegardes = <Map<String, dynamic>>[];

  void lire(String cle, bool auto) {
    final texte = prefs.getString(cle);
    if (texte == null) return;
    try {
      final map = jsonDecode(texte) as Map<String, dynamic>;
      map['_isAutoSave'] = auto;
      sauvegardes.add(map);
    } catch (_) {}
  }

  lire(cles.auto, true);
  for (final nom in noms) {
    lire('${cles.prefixe}$nom', false);
  }
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    barrierDismissible: !bloquant,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, majDialogue) => AlertDialog(
        title: Text(titre),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.sizeOf(ctx).height * 0.6,
          child: sauvegardes.isEmpty
              ? Center(child: Text(l.aucunesauvegardedisponible))
              : ListView.builder(
                  itemCount: sauvegardes.length,
                  itemBuilder: (_, i) {
                    final data = sauvegardes[i];
                    return _CarteSauvegarde(
                      data: data,
                      lignes: lignes(data),
                      encadre: encadre(data),
                      onApercu: onApercu == null
                          ? null
                          : () => onApercu(ctx, data),
                      onSupprimer: () async {
                        final String nom = data['nomSauvegarde'];
                        noms.remove(nom);
                        await prefs.setStringList(cles.index, noms);
                        await prefs.remove('${cles.prefixe}$nom');
                        majDialogue(() => sauvegardes.remove(data));
                      },
                      onCharger: () {
                        Navigator.of(ctx).pop();
                        onCharger(data);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onAnnuler?.call();
            },
            child: Text(l.annuler),
          ),
        ],
      ),
    ),
  );
}

class _CarteSauvegarde extends StatelessWidget {
  final Map<String, dynamic> data;
  final List<String> lignes;
  final String encadre;
  final VoidCallback? onApercu;
  final VoidCallback onSupprimer;
  final VoidCallback onCharger;

  const _CarteSauvegarde({
    required this.data,
    required this.lignes,
    required this.encadre,
    this.onApercu,
    required this.onSupprimer,
    required this.onCharger,
  });

  bool get _auto => data['_isAutoSave'] == true;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppRadius.sm),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onApercu,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              onApercu == null ? _buildDetail(context) : _buildResume(context),
              _buildBoutonCharger(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Le détail s'ouvre dans l'aperçu : seulement le nom et la date ici.
  Widget _buildResume(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [_buildTitre(context), _buildVariante(), _buildDate()],
  );

  Widget _buildDetail(BuildContext context) => ExpansionTile(
    onExpansionChanged: Sons.deplier,
    shape: const Border(),
    dense: true,
    showTrailingIcon: false,
    title: _buildTitre(context),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Divider(),
      _buildVariante(),
      _buildDate(),
      for (final ligne in lignes) Text(ligne, style: AppTypography.caption),
      const SizedBox(height: AppSpacing.sm),
      _buildEncadre(),
    ],
  );

  Widget _buildTitre(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          _auto
              ? context.l10n.sauvegardeautomatique
              : data['nomSauvegarde'] ?? context.l10n.sansnom,
          style: AppTypography.subtitle.copyWith(
            color: _auto ? AppColors.annonce : AppColors.edition,
          ),
        ),
      ),
      if (!_auto)
        IconButton(
          icon: FaIcon(
            FontAwesomeIcons.solidTrashAlt,
            size: AppIconSize.sm,
            color: AppColors.danger,
          ),
          onPressed: onSupprimer,
        ),
    ],
  );

  Widget _buildVariante() =>
      RappelVariante(Variante.parNom(data['variante']));

  Widget _buildDate() {
    final String date = data['dateModification'] ?? '';
    if (date.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            Icons.access_time,
            size: AppIconSize.sm,
            color: AppColors.discret,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            date,
            style: AppTypography.caption.copyWith(color: AppColors.discret),
          ),
        ],
      ),
    );
  }

  Widget _buildEncadre() => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: AppColors.voile,
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: TextePomme(encadre, style: AppTypography.captionStrong),
  );

  Widget _buildBoutonCharger(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: ElevatedButton.icon(
      icon: Icon(Icons.download, size: AppIconSize.md),
      label: Text(context.l10n.charger),
      style: context.boutons.plat,
      onPressed: () {
        Sons.jouer(Son.charger);
        onCharger();
      },
    ),
  );
}
