/// ============================================================================
/// Page_Autres_Jeux_Selection.dart — Choix d'un autre jeu.
///
/// Contenu principal :
///  - _ouvrir() : ouvre la préparation ; au retour, tout est rangé.
///  - _buildBoutonRamasse36() : fait tomber les boutons (ZoneGravite),
///    puis les projette à chaque nouvel appui.
///  - _melanger() : cartes qui tombent avec eux (nombre réglable).
///  - build() : ORDRE des boutons.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../l10n/l10n_ext.dart';
import '../models/comptage_cartes.dart';
import '../models/reglage_chute.dart';
import '../theme/app_dimensions.dart';
import '../widgets/barre_app.dart';
import '../widgets/boutons.dart';
import '../widgets/carte_a_jouer.dart';
import '../widgets/zone_gravite.dart';
import 'mise/Page_Mise_setup.dart';
import 'rams/Page_Rams_setup.dart';

class Page_Autres_Jeux_Selection extends StatefulWidget {
  const Page_Autres_Jeux_Selection({super.key});

  @override
  State<Page_Autres_Jeux_Selection> createState() =>
      _Page_Autres_Jeux_SelectionState();
}

class _Page_Autres_Jeux_SelectionState
    extends State<Page_Autres_Jeux_Selection> {
  /// Appuis sur « Ramasse 36 » : le premier lance la chute.
  int _appuis = 0;
  List<Carte> _cartes = _melanger();

  static List<Carte> _melanger() =>
      ([...Comptage.jeu]..shuffle()).take(ReglageChute.cartes.valeur).toList();

  Future<void> _ouvrir(Widget preparation) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => preparation),
    );
    if (!mounted) return;
    setState(() {
      _appuis = 0;
      _cartes = _melanger();
    });
  }

  Widget _buildBoutonMise() => BoutonMenu(
    libelle: context.l10n.mise,
    icone: Icons.savings,
    onPressed: () => _ouvrir(const Page_Mise_setup()),
  );

  Widget _buildBoutonRams() => BoutonMenu(
    libelle: context.l10n.rams,
    icone: FontAwesomeIcons.dove.data,
    onPressed: () => _ouvrir(const Page_Rams_setup()),
  );

  Widget _buildBoutonRamasse36() => BoutonMenu(
    libelle: context.l10n.ramasse36,
    icone: Icons.layers,
    fleche: false,
    onPressed: () => setState(() => _appuis++),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(context.l10n.autresjeux),
    body: SafeArea(top: false, child: ZoneGravite(
      active: _appuis > 0,
      impulsions: _appuis,
      espacement: AppSpacing.md,
      enfants: [
        _buildBoutonMise(),
        _buildBoutonRams(),
        _buildBoutonRamasse36(),
      ],
      pluie: [for (final c in _cartes) CarteAJouer(c)],
      taillePluie: AppSizes.carteEntiere,
    )),
  );
}
