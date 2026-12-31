/// ============================================================================
/// champ_recherche.dart — Champ de recherche commun.
///
/// Contenu principal :
///  - ChampRecherche : loupe, texte centré et croix pour tout effacer.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';

class ChampRecherche extends StatefulWidget {
  final String indice;
  final ValueChanged<String> onChanged;

  const ChampRecherche({
    super.key,
    required this.indice,
    required this.onChanged,
  });

  @override
  State<ChampRecherche> createState() => _ChampRechercheState();
}

class _ChampRechercheState extends State<ChampRecherche> {
  final TextEditingController _controleur = TextEditingController();

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  void _effacer() {
    _controleur.clear();
    widget.onChanged('');
  }

  Widget _buildCroix() => ValueListenableBuilder(
    valueListenable: _controleur,
    builder: (context, valeur, _) => valeur.text.isEmpty
        ? const SizedBox.shrink()
        : IconButton(
            tooltip: context.l10n.effacer,
            icon: Icon(Icons.cancel, size: AppIconSize.md),
            onPressed: _effacer,
          ),
  );

  @override
  Widget build(BuildContext context) {
    // Pas d'étiquette ici : ce bord laisse le texte au milieu du champ
    final bord = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _controleur,
      style: AppTypography.body,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        prefixIcon: Icon(Icons.search, size: AppIconSize.md),
        suffixIcon: _buildCroix(),
        hintText: widget.indice,
        enabledBorder: bord,
        focusedBorder: bord,
      ),
    );
  }
}
