/// ============================================================================
/// Page_Parametre.dart — Réglages : thème, langue, vibrations, règles.
///
/// Contenu principal :
///  - _changerTheme() / _ouvrirEditeur() / _confirmerSuppressionTheme()
///  - _buildSelecteurTheme() / _buildThemeActif() / _buildSelecteurLangue()
///  - _buildRetourHaptique() : vibration des boutons.
///  - _buildSectionMode() : menu dépliant d'un mode de jeu.
///  - _buildDisposition() / _buildVuePoints() / _buildProgression() :
///    affichage de chaque jeu.
///  - _buildForcerInfos() / _buildDesignationObligatoire() : informations
///    obligatoires.
///  - _buildAtout() : suivi du joueur qui fait atout (Jass / Mise).
///  - _buildSkinPomme() / _buildTartesEtChips() : pommes ou patates,
///    regroupées ou non.
///  - _buildTailleCartes() : cartes du comptage avancé.
///  - _buildPins() / _buildNombrePins() : pins à côté des noms.
///  - _buildJoueursVisibles() / _buildChoixAffichage() : réglages communs.
///  - _buildObjectifBase() : objectif quand il est laissé vide.
///  - _buildCurseurChute() / _buildReglagesChute() : « Ramasse 36 ».
///  - _buildEgalite() / _buildAtoutObligatoire() / _buildClassementPomme() :
///    interrupteurs de règles.
///  - build() : ORDRE des réglages, en trois parties : affichage, règles et
///    autre (réglages pour s'amuser).
/// ============================================================================
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/l10n_ext.dart';
import '../localisation.dart';
import '../main.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/retour_haptique.dart';
import '../widgets/barre_app.dart';
import '../widgets/messages.dart';
import '../widgets/choix_affichage.dart';
import '../widgets/confirmation.dart';
import '../widgets/couleurs_cartes.dart';
import 'Page_Theme_Personnalise.dart';
import '../models/affichage_jeu.dart';
import '../models/couleur_carte.dart';
import '../models/reglage_chute.dart';

class Page_Parametre extends StatefulWidget {
  final ValueChanged<ThemeApp> onThemeChanged;
  final ThemeApp actuelTheme;
  final Function(String) onLanguageChanged;
  final Locale? actuelLocale;
  final bool egaliteraobjectif;
  final ValueChanged<bool> onEgaliterAObjectifChanged;

  const Page_Parametre({
    super.key,
    required this.onThemeChanged,
    required this.actuelTheme,
    required this.onLanguageChanged,
    required this.actuelLocale,
    required this.egaliteraobjectif,
    required this.onEgaliterAObjectifChanged,
  });

  @override
  State<Page_Parametre> createState() => _Page_ParametreState();
}

class _Page_ParametreState extends State<Page_Parametre> {
  late bool _estEgaliter;
  late bool _classementPomme;
  /// Clé du thème choisi : nom d'un [ThemeApp], ou `perso:<id>`.
  late String _cleTheme;
  static const String _cleAjouter = '__ajouter__';

  @override
  void initState() {
    super.initState();
    _estEgaliter = widget.egaliteraobjectif;
    _classementPomme = classementPomme.value;
    _cleTheme = widget.actuelTheme == ThemeApp.personnalise
        ? 'perso:${idThemePersoActif.value}'
        : widget.actuelTheme.name;
  }

  // ================= NOMS ET ACTIONS =================
  String _nomTheme(ThemeApp t, AppLocalizations langue) {
    switch (t) {
      case ThemeApp.systeme:
        return langue.themesysteme;
      case ThemeApp.clair:
        return langue.themeclair;
      case ThemeApp.sombre:
        return langue.themeSombre;
      case ThemeApp.noir:
        return langue.themenoir;
      case ThemeApp.tapis:
        return langue.themetapis;
      case ThemeApp.ocean:
        return langue.themeocean;
      case ThemeApp.bordeaux:
        return langue.themebordeaux;
      case ThemeApp.sepia:
        return langue.themesepia;
      case ThemeApp.violet:
        return langue.themeviolet;
      case ThemeApp.personnalise:
        return langue.themepersonnalise;
    }
  }

