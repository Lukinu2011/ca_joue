/// ============================================================================
/// Page_Acceuil.dart — Page d'accueil (menu principal).
///
/// Contenu principal :
///  - _ouvrir() : navigation vers une page ; au retour, nouveaux pins.
///  - _buildBarre() : barre avec accès aux paramètres.
///  - _buildTitre() : nom de l'application.
///  - _buildBouton() : un bouton de menu.
///  - _buildMenu() : ORDRE du titre et des boutons.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../l10n/l10n_ext.dart';
import '../main.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import '../widgets/barre_app.dart';
import '../widgets/boutons.dart';
import '../widgets/pins_joueur.dart';
import '../widgets/poissons_avril.dart';
import 'Page_Autres_Jeux_Selection.dart';
import 'Page_Parametre.dart';
import 'Page_Statistique.dart';
import 'Page_compte.dart';
import 'jass/Page_Jass_setup.dart';
import 'pomme/Page_Pomme_setup.dart';

class Page_Acceuil extends StatelessWidget {
  final ValueChanged<ThemeApp> onThemeChanged;
  final ThemeApp actuelTheme;
  final Function(String) onLanguageChanged;
  final Locale? actuelLocale;
  final bool egaliteraobjectif;
  final ValueChanged<bool> onEgaliterAObjectifChanged;

  const Page_Acceuil({
    super.key,
    required this.onThemeChanged,
    required this.actuelTheme,
    required this.onLanguageChanged,
    required this.actuelLocale,
    required this.egaliteraobjectif,
    required this.onEgaliterAObjectifChanged,
  });

  Future<void> _ouvrir(BuildContext context, Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (context.mounted) await annoncerNouveauxPins(context);
  }

  Widget _buildParametres() => Page_Parametre(
    onThemeChanged: onThemeChanged,
    actuelTheme: actuelTheme,
    onLanguageChanged: onLanguageChanged,
    actuelLocale: actuelLocale,
    egaliteraobjectif: egaliteraobjectif,
    onEgaliterAObjectifChanged: onEgaliterAObjectifChanged,
  );

  PreferredSizeWidget _buildBarre(BuildContext context) => BarreApp(
    context.l10n.acceuil,
    actions: [
      IconButton(
        onPressed: () {
          Sons.jouer(Son.parametres);
          _ouvrir(context, _buildParametres());
        },
        icon: Icon(Icons.settings, size: AppIconSize.lg),
      ),
    ],
  );

  Widget _buildTitre(BuildContext context) => Text(
    context.l10n.apptitre,
    maxLines: 2,
    textAlign: TextAlign.center,
    style: AppTypography.display,
  );

  Widget _buildBouton(
    BuildContext context,
    String libelle,
    IconData icone,
    Widget page,
  ) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: BoutonMenu(
      libelle: libelle,
      icone: icone,
      onPressed: () => _ouvrir(context, page),
    ),
  );

  Widget _buildMenu(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitre(context),
        const SizedBox(height: AppSpacing.lg),
        _buildBouton(context, l.jass, Icons.style, const Page_Jass_setup()),
        _buildBouton(
          context,
          l.pomme,
          FontAwesomeIcons.appleWhole.data,
          const Page_Pomme_setup(),
        ),
        _buildBouton(
          context,
          l.autresjeux,
          Icons.casino,
          const Page_Autres_Jeux_Selection(),
        ),
        _buildBouton(
          context,
          l.statistiques,
          Icons.bar_chart,
          const Page_Statistiques(),
        ),
        _buildBouton(context, l.joueurs, Icons.people, const Page_Compte()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _buildBarre(context),
    body: SafeArea(top: false, child: PoissonsAvril(child: Center(child: SingleChildScrollView(child: _buildMenu(context))))),
  );
}
