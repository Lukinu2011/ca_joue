/// ============================================================================
/// apercu_pomme.dart — Aperçu d'une partie de Pomme sauvegardée.
///
/// Contenu principal :
///  - dialogueApercuPomme() : fenêtre en lecture seule.
///  - _ApercuPomme._classement() : joueurs du premier au dernier.
///  - _ApercuPomme._buildContenu() : ORDRE des blocs (scores, table,
///    historique).
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/couleur_carte.dart';
import '../../models/ordre_atout.dart';
import '../../models/ordre_blind.dart';
import '../../theme/app_dimensions.dart';
import '../../theme/app_typography.dart';
import '../cadre_apercu.dart';
import '../jeu_equipes/table_joueurs.dart';
import '../icone_pomme.dart';
import 'classement.dart';
import 'historique_pomme.dart';

/// [data] : partie telle qu'elle est sauvegardée.
Future<void> dialogueApercuPomme(
  BuildContext context,
  Map<String, dynamic> data,
) => showDialog<void>(
  context: context,
  builder: (_) => _ApercuPomme(data: data),
);

class _ApercuPomme extends StatelessWidget {
  final Map<String, dynamic> data;

  const _ApercuPomme({required this.data});

  // ================= VALEURS LUES =================
  List<Map<String, dynamic>> _liste(String cle) => [
    for (final e in (data[cle] as List?) ?? const [])
      Map<String, dynamic>.from(e as Map),
  ];

  List<Map<String, dynamic>> get _joueurs => _liste('listejoueur');

  static int _nombre(dynamic valeur) => (valeur as num?)?.toInt() ?? 0;

  /// Même clé que dans la partie : l'id, ou le nom (anciennes sauvegardes).
  static String _cle(Map<String, dynamic> joueur) {
    final id = joueur['id']?.toString() ?? '';
    return id.isNotEmpty ? id : (joueur['nom']?.toString() ?? '');
  }

  List<String> get _finis => [
    for (final c in (data['classement'] as List?) ?? const []) c.toString(),
  ];

  String? _nom(String? cle) => cle == null
      ? null
      : _joueurs.where((j) => _cle(j) == cle).firstOrNull?['nom']?.toString();

  /// D'abord ceux qui ont atteint l'objectif, dans l'ordre d'arrivée, puis
  /// les autres par points.
  List<ResultatJoueur> _classement() {
    final joueurs = _joueurs;
    final finis = _finis;
    int rang(Map<String, dynamic> j) {
      final i = finis.indexOf(_cle(j));
      return i == -1 ? finis.length : i;
    }

    int net(Map<String, dynamic> j) =>
        _nombre(j['point']) - _nombre(j['pomme']);
    final ordre = [...joueurs]
      ..sort((a, b) {
        final parRang = rang(a).compareTo(rang(b));
        if (parRang != 0) return parRang;
        final parPoints = net(b).compareTo(net(a));
        return parPoints != 0
            ? parPoints
            : joueurs.indexOf(a).compareTo(joueurs.indexOf(b));
      });
    return [
      for (final j in ordre)
        ResultatJoueur(
          j['nom']?.toString() ?? '',
          _nombre(j['point']),
          _nombre(j['pomme']),
        ),
    ];
  }

  String? get _blind => data['suiviBlind'] == true
      ? joueurEnJeu(
          _joueurs.map(_cle).toList(),
          _finis,
          data['blind']?.toString(),
          antiHoraire: data['blindAntiHoraire'] == true,
          inclus: true,
        )
      : null;

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildLigneScore(BuildContext context, int i, ResultatJoueur j) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LigneClassement(place: i + 1, joueur: j),
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xl + AppSpacing.md),
          child: TextePomme(
            '${l.points}: ${j.points}   |   ${l.nombrepommes(j.pommes)}',
            style: AppTypography.caption,
          ),
        ),
      ],
    );
  }

  Widget _buildScores(BuildContext context) {
    final objectif = (data['objectif'] ?? '').toString().trim();
    return Column(
      children: [
        for (final (i, j) in _classement().indexed)
          _buildLigneScore(context, i, j),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${context.l10n.objectif}: ${objectif.isEmpty ? '7' : objectif} '
          '${context.l10n.pts}',
          style: AppTypography.bodyStrong,
        ),
      ],
    );
  }

  Widget _buildTable(BuildContext context) {
    final joueurs = _joueurs;
    if (joueurs.isEmpty) {
      return Text(context.l10n.aucunjoueur, style: AppTypography.body);
    }
    final blind = _blind;
    final n = joueurs.length;
    return DispositionTable(
      places: OrdreAtout.sieges((n + 1) ~/ 2, n ~/ 2),
      construirePlace: (i, _) => SiegeJoueur(
        nom: joueurs[i]['nom']?.toString() ?? '',
        equipe: 1,
        nomEquipe: null,
        atout: blind != null && _cle(joueurs[i]) == blind,
      ),
      plateau: PlateauLecture(
        antiHoraire: blind == null ? null : data['blindAntiHoraire'] == true,
      ),
    );
  }

  Widget _buildContenu(BuildContext context) {
    const separateur = Divider(height: AppSpacing.xl);
    return CustomScrollView(
      slivers: [
        SliverList.list(
          children: [
            _buildScores(context),
            separateur,
            Center(child: _buildTable(context)),
            separateur,
            Text(context.l10n.historique, style: AppTypography.subtitle),
          ],
        ),
        ListeToursPomme(
          ToursPomme.depuis(
            _liste('historique'),
            nom: _nom,
            blind: _blind,
            couleur: CouleurCarte.depuis(data['couleurAtout']),
            blindPrise: data['blindPrise'] as List?,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) =>
      CadreApercu(data: data, child: _buildContenu(context));
}