  // Ligne du menu : pastille de couleur + nom
  Widget _ligneTheme(PaletteTheme? palette, String nom) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.discret),
            gradient: palette == null
                ? const LinearGradient(
                    colors: [AppColors.blanc, AppColors.noir],
                    stops: [0.5, 0.5],
                  )
                : LinearGradient(
                    colors: [palette.fond, palette.accent],
                    stops: const [0.5, 0.5],
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Text(nom),
      ],
    );
  }

  void _changerTheme(String cle) {
    if (cle == _cleAjouter) {
      _ouvrirEditeur();
      return;
    }
    if (cle.startsWith('perso:')) {
      idThemePersoActif.value = cle.substring(6);
      sauvegarderThemesPerso();
      setState(() => _cleTheme = cle);
      widget.onThemeChanged(ThemeApp.personnalise);
      return;
    }
    final theme = ThemeApp.values.firstWhere(
      (e) => e.name == cle,
      orElse: () => ThemeApp.systeme,
    );
    setState(() => _cleTheme = cle);
    widget.onThemeChanged(theme);
  }

  /// Palette affichée en ce moment ; « Système » suit le téléphone.
  PaletteTheme get _paletteUtilisee {
    if (_cleTheme.startsWith('perso:')) {
      return paletteDe(ThemeApp.personnalise)!;
    }
    return palettesThemes[ThemeApp.values.byName(_cleTheme)] ??
        paletteSysteme(MediaQuery.platformBrightnessOf(context));
  }

  Future<void> _ouvrirEditeur({ThemePerso? existant}) async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => Page_Theme_Personnalise(
          existant: existant,
          depart: _paletteUtilisee,
          onThemeChanged: widget.onThemeChanged,
        ),
      ),
    );
    // Si le thème a été enregistré, il est maintenant actif
    if (id != null && mounted) {
      setState(() => _cleTheme = 'perso:$id');
    }
  }

  Future<void> _confirmerSuppressionTheme(ThemePerso theme) async {
    final l = context.l10n;
    final ok = await confirmer(
      context,
      titre: l.supprimerletheme,
      message: l.supprimerthememessage(theme.nom),
      action: l.supprimer,
      destructif: true,
    );
    if (!ok) return;
    themesPerso.value = themesPerso.value
        .where((t) => t.id != theme.id)
        .toList();
    idThemePersoActif.value = null;
    await sauvegarderThemesPerso();
    widget.onThemeChanged(ThemeApp.systeme);
    if (mounted) setState(() => _cleTheme = ThemeApp.systeme.name);
  }

  void _afficherInfo(String texte) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(texte),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.l10n.ok),
          ),
        ],
      ),
    );
  }

  // ================= ÉLÉMENTS VISUELS =================
  /// Thèmes de base + thèmes créés + « Ajouter ».
  List<DropdownMenuItem<String>> _buildChoixThemes() => [
    for (final t in ThemeApp.values.where((t) => t != ThemeApp.personnalise))
      DropdownMenuItem(
        value: t.name,
        child: _ligneTheme(
          // « Système » : couleurs d'Android, ou blanc et noir sans elles
          t == ThemeApp.systeme && couleursSysteme != null
              ? paletteSysteme(MediaQuery.platformBrightnessOf(context))
              : palettesThemes[t],
          _nomTheme(t, context.l10n),
        ),
      ),
    for (final t in themesPerso.value)
      DropdownMenuItem(
        value: 'perso:${t.id}',
        child: _ligneTheme(t.palette, t.nom),
      ),
    DropdownMenuItem(
      value: _cleAjouter,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.add_circle_outline, size: AppIconSize.sm),
          const SizedBox(width: AppSpacing.sm),
          Text(context.l10n.ajouteruntheme),
        ],
      ),
    ),
  ];

  /// Libellé d'une ligne avec liste : rétrécit au lieu d'être coupé.
  Widget _buildLibelle(String texte) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(texte, maxLines: 1),
  );

  Widget _buildSelecteurTheme() {
    final choix = _buildChoixThemes();
    return ListTile(
      leading: const Icon(Icons.palette),
      title: _buildLibelle(context.l10n.theme),
      trailing: DropdownButton<String>(
        value: choix.any((e) => e.value == _cleTheme)
            ? _cleTheme
            : ThemeApp.systeme.name,
        items: choix,
        onChanged: (cle) {
          if (cle != null) _changerTheme(cle);
        },
      ),
    );
  }

  /// Modifier / supprimer le thème personnalisé actif.
  Widget _buildThemeActif() {
    final actifs = themesPerso.value.where((t) => 'perso:${t.id}' == _cleTheme);
    if (actifs.isEmpty) return const SizedBox.shrink();
    final theme = actifs.first;
    return ListTile(
      leading: const Icon(Icons.brush),
      title: Text(theme.nom, maxLines: 1),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.edition),
            onPressed: () => _ouvrirEditeur(existant: theme),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.danger),
            onPressed: () => _confirmerSuppressionTheme(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildSelecteurLangue() {
    final locale = widget.actuelLocale ?? Localizations.localeOf(context);
    var code = locale.countryCode != null
        ? '${locale.languageCode}_${locale.countryCode}'
        : locale.languageCode;
    // Les noms de langue restent dans leur propre langue (non traduits).
    const langues = {
      'fr': 'FR Français',
      'fr_CH': 'FR-CH Français Suisse',
      'en': 'EN English',
      'de': 'DE Deutsch',
      'rm': 'RM Rumantsch',
    };
    if (!langues.containsKey(code)) code = 'fr';
    return ListTile(
      leading: const Icon(Icons.language),
      title: _buildLibelle(context.l10n.langue),
      trailing: DropdownButton<String>(
        value: code,
        items: [
          for (final e in langues.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) {
          if (v != null) widget.onLanguageChanged(v);
        },
      ),
    );
  }

  Widget _buildInterrupteur({
    required String titre,
    required String aide,
    required IconData icone,
    required bool valeur,
    required ValueChanged<bool> onChanged,
    String? sousTitre,
  }) => SwitchListTile(
    title: Row(
      children: [
        Flexible(
          child: Text(
            titre,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.info_outline, size: AppIconSize.md),
          onPressed: () => _afficherInfo(aide),
        ),
      ],
    ),
    subtitle: sousTitre == null
        ? null
        : Text(sousTitre, style: AppTypography.caption),
    value: valeur,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    secondary: Icon(icone),
    onChanged: (v) {
      onChanged(v);
      RetourHaptique.vibrer();
    },
  );

  Widget _buildRetourHaptique() => _buildInterrupteur(
    titre: context.l10n.retourhaptique,
    aide: context.l10n.retourhaptiqueaide,
    icone: Icons.vibration,
    valeur: RetourHaptique.actif,
    onChanged: (v) => setState(() {
      RetourHaptique.definirActif(v);
    }),
  );

  /// Menu dépliant d'un mode de jeu.
  Widget _buildSectionMode(String titre, List<Widget> reglages) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: ExpansionTile(
      shape: const Border(),
      leading: const Icon(Icons.style),
      title: Text(titre, style: AppTypography.subtitle),
      children: reglages,
    ),
  );

  Widget _buildDisposition(String mode) => ListTile(
    leading: const Icon(Icons.swap_vert),
    title: Text(context.l10n.dispositionecran, style: AppTypography.body),
    subtitle: Text(
      context.l10n.dispositionecranaide,
      style: AppTypography.caption,
    ),
    trailing: ListeDisposition(
      valeur: AffichageJeu.disposition(mode),
      onChoix: (v) => setState(() {
        AffichageJeu.definirDisposition(mode, v);
      }),
    ),
  );

  Widget _buildVuePoints(String mode) => ListTile(
    leading: const Icon(Icons.donut_large),
    title: Text(context.l10n.affichagedespoints, style: AppTypography.body),
    trailing: ListeVuePoints(
      barres: AffichageJeu.barres(mode),
      chiffres: mode == 'pomme' || mode == 'rams',
      onChoix: (v) => setState(() {
        AffichageJeu.definirBarres(mode, v);
      }),
    ),
  );

  Widget _buildProgression(String mode) => ListTile(
    leading: const Icon(Icons.linear_scale),
    title: Text(context.l10n.progression, style: AppTypography.body),
    subtitle: Text(context.l10n.progressionaide, style: AppTypography.caption),
    trailing: ListeProgression(
      valeur: AffichageJeu.progression(mode),
      onChoix: (p) => setState(() {
        AffichageJeu.definirProgression(mode, p);
      }),
    ),
  );

  /// Interrupteur général des deux suivants.
  Widget _buildForcerInfos() => _buildInterrupteur(
    titre: context.l10n.forcerinfos,
    sousTitre: context.l10n.tousjeux,
    aide: context.l10n.forcerinfosaide,
    icone: Icons.fact_check,
    valeur: AffichageJeu.forcerInfos,
    onChanged: (v) => setState(() {
      AffichageJeu.definirForcerInfos(v);
    }),
  );

  Widget _buildDesignationObligatoire() => _buildInterrupteur(
    titre: context.l10n.designationobligatoire,
    sousTitre: context.l10n.tousjeux,
    aide: context.l10n.designationobligatoireaide,
    icone: Icons.person_pin,
    valeur: AffichageJeu.designationObligatoire,
    onChanged: (v) => setState(() {
      AffichageJeu.definirDesignationObligatoire(v);
    }),
  );

  Widget _buildAtoutObligatoire() => _buildInterrupteur(
    titre: context.l10n.atoutobligatoire,
    sousTitre: context.l10n.communjassmise,
    aide: context.l10n.atoutobligatoireaide,
    icone: Icons.rule,
    valeur: AffichageJeu.atoutObligatoire,
    onChanged: (v) => setState(() {
      AffichageJeu.definirAtoutObligatoire(v);
    }),
  );

  Widget _buildAtout(String mode) => _buildInterrupteur(
    titre: context.l10n.suividelatout,
    aide: mode == 'mise'
        ? context.l10n.suividelatoutaidemise
        : context.l10n.suividelatoutaidejass,
    icone: Icons.sync,
    valeur: AffichageJeu.atout(mode),
    onChanged: (v) => setState(() {
      AffichageJeu.definirAtout(mode, v);
    }),
  );

  Widget _buildJoueursVisibles() => ListTile(
    leading: const Icon(Icons.format_list_bulleted),
    title: Text(context.l10n.joueursvisibles, style: AppTypography.body),
    subtitle: Text(
      context.l10n.joueursvisiblesaide,
      style: AppTypography.caption,
    ),
    trailing: DropdownButton<int>(
      value: AffichageJeu.joueursVisibles,
      items: [
        for (
          var n = AffichageJeu.joueursVisiblesMin;
          n <= AffichageJeu.joueursVisiblesMax;
          n++
        )
          DropdownMenuItem(value: n, child: Text('$n')),
      ],
      onChanged: (v) => setState(() {
        if (v != null) AffichageJeu.definirJoueursVisibles(v);
      }),
    ),
  );

  Widget _buildPins() => _buildInterrupteur(
    titre: context.l10n.pinsjoueurs,
    sousTitre: context.l10n.tousjeux,
    aide: context.l10n.pinsjoueursaide,
    icone: Icons.military_tech,
    valeur: AffichageJeu.pins,
    onChanged: (v) => setState(() {
      AffichageJeu.definirPins(v);
    }),
  );

  Widget _buildNombrePins() => ListTile(
    leading: const Icon(Icons.filter_3),
    enabled: AffichageJeu.pins,
    title: Text(context.l10n.nombrepins, style: AppTypography.body),
    subtitle: Text(context.l10n.nombrepinsaide, style: AppTypography.caption),
    trailing: DropdownButton<int>(
      value: AffichageJeu.nombrePins,
      items: [
        for (
          var n = AffichageJeu.nombrePinsMin;
          n <= AffichageJeu.nombrePinsMax;
          n++
        )
          DropdownMenuItem(value: n, child: Text('$n')),
      ],
      onChanged: !AffichageJeu.pins
          ? null
          : (v) => setState(() {
              if (v != null) AffichageJeu.definirNombrePins(v);
            }),
    ),
  );

  Widget _buildChoixAffichage({
    required IconData icone,
    required String titre,
    required String aide,
    required AffichageNom valeur,
    required ValueChanged<AffichageNom> onChanged,
  }) => ListTile(
    leading: Icon(icone),
    title: Text(titre, style: AppTypography.body),
    subtitle: Text(
      '${context.l10n.communjassmise}. $aide',
      style: AppTypography.caption,
    ),
    trailing: DropdownButton<AffichageNom>(
      value: valeur,
      items: [
        for (final v in AffichageNom.values)
          DropdownMenuItem(
            value: v,
            child: Text(switch (v) {
              AffichageNom.actif => context.l10n.active,
              AffichageNom.desactive => context.l10n.desactive,
              AffichageNom.auto => context.l10n.auto,
            }),
          ),
      ],
      onChanged: (v) => setState(() {
        if (v != null) onChanged(v);
      }),
    ),
  );

  Widget _buildCartes() => ListTile(
    leading: const Icon(Icons.style),
    title: Text(context.l10n.cartes, style: AppTypography.body),
    subtitle: Text(context.l10n.cartesaide, style: AppTypography.caption),
    trailing: DropdownButton<bool>(
      value: AffichageJeu.cartesAllemandes,
      items: [
        for (final allemandes in [false, true])
          DropdownMenuItem(
            value: allemandes,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  color: AppColors.blanc,
                  padding: const EdgeInsets.all(AppSpacing.xxs),
                  child: SymboleCouleur(
                    CouleurCarte.coeur,
                    taille: AppIconSize.sm,
                    allemandes: allemandes,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  allemandes
                      ? context.l10n.cartesallemandes
                      : context.l10n.cartesromandes,
                ),
              ],
            ),
          ),
      ],
      onChanged: (v) => setState(() {
        AffichageJeu.definirCartesAllemandes(v ?? false);
      }),
    ),
  );

  Widget _buildSkinPomme() => ListTile(
    leading: const Icon(Icons.palette),
    title: Text(context.l10n.skinpommes, style: AppTypography.body),
    subtitle: Text(context.l10n.skinpommesaide, style: AppTypography.caption),
    trailing: ListeSkinPomme(
      valeur: AffichageJeu.skinPomme,
      onChoix: (s) => setState(() {
        AffichageJeu.definirSkinPomme(s);
      }),
    ),
  );

  Widget _buildTartesEtChips() => _buildInterrupteur(
    titre: context.l10n.tartesetchips,
    sousTitre: context.l10n.skinpommesaide,
    aide: context.l10n.tartesetchipsaide,
    icone: Icons.pie_chart,
    valeur: AffichageJeu.tartesEtChips,
    onChanged: (v) => setState(() {
      AffichageJeu.definirTartesEtChips(v);
    }),
  );

  Widget _buildTailleCartes() => ListTile(
    leading: const Icon(Icons.photo_size_select_large),
    title: Text(context.l10n.taillecartes, style: AppTypography.body),
    subtitle: Text(context.l10n.taillecartesaide, style: AppTypography.caption),
    trailing: DropdownButton<TailleCartes>(
      value: AffichageJeu.tailleCartes,
      items: [
        for (final v in TailleCartes.values)
          DropdownMenuItem(
            value: v,
            child: Text(switch (v) {
              TailleCartes.ecran => context.l10n.tailleecran,
              TailleCartes.petite => context.l10n.taillepetite,
              TailleCartes.moyenne => context.l10n.taillemoyenne,
              TailleCartes.grande => context.l10n.taillegrande,
            }),
          ),
      ],
      onChanged: (v) => setState(() {
        if (v != null) AffichageJeu.definirTailleCartes(v);
      }),
    ),
  );

  /// Affichage commun à tous les modes.
  List<Widget> _buildAffichageCommun() => [
    _buildCartes(),
    _buildTailleCartes(),
    _buildJoueursVisibles(),
    _buildPins(),
    _buildNombrePins(),
    _buildChoixAffichage(
      icone: Icons.person,
      titre: context.l10n.affichernomsjoueurs,
      aide: context.l10n.affichagenomaide,
      valeur: AffichageJeu.nomsJoueurs,
      onChanged: AffichageJeu.definirNomsJoueurs,
    ),
    _buildChoixAffichage(
      icone: Icons.group,
      titre: context.l10n.affichernomsequipes,
      aide: context.l10n.affichagenomaide,
      valeur: AffichageJeu.nomsEquipes,
      onChanged: AffichageJeu.definirNomsEquipes,
    ),
  ];

  Widget _buildObjectifBase(String mode) => ListTile(
    leading: const Icon(Icons.emoji_events),
    title: Text(context.l10n.objectifbase, style: AppTypography.body),
    subtitle: Text(context.l10n.objectifbaseaide, style: AppTypography.caption),
    trailing: SizedBox(
      width: 90,
      child: TextFormField(
        initialValue: '${AffichageJeu.objectifBase(mode)}',
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.end,
        style: AppTypography.bodyStrong,
        decoration: InputDecoration(
          isDense: true,
          hintText: '${AffichageJeu.objectifBaseInitial}',
          suffixText: ' ${context.l10n.pts}',
        ),
        // Vide ou 0 : retour à la valeur d'origine
        onChanged: (v) {
          final n = int.tryParse(v) ?? 0;
          AffichageJeu.definirObjectifBase(
            mode,
            n > 0 ? n : AffichageJeu.objectifBaseInitial,
          );
        },
      ),
    ),
  );

  Widget _buildEgalite() => _buildInterrupteur(
    titre: context.l10n.egalitealobjectif,
    sousTitre: context.l10n.communjassmise,
    aide: context.l10n.activersilesdeuxequipesdepassentlobjectifenmemetempsellessontegaliteespeutimportelescoredesactiversilesdeuxequipesdepassentlobjectifenmemetempslequipeaveclescoreleplushautgagnesilesdeuxequipesdepassentlobjectifaveclememescorealorsilyaegalite,
    icone: Icons.balance,
    valeur: _estEgaliter,
    onChanged: (v) {
      setState(() => _estEgaliter = v);
      widget.onEgaliterAObjectifChanged(v);
    },
  );

  Widget _buildClassementPomme() => _buildInterrupteur(
    titre: context.l10n.classementpommetitre,
    aide: context.l10n.classementpommeaide,
    icone: Icons.leaderboard,
    valeur: _classementPomme,
    onChanged: (v) {
      setState(() => _classementPomme = v);
      changerClassementPomme(v);
    },
  );

  Widget _buildDemandeNoms() => ListTile(
    leading: const Icon(Icons.record_voice_over),
    title: Text(context.l10n.demandenoms, style: AppTypography.body),
    subtitle: Text(
      '${context.l10n.communjassmise}. ${context.l10n.demandenomsaide}',
      style: AppTypography.caption,
    ),
    trailing: DropdownButton<DemandeNoms>(
      value: AffichageJeu.demandeNoms,
      items: [
        for (final d in DemandeNoms.values)
          DropdownMenuItem(
            value: d,
            child: Text(switch (d) {
              DemandeNoms.jamais => context.l10n.jamais,
              DemandeNoms.facultatif => context.l10n.facultatif,
              DemandeNoms.obligatoire => context.l10n.obligatoire,
            }),
          ),
      ],
      onChanged: (v) => setState(() {
        if (v != null) AffichageJeu.definirDemandeNoms(v);
      }),
    ),
  );

  /// Reste désactivé si le téléphone refuse la position.
  Future<void> _changerLieux(bool actif) async {
    if (!actif) {
      await Localisation.desactiver();
    } else {
      final resultat = await Localisation.activer();
      if (!mounted) return;
      switch (resultat) {
        case ResultatActivation.active:
          break;
        case ResultatActivation.refusee:
          afficherErreur(context, context.l10n.positionrefusee);
        case ResultatActivation.gpsEteint:
          afficherErreur(context, context.l10n.positioneteinte);
      }
    }
    if (mounted) setState(() {});
  }

  Widget _buildLieux() => _buildInterrupteur(
    titre: context.l10n.enregistrerlieux,
    sousTitre: context.l10n.tousjeux,
    aide: context.l10n.enregistrerlieuxaide,
    icone: Icons.location_on,
    valeur: Localisation.active,
    onChanged: _changerLieux,
  );

  Widget _buildBlindObligatoire() => _buildInterrupteur(
    titre: context.l10n.blindobligatoire,
    aide: context.l10n.blindobligatoireaide,
    icone: Icons.visibility_off,
    valeur: AffichageJeu.blindObligatoire,
    onChanged: (v) => setState(() {
      AffichageJeu.definirBlindObligatoire(v);
    }),
  );

  Widget _buildCurseurChute(
    ReglageChute reglage,
    IconData icone,
    String titre, {
    String? aide,
  }) {
    final valeur = reglage.valeur;
    return ListTile(
      leading: Icon(icone),
      title: Row(
        children: [
          Expanded(child: Text(titre, style: AppTypography.body)),
          Text(
            reglage == ReglageChute.cartes ? '$valeur' : '$valeur %',
            style: AppTypography.bodyStrong,
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (aide != null) Text(aide, style: AppTypography.caption),
          Slider(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            value: valeur.toDouble(),
            min: reglage.min.toDouble(),
            max: reglage.max.toDouble(),
            divisions: (reglage.max - reglage.min) ~/ reglage.pas,
            semanticFormatterCallback: (v) => '$titre ${v.round()}',
            onChanged: (v) => setState(() {
              reglage.definir(v.round());
            }),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildReglagesChute() {
    final l = context.l10n;
    return [
      _buildCurseurChute(ReglageChute.cartes, Icons.style, l.chutecartes),
      _buildCurseurChute(
        ReglageChute.poidsBoutons,
        Icons.fitness_center,
        l.chutepoidsboutons,
        aide: l.chutepoidsaide,
      ),
      _buildCurseurChute(
        ReglageChute.poidsCartes,
        Icons.fitness_center,
        l.chutepoidscartes,
      ),
      _buildCurseurChute(
        ReglageChute.gravite,
        Icons.arrow_downward,
        l.chutegravite,
      ),
      _buildCurseurChute(
        ReglageChute.rebond,
        Icons.sports_basketball,
        l.chuterebond,
      ),
      _buildCurseurChute(
        ReglageChute.secousses,
        Icons.vibration,
        l.chutesecousses,
      ),
      _buildCurseurChute(
        ReglageChute.impulsion,
        Icons.open_with,
        l.chuteimpulsion,
        aide: l.chuteimpulsionaide,
      ),
      TextButton.icon(
        onPressed: () => setState(() {
          ReglageChute.reinitialiser();
        }),
        icon: const Icon(Icons.restart_alt, size: AppIconSize.md),
        label: Text(l.reinitialiser),
      ),
    ];
  }

  /// Affichage d'un mode à équipes ('jass' ou 'mise').
  List<Widget> _buildAffichageEquipes(String mode) => [
    _buildDisposition(mode),
    _buildVuePoints(mode),
  ];

  /// Affichage d'un jeu sans équipes ('pomme' ou 'rams').
  List<Widget> _buildAffichageJoueurs(String mode) => [
    _buildVuePoints(mode),
    _buildProgression(mode),
  ];

  /// Règles communes à plusieurs jeux.
  List<Widget> _buildReglesCommunes() => [
    _buildForcerInfos(),
    _buildDesignationObligatoire(),
    _buildAtoutObligatoire(),
    _buildDemandeNoms(),
    const Divider(),
    _buildEgalite(),
    _buildChoixAffichage(
      icone: Icons.emoji_events,
      titre: context.l10n.saisieobjectif,
      aide: context.l10n.saisieobjectifaide,
      valeur: AffichageJeu.saisieObjectif,
      onChanged: AffichageJeu.definirSaisieObjectif,
    ),
  ];

  /// Règles d'un mode à équipes ('jass' ou 'mise').
  List<Widget> _buildReglesEquipes(String mode) => [
    _buildAtout(mode),
    _buildObjectifBase(mode),
  ];

  Widget _buildTitre(String titre) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xs,
      AppSpacing.lg,
      AppSpacing.xs,
      AppSpacing.sm,
    ),
    child: Semantics(
      header: true,
      child: Text(titre, style: AppTypography.headline),
    ),
  );

  /// ORDRE des réglages : déplacer une ligne pour réorganiser.
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: BarreApp(l.parametres),
      body: SafeArea(top: false, child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _buildTitre(l.affichage),
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Column(
              children: [
                _buildSelecteurTheme(),
                _buildThemeActif(),
                _buildSelecteurLangue(),
                _buildRetourHaptique(),
              ],
            ),
          ),
          _buildSectionMode(l.commun, _buildAffichageCommun()),
          _buildSectionMode(l.jass, _buildAffichageEquipes('jass')),
          _buildSectionMode(l.mise, _buildAffichageEquipes('mise')),
          _buildSectionMode(l.pomme, _buildAffichageJoueurs('pomme')),
          _buildSectionMode(l.rams, _buildAffichageJoueurs('rams')),
          _buildTitre(l.regles),
          _buildSectionMode(l.commun, _buildReglesCommunes()),
          _buildSectionMode(l.jass, _buildReglesEquipes('jass')),
          _buildSectionMode(l.mise, _buildReglesEquipes('mise')),
          _buildSectionMode(l.pomme, [
            _buildClassementPomme(),
            _buildBlindObligatoire(),
          ]),
          _buildTitre(l.autresparametres),
          _buildSectionMode(l.cartedesparties, [_buildLieux()]),
          _buildSectionMode('${l.pomme} · ${l.rams}', [
            _buildSkinPomme(),
            _buildTartesEtChips(),
          ]),
          _buildSectionMode(l.ramasse36, _buildReglagesChute()),
        ],
      )),
    );
  }
}
