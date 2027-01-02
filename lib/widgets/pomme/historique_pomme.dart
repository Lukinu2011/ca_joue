/// ============================================================================
/// historique_pomme.dart — Historique d'une partie de Pomme.
///
/// Contenu principal :
///  - ToursPomme.depuis() : découpe l'historique en tours.
///  - ListeToursPomme : la liste (sliver), en partie et dans l'aperçu.
///  - PanneauHistoriquePomme : panneau latéral de la partie en cours.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/couleur_carte.dart';
import '../../models/ordre_blind.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../../theme/effets_sonores.dart';
import '../couleurs_cartes.dart';
import '../historique_joueurs.dart';
import '../icone_pomme.dart';

typedef TourPomme = ({
  List<Map<String, dynamic>> actions,
  String? blind, // nom du joueur qui peut la prendre
  List<String>? blindPrise, // noms ; vide : personne ; null : pas indiqué
  CouleurCarte? couleur,
  Map<String, int> cartes, // comptage avancé : nom -> points des cartes
});

class ToursPomme {
  final List<TourPomme> tours;

  /// Faux si « Tour suivant » n'a jamais servi : une simple liste suffit.
  final bool numerotes;

  const ToursPomme._(this.tours, this.numerotes);

  /// [nom] : nom d'un joueur d'après sa clé ; [blind], [couleur] et
  /// [blindPrise] (clés) : tour en cours.
  factory ToursPomme.depuis(
    List<Map<String, dynamic>> historique, {
    required String? Function(String? cle) nom,
    required String? blind,
    required CouleurCarte? couleur,
    List<dynamic>? blindPrise,
  }) {
    List<String>? noms(dynamic cles) =>
        cles is List ? [for (final c in cles) nom('$c') ?? '$c'] : null;
    final tours = <TourPomme>[];
    var actions = <Map<String, dynamic>>[];
    for (final e in historique) {
      if (e['type'] != typeTourPomme) {
        actions.add(e);
        continue;
      }
      tours.add((
        actions: actions,
        blind: nom(e['avant']?.toString()),
        blindPrise: noms(e['blinds']),
        couleur: CouleurCarte.depuis(e['couleurAtout']),
        cartes: {
          for (final MapEntry(:key, :value)
              in ((e['cartes'] as Map?) ?? const {}).entries)
            nom('$key') ?? '$key': (value as num).toInt(),
        },
      ));
      actions = [];
    }
    final numerotes = tours.isNotEmpty;
    if (actions.isNotEmpty) {
      tours.add((
        actions: actions,
        blind: nom(blind),
        blindPrise: noms(blindPrise),
        couleur: couleur,
        cartes: const {},
      ));
    }
    return ToursPomme._(tours, numerotes);
  }
}

class ListeToursPomme extends StatelessWidget {
  final ToursPomme historique;

  const ListeToursPomme(this.historique, {super.key});

  Widget _buildAction(BuildContext context, Map<String, dynamic> action) {
    final l = context.l10n;
    final pomme = action['type'] == 'pomme';
    final valeur = (action['valeur'] as num?)?.toInt() ?? 0;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: pomme
          ? const IconePomme()
          : Icon(
              Icons.add_circle_outline,
              size: AppIconSize.md,
              color: AppColors.succes,
            ),
      title: Text(
        action['joueur']?.toString() ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body,
      ),
      trailing: TextePomme(
        pomme ? l.nombrepommes(valeur) : '${l.point}: $valeur',
        style: AppTypography.captionStrong.copyWith(
          color: pomme ? couleurPommes(context) : couleurGain(context, valeur),
        ),
      ),
    );
  }

  Widget _buildTour(BuildContext context, int numero, TourPomme tour) {
    final l = context.l10n;
    final details = [
      if (tour.blind != null) '${l.blind}: ${tour.blind}',
      if (tour.blindPrise case final noms?)
        noms.isEmpty ? l.blindprisepersonne : l.blindprisepar(noms.join(', ')),
      if (tour.cartes.isNotEmpty)
        '${l.cartes}: ${tour.cartes.entries.map((e) => '${e.key} ${e.value}').join(', ')}',
    ];
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        onExpansionChanged: Sons.deplier,
        shape: const Border(),
        title: Row(
          children: [
            Text('${l.tourn}$numero', style: AppTypography.subtitle),
            if (tour.couleur case final couleur?) ...[
              const SizedBox(width: AppSpacing.sm),
              PastilleCouleur(couleur),
            ],
          ],
        ),
        subtitle: details.isEmpty
            ? null
            : Text(details.join('\n'), style: AppTypography.caption),
        children: [for (final a in tour.actions) _buildAction(context, a)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tours = historique.tours;
    if (tours.isEmpty) {
      return SliverToBoxAdapter(
        child: Text(
          context.l10n.aucunpointenregistre,
          textAlign: TextAlign.center,
          style: AppTypography.body,
        ),
      );
    }
    if (historique.numerotes) {
      return SliverList.builder(
        itemCount: tours.length,
        itemBuilder: (context, i) => _buildTour(context, i + 1, tours[i]),
      );
    }
    final actions = tours.single.actions;
    return SliverList.builder(
      itemCount: actions.length,
      itemBuilder: (context, i) => _buildAction(context, actions[i]),
    );
  }
}

class PanneauHistoriquePomme extends StatelessWidget {
  final ToursPomme historique;

  const PanneauHistoriquePomme({super.key, required this.historique});

  @override
  Widget build(BuildContext context) => Drawer(
    width: MediaQuery.sizeOf(context).width * 0.9,
    child: SafeArea(
      child: Column(
        children: [
          const EnteteHistorique(),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: CustomScrollView(slivers: [ListeToursPomme(historique)]),
          ),
        ],
      ),
    ),
  );
}
