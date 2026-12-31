/// ============================================================================
/// Page_Calendrier.dart — Nombre de parties par jour, sur plusieurs années.
///
/// Contenu principal :
///  - _changerMode() : tous les jeux ou un seul.
///  - _buildDetail() : le jour touché et son nombre de parties.
///  - build() : ORDRE des blocs ; une carte par année.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/calendrier_parties.dart';
import '../partie_stat.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../widgets/barre_app.dart';
import '../widgets/statistiques/calendrier_annee.dart';

class Page_Calendrier extends StatefulWidget {
  const Page_Calendrier({super.key});

  @override
  State<Page_Calendrier> createState() => _Page_CalendrierState();
}

class _Page_CalendrierState extends State<Page_Calendrier> {
  ModeJeu? _mode; // null : tous les jeux
  CalendrierParties _parties = CalendrierParties.charger(null);
  DateTime? _choisi;

  void _changerMode(ModeJeu? mode) => setState(() {
    _mode = mode;
    _parties = CalendrierParties.charger(mode);
  });

  Widget _buildSelecteur() {
    final l = context.l10n;
    return SegmentedButton<ModeJeu?>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      segments: [
        for (final (mode, nom) in [
          (null, l.tous),
          (ModeJeu.jass, l.jass),
          (ModeJeu.mise, l.mise),
          (ModeJeu.pomme, l.pomme),
          (ModeJeu.rams, l.rams),
        ])
          ButtonSegment(
            value: mode,
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(nom, maxLines: 1),
            ),
          ),
      ],
      selected: {_mode},
      onSelectionChanged: (choix) => _changerMode(choix.first),
    );
  }

  Widget _buildDetail() {
    final l = context.l10n;
    final jour = _choisi;
    return Semantics(
      liveRegion: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          jour == null
              ? l.toucherunjour
              : l.partiesdujour(
                  MaterialLocalizations.of(context).formatFullDate(jour),
                  l.nombreparties(_parties.duJour(jour)),
                ),
          style: jour == null ? AppTypography.body : AppTypography.bodyStrong,
        ),
      ),
    );
  }

  Widget _buildAnnees() {
    final annees = _parties.annees;
    if (annees.isEmpty) {
      return Center(
        child: Text(
          context.l10n.aucunepartieenregistree,
          style: AppTypography.body,
        ),
      );
    }
    return ListView.builder(
      itemCount: annees.length,
      itemBuilder: (_, i) => CalendrierAnnee(
        annee: annees[i],
        parties: _parties,
        choisi: _choisi,
        onJour: (jour) {
          if (jour != _choisi) setState(() => _choisi = jour);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(context.l10n.partiesparjour),
    body: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            _buildSelecteur(),
            const SizedBox(height: AppSpacing.md),
            _buildDetail(),
            const SizedBox(height: AppSpacing.sm),
            const LegendeCalendrier(),
            const SizedBox(height: AppSpacing.md),
            Expanded(child: _buildAnnees()),
          ],
        ),
      ),
    ),
  );
}
