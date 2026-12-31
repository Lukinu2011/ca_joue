/// ============================================================================
/// apercu_partie.dart — Aperçu d'une partie sauvegardée (Jass / Mise).
///
/// Contenu principal :
///  - dialogueApercuPartie() : fenêtre en lecture seule.
///  - _ApercuPartie._buildContenu() : ORDRE des blocs (scores, table,
///    historique).
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/entree_point.dart';
import '../../models/ordre_atout.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../cadre_apercu.dart';
import '../joueurs.dart';
import 'historique.dart';
import 'table_joueurs.dart';

/// [data] : partie telle qu'elle est sauvegardée.
Future<void> dialogueApercuPartie(
  BuildContext context,
  Map<String, dynamic> data, {
  required String mode, // 'jass' | 'mise'
}) => showDialog<void>(
  context: context,
  builder: (_) => _ApercuPartie(data: data, mode: mode),
);

class _ApercuPartie extends StatelessWidget {
  final Map<String, dynamic> data;
  final String mode;

  const _ApercuPartie({required this.data, required this.mode});

  // ================= VALEURS LUES =================
  List<Map<String, String>> _joueurs(int equipe) => [
    for (final j in (data['joueurequipe$equipe'] as List?) ?? const [])
      Map<String, String>.from(j),
  ];

  List<EntreePoint> get _historique => [
    for (final e in (data['historique'] as List?) ?? const [])
      EntreePoint.fromJson(Map<String, dynamic>.from(e)),
  ];

  String _nomEquipe(BuildContext context, int equipe) {
    final nom = (data['nomequipe$equipe'] ?? '').toString();
    if (nom.isNotEmpty) return nom;
    return equipe == 1 ? context.l10n.equipe1 : context.l10n.equipe2;
  }

  /// Jass : `objectif` commun. Mise : `objectif1` et `objectif2`.
  /// Une ancienne sauvegarde sans objectif se joue en 1000 points.
  int _objectif(int equipe) =>
      int.tryParse('${data['objectif$equipe'] ?? data['objectif']}') ?? 1000;

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildObjectif(BuildContext context, int objectif) => Text(
    '${context.l10n.objectif}: $objectif ${context.l10n.pts}',
    textAlign: TextAlign.center,
    style: AppTypography.bodyStrong,
  );

  /// Un seul objectif affiché s'il est le même pour les deux équipes.
  Widget _buildScores(BuildContext context, List<EntreePoint> historique) {
    final commun = _objectif(1) == _objectif(2);
    Widget score(int equipe) {
      final total = historique.fold(
        0.0,
        (s, e) => s + (equipe == 1 ? e.ptsEquipe1 : e.ptsEquipe2),
      );
      return Expanded(
        child: Column(
          children: [
            Text(
              _nomEquipe(context, equipe),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.subtitle,
            ),
            Text(
              '${total.toInt()} ${context.l10n.pts}',
              style: AppTypography.score,
            ),
            if (!commun) _buildObjectif(context, _objectif(equipe)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            score(1),
            const SizedBox(width: AppSpacing.sm),
            score(2),
          ],
        ),
        if (commun) _buildObjectif(context, _objectif(1)),
      ],
    );
  }

  Widget _buildTable(BuildContext context, List<EntreePoint> historique) {
    final equipes = {1: _joueurs(1), 2: _joueurs(2)};
    final nb1 = equipes[1]!.length, nb2 = equipes[2]!.length;
    if (nb1 + nb2 == 0) {
      return Text(context.l10n.aucunjoueur, style: AppTypography.body);
    }
    final ordre = OrdreAtout.fromJson(data['atout']);
    final plis = historique.where((e) => e.type == TypeGain.plie).length;
    final initial = ordre?.courant(mode, nb1, nb2, plis);
    final atout = initial == null
        ? null
        : ordre!.apresChibre(
            initial,
            initial.equipe == 1 ? nb1 : nb2,
            (data['chibres'] as List?)?.length ?? 0,
          );
    return DispositionTable(
      places: OrdreAtout.sieges(nb1, nb2),
      construirePlace: (_, s) => SiegeJoueur(
        nom: equipes[s.equipe]![s.index]['nom'] ?? '',
        equipe: s.equipe,
        nomEquipe: _nomEquipe(context, s.equipe),
        atout: atout == s,
      ),
      // Le sens ne veut rien dire si la partie ne suit pas l'atout
      plateau: PlateauLecture(antiHoraire: ordre?.antiHoraire),
    );
  }

  Widget _buildContenu(BuildContext context) {
    final historique = _historique;
    final tours = Tour.depuis(historique);
    final joueurs = [..._joueurs(1), ..._joueurs(2)];
    const separateur = Divider(height: AppSpacing.xl);
    return CustomScrollView(
      slivers: [
        SliverList.list(
          children: [
            _buildScores(context, historique),
            separateur,
            Center(child: _buildTable(context, historique)),
            separateur,
            Text(context.l10n.historique, style: AppTypography.subtitle),
            if (tours.isEmpty)
              Text(
                context.l10n.aucunpointenregistre,
                style: AppTypography.body,
              ),
          ],
        ),
        SliverList.builder(
          itemCount: tours.length,
          itemBuilder: (_, i) => CarteTour(
            tour: tours[i],
            nom1: _nomEquipe(context, 1),
            nom2: _nomEquipe(context, 2),
            nomAtout: nomParId(tours[i].actions.last.atoutPar, joueurs),
            nomJoueur: (id) => nomParId(id, joueurs),
            nomsChibres: nomsParIds(tours[i].actions.last.chibres, joueurs),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) =>
      CadreApercu(data: data, child: _buildContenu(context));
}
