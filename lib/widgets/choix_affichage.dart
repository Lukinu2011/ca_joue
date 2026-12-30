/// ============================================================================
/// choix_affichage.dart — Listes déroulantes d'affichage Jass / Mise.
///
/// Contenu principal :
///  - ListeDisposition : normal, face à face ou même sens.
///  - ListeProgression : avancée des joueurs (Pomme, Ram's).
///  - ListeVuePoints : cercles (ou chiffres) ou barres.
///
/// Utilisées dans les paramètres et dans le menu de partie.
/// ============================================================================
library;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/affichage_jeu.dart';

class ListeDisposition extends StatelessWidget {
  final Disposition valeur;
  final ValueChanged<Disposition> onChoix;
  final bool large; // prend toute la largeur

  const ListeDisposition({
    super.key,
    required this.valeur,
    required this.onChoix,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) => DropdownButton<Disposition>(
    value: valeur,
    isExpanded: large,
    items: [
      for (final d in Disposition.values)
        DropdownMenuItem(
          value: d,
          child: Text(switch (d) {
            Disposition.normal => context.l10n.dispositionnormale,
            Disposition.faceAFace => context.l10n.dispositionfaceaface,
            Disposition.memeSens => context.l10n.dispositionmemesens,
          }),
        ),
    ],
    onChanged: (d) {
      if (d != null) onChoix(d);
    },
  );
}

class ListeProgression extends StatelessWidget {
  final Progression valeur;
  final ValueChanged<Progression> onChoix;
  final bool large; // prend toute la largeur

  const ListeProgression({
    super.key,
    required this.valeur,
    required this.onChoix,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) => DropdownButton<Progression>(
    value: valeur,
    isExpanded: large,
    items: [
      for (final p in Progression.values)
        DropdownMenuItem(
          value: p,
          child: Text(switch (p) {
            Progression.barre => context.l10n.progressionbarre,
            Progression.fond => context.l10n.progressionfond,
            Progression.desactivee => context.l10n.desactive,
          }),
        ),
    ],
    onChanged: (p) {
      if (p != null) onChoix(p);
    },
  );
}

class ListeVuePoints extends StatelessWidget {
  final bool barres;
  final bool chiffres; // Pomme, Ram's : au lieu des cercles
  final ValueChanged<bool> onChoix;
  final bool large; // prend toute la largeur

  const ListeVuePoints({
    super.key,
    required this.barres,
    this.chiffres = false,
    required this.onChoix,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) => DropdownButton<bool>(
    value: barres,
    isExpanded: large,
    items: [
      for (final b in [false, true])
        DropdownMenuItem(
          value: b,
          child: Text(
            b
                ? context.l10n.affichagebarres
                : chiffres
                ? context.l10n.affichagechiffres
                : context.l10n.affichagecercles,
          ),
        ),
    ],
    onChanged: (b) {
      if (b != null) onChoix(b);
    },
  );
}
