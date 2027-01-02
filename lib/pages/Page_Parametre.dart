/// ============================================================================
/// Page_Parametre.dart — Réglages de l'application et des jeux.
///
/// Contenu principal :
///  - _changerTheme() / _ouvrirEditeur() / _confirmerSuppressionTheme()
///  - _choix() / _interrupteur() : une ligne, avec sa recherche.
///  - _disposition() / _points() / _progression() / _atout() / _objectif() :
///    réglages valables pour un ou plusieurs jeux.
///  - _volume() : effets sonores, avec un exemple.
///  - _general() / _affichage() / _regles() / _avance() / _jeuParJeu() /
///    _chute() : ORDRE et contenu de chaque menu.
///  - _buildResultats() : réglages trouvés par la recherche.
///  - build() : ORDRE des menus.
///
/// Un réglage n'apparaît qu'une fois : ici pour tous les jeux, et jeu par jeu
/// dans « Avancé ». Lignes : widgets/reglages.dart.
/// ============================================================================
library;

import 'package:flutter/material.dart';
import '../l10n/l10n_ext.dart';
import '../localisation.dart';
import '../main.dart';
import '../models/affichage_jeu.dart';
import '../models/couleur_carte.dart';
import '../models/recherche.dart';
import '../models/reglage_chute.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typography.dart';
import '../theme/effets_sonores.dart';
import '../theme/retour_haptique.dart';
import '../widgets/barre_app.dart';
import '../widgets/champ_recherche.dart';
import '../widgets/confirmation.dart';
import '../widgets/couleurs_cartes.dart';
import '../widgets/etiquette.dart';
import '../widgets/icone_pomme.dart';
import '../widgets/messages.dart';
import '../widgets/reglages.dart';
import 'Page_Theme_Personnalise.dart';

/// Jeux concernés par un réglage.
const _equipes = ['jass', 'mise'];
const _joueurs = ['pomme', 'rams'];
const _tous = [..._equipes, ..._joueurs];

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
  String _recherche = '';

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

  // ================= LIGNES =================
  Reglage _choix<T>({
    required IconData icone,
    required String titre,
    String aide = '',
    required T? valeur,
    required List<T> valeurs,
    required String Function(T valeur) nom,
    Widget Function(T valeur)? dessin,
    required ValueChanged<T> onChoix,
    bool actif = true,
  }) => Reglage(
    titre: titre,
    aide: aide,
    ligne: LigneChoix<T>(
      icone: icone,
      titre: titre,
      aide: aide,
      valeur: valeur,
      valeurs: valeurs,
      nom: nom,
      dessin: dessin,
      actif: actif,
      onChoix: (v) => setState(() {
        onChoix(v);
      }),
    ),
  );

  Reglage _interrupteur({
    required IconData icone,
    required String titre,
    String aide = '',
    required bool valeur,
    required ValueChanged<bool> onChanged,
  }) => Reglage(
    titre: titre,
    aide: aide,
    ligne: LigneInterrupteur(
      icone: icone,
      titre: titre,
      aide: aide,
      valeur: valeur,
      onChanged: (v) => setState(() {
        onChanged(v);
      }),
    ),
  );

  String _nomJeu(String mode) => switch (mode) {
    'jass' => context.l10n.jass,
    'mise' => context.l10n.mise,
    'pomme' => context.l10n.pomme,
    _ => context.l10n.rams,
  };

  /// Explication d'un réglage qui vaut pour plusieurs jeux d'un coup.
  String _aideJeux(List<String> modes, [String aide = '']) => [
    if (aide.isNotEmpty) aide,
    if (modes.length > 1) ...[
      modes.map(_nomJeu).join(', '),
      context.l10n.selonlejeuaide,
    ],
  ].join('\n\n');

  // ================= APPARENCE =================
  Widget _buildPastille(PaletteTheme? palette) => Container(
    width: AppIconSize.sm,
    height: AppIconSize.sm,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.discret),
      gradient: LinearGradient(
        colors: palette == null
            ? const [AppColors.blanc, AppColors.noir]
            : [palette.fond, palette.accent],
        stops: const [0.5, 0.5],
      ),
    ),
  );

  /// Thèmes de base + thèmes créés + « Ajouter ».
  Reglage _theme() {
    final perso = {for (final t in themesPerso.value) 'perso:${t.id}': t};
    final deBase = {
      for (final t in ThemeApp.values)
        if (t != ThemeApp.personnalise) t.name: t,
    };
    final cles = [...deBase.keys, ...perso.keys, _cleAjouter];
    return _choix<String>(
      icone: Icons.palette,
      titre: context.l10n.theme,
      valeur: cles.contains(_cleTheme) ? _cleTheme : ThemeApp.systeme.name,
      valeurs: cles,
      nom: (cle) => cle == _cleAjouter
          ? context.l10n.ajouteruntheme
          : perso[cle]?.nom ?? _nomTheme(deBase[cle]!, context.l10n),
      dessin: (cle) => cle == _cleAjouter
          ? Icon(Icons.add_circle_outline, size: AppIconSize.sm)
          : _buildPastille(
              // « Système » : couleurs d'Android, ou blanc et noir sans elles
              cle == ThemeApp.systeme.name && couleursSysteme != null
                  ? paletteSysteme(MediaQuery.platformBrightnessOf(context))
                  : perso[cle]?.palette ?? palettesThemes[deBase[cle]],
            ),
      onChoix: _changerTheme,
    );
  }

  /// Modifier / supprimer le thème personnalisé actif.
  Reglage? _themeActif() {
    final theme = themesPerso.value
        .where((t) => 'perso:${t.id}' == _cleTheme)
        .firstOrNull;
    if (theme == null) return null;
    return Reglage(
      titre: theme.nom,
      ligne: ListTile(
        leading: const Icon(Icons.brush),
        title: Text(theme.nom, maxLines: 1, overflow: TextOverflow.ellipsis),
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
      ),
    );
  }

  Reglage _langue() {
    final locale = widget.actuelLocale ?? Localizations.localeOf(context);
    final code = locale.countryCode != null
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
    return _choix<String>(
      icone: Icons.language,
      titre: context.l10n.langue,
      valeur: langues.containsKey(code) ? code : 'fr',
      valeurs: langues.keys.toList(),
      nom: (c) => langues[c]!,
      onChoix: widget.onLanguageChanged,
    );
  }

  String _nomTaille(TailleInterface t) => switch (t) {
    TailleInterface.petite => context.l10n.taillepetite,
    TailleInterface.moyenne => context.l10n.taillemoyenne,
    TailleInterface.grande => context.l10n.taillegrande,
  };

  /// Un exemple s'entend quand on lâche le curseur.
  Reglage _volume() {
    final l = context.l10n;
    final volume = Sons.volume;
    return Reglage(
      titre: l.effetssonores,
      aide: l.effetssonoresaide,
      ligne: LigneCurseur(
        icone: volume == 0 ? Icons.volume_off : Icons.volume_up,
        titre: l.effetssonores,
        aide: l.effetssonoresaide,
        valeur: volume,
        min: 0,
        max: Sons.volumeMax,
        pas: Sons.pasVolume,
        texte: volume == 0 ? l.desactive : '$volume %',
        onChanged: (v) => setState(() {
          Sons.definirVolume(v);
        }),
        onFini: () => Sons.jouer(Son.pli),
      ),
    );
  }

  // ================= RÉGLAGES D'UN OU PLUSIEURS JEUX =================
  Reglage _disposition(List<String> modes) => _choix<Disposition>(
    icone: Icons.swap_vert,
    titre: context.l10n.dispositionecran,
    aide: _aideJeux(modes, context.l10n.dispositionecranaide),
    valeur: AffichageJeu.commun(modes, AffichageJeu.disposition),
    valeurs: Disposition.values,
    nom: (d) => switch (d) {
      Disposition.normal => context.l10n.dispositionnormale,
      Disposition.faceAFace => context.l10n.dispositionfaceaface,
      Disposition.memeSens => context.l10n.dispositionmemesens,
    },
    onChoix: (d) {
      for (final m in modes) {
        AffichageJeu.definirDisposition(m, d);
      }
    },
  );

  Reglage _points(List<String> modes) => _choix<bool>(
    icone: Icons.donut_large,
    titre: context.l10n.affichagedespoints,
    aide: _aideJeux(modes),
    valeur: AffichageJeu.commun(modes, AffichageJeu.barres),
    valeurs: const [false, true],
    nom: (barres) => barres
        ? context.l10n.affichagebarres
        : modes.every(_equipes.contains)
        ? context.l10n.affichagecercles
        : modes.every(_joueurs.contains)
        ? context.l10n.affichagechiffres
        : context.l10n.cerclesouchiffres,
    onChoix: (barres) {
      for (final m in modes) {
        AffichageJeu.definirBarres(m, barres);
      }
    },
  );

  Reglage _progression(List<String> modes) => _choix<Progression>(
    icone: Icons.linear_scale,
    titre: context.l10n.progression,
    aide: _aideJeux(modes, context.l10n.progressionaide),
    valeur: AffichageJeu.commun(modes, AffichageJeu.progression),
    valeurs: Progression.values,
    nom: (p) => switch (p) {
      Progression.barre => context.l10n.progressionbarre,
      Progression.fond => context.l10n.progressionfond,
      Progression.desactivee => context.l10n.desactive,
    },
    onChoix: (p) {
      for (final m in modes) {
        AffichageJeu.definirProgression(m, p);
      }
    },
  );

  Reglage _atout(List<String> modes) => _choix<bool>(
    icone: Icons.sync,
    titre: context.l10n.suividelatout,
    aide: _aideJeux(modes, [
      for (final m in modes)
        '${modes.length > 1 ? '${_nomJeu(m)} : ' : ''}'
            '${m == 'mise' ? context.l10n.suividelatoutaidemise : context.l10n.suividelatoutaidejass}',
    ].join('\n\n')),
    valeur: AffichageJeu.commun(modes, AffichageJeu.atout),
    valeurs: const [true, false],
    nom: (v) => v ? context.l10n.active : context.l10n.desactive,
    onChoix: (v) {
      for (final m in modes) {
        AffichageJeu.definirAtout(m, v);
      }
    },
  );

  Reglage _objectif(List<String> modes) {
    final titre = context.l10n.objectifbase;
    final aide = _aideJeux(modes, context.l10n.objectifbaseaide);
    return Reglage(
      titre: titre,
      aide: aide,
      ligne: LigneNombre(
        icone: Icons.emoji_events,
        titre: titre,
        aide: aide,
        valeur: AffichageJeu.commun(modes, AffichageJeu.objectifBase),
        origine: AffichageJeu.objectifBaseInitial,
        onChoix: (n) => setState(() {
          for (final m in modes) {
            AffichageJeu.definirObjectifBase(m, n);
          }
        }),
      ),
    );
  }

  Reglage _affichageNom({
    required IconData icone,
    required String titre,
    required String aide,
    required AffichageNom valeur,
    required ValueChanged<AffichageNom> onChoix,
  }) => _choix<AffichageNom>(
    icone: icone,
    titre: titre,
    aide: '${context.l10n.communjassmise}. $aide',
    valeur: valeur,
    valeurs: AffichageNom.values,
    nom: (v) => switch (v) {
      AffichageNom.actif => context.l10n.active,
      AffichageNom.desactive => context.l10n.desactive,
      AffichageNom.auto => context.l10n.auto,
    },
    onChoix: onChoix,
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

  // ================= CONTENU DES MENUS =================
  List<Reglage> _general() {
    final l = context.l10n;
    return [
      _theme(),
      ?_themeActif(),
      _langue(),
      _choix<TailleInterface>(
        icone: Icons.format_size,
        titre: l.tailletexte,
        aide: l.tailletexteaide,
        valeur: AffichageJeu.tailleTexte,
        valeurs: TailleInterface.values,
        nom: _nomTaille,
        onChoix: AffichageJeu.definirTailleTexte,
      ),
      _choix<TailleInterface>(
        icone: Icons.category,
        titre: l.tailleicones,
        aide: l.tailleiconesaide,
        valeur: AffichageJeu.tailleIcones,
        valeurs: TailleInterface.values,
        nom: _nomTaille,
        onChoix: AffichageJeu.definirTailleIcones,
      ),
      _interrupteur(
        icone: Icons.vibration,
        titre: l.retourhaptique,
        aide: l.retourhaptiqueaide,
        valeur: RetourHaptique.actif,
        onChanged: RetourHaptique.definirActif,
      ),
      _volume(),
    ];
  }

  List<Reglage> _affichage() {
    final l = context.l10n;
    return [
      _disposition(_equipes),
      _points(_tous),
      _progression(_joueurs),
      _choix<bool>(
        icone: Icons.show_chart,
        titre: l.unitegraphique,
        aide: l.unitegraphiqueaide,
        valeur: AffichageJeu.graphiqueParActions,
        valeurs: const [false, true],
        nom: (actions) => actions ? l.uniteactions : l.unitetemps,
        onChoix: AffichageJeu.definirGraphiqueParActions,
      ),
      _choix<bool>(
        icone: Icons.style,
        titre: l.cartes,
        aide: l.cartesaide,
        valeur: AffichageJeu.cartesAllemandes,
        valeurs: const [false, true],
        nom: (allemandes) =>
            allemandes ? l.cartesallemandes : l.cartesromandes,
        dessin: (allemandes) => Container(
          color: AppColors.blanc,
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: SymboleCouleur(
            CouleurCarte.coeur,
            taille: AppIconSize.sm,
            allemandes: allemandes,
          ),
        ),
        onChoix: AffichageJeu.definirCartesAllemandes,
      ),
      _choix<SkinPomme>(
        icone: Icons.brush,
        titre: l.skinpommes,
        aide: l.skinpommesaide,
        valeur: AffichageJeu.skinPomme,
        valeurs: SkinPomme.values,
        nom: (s) => nomPomme(l, s),
        dessin: (s) => IconePomme(skin: s, taille: AppIconSize.sm),
        onChoix: AffichageJeu.definirSkinPomme,
      ),
      _interrupteur(
        icone: Icons.format_strikethrough,
        titre: l.barresannulees,
        aide: '${l.skinpommesaide}. ${l.barresannuleesaide}',
        valeur: AffichageJeu.barresAnnulees,
        onChanged: AffichageJeu.definirBarresAnnulees,
      ),
      _interrupteur(
        icone: Icons.military_tech,
        titre: l.pinsjoueurs,
        aide: l.pinsjoueursaide,
        valeur: AffichageJeu.pins,
        onChanged: AffichageJeu.definirPins,
      ),
    ];
  }

  List<Reglage> _regles() {
    final l = context.l10n;
    return [
      _interrupteur(
        icone: Icons.fact_check,
        titre: l.forcerinfos,
        aide: l.forcerinfosaide,
        valeur: AffichageJeu.forcerInfos,
        onChanged: AffichageJeu.definirForcerInfos,
      ),
      _choix<DemandeNoms>(
        icone: Icons.record_voice_over,
        titre: l.demandenoms,
        aide: '${l.communjassmise}. ${l.demandenomsaide}',
        valeur: AffichageJeu.demandeNoms,
        valeurs: DemandeNoms.values,
        nom: (d) => switch (d) {
          DemandeNoms.jamais => l.jamais,
          DemandeNoms.facultatif => l.facultatif,
          DemandeNoms.obligatoire => l.obligatoire,
        },
        onChoix: AffichageJeu.definirDemandeNoms,
      ),
      _atout(_equipes),
      _objectif(_equipes),
      _interrupteur(
        icone: Icons.balance,
        titre: l.egalitealobjectif,
        aide:
            '${l.communjassmise}. ${l.activersilesdeuxequipesdepassentlobjectifenmemetempsellessontegaliteespeutimportelescoredesactiversilesdeuxequipesdepassentlobjectifenmemetempslequipeaveclescoreleplushautgagnesilesdeuxequipesdepassentlobjectifaveclememescorealorsilyaegalite}',
        valeur: _estEgaliter,
        onChanged: (v) {
          _estEgaliter = v;
          widget.onEgaliterAObjectifChanged(v);
        },
      ),
      _interrupteur(
        icone: Icons.leaderboard,
        titre: l.classementpommetitre,
        aide: l.classementpommeaide,
        valeur: _classementPomme,
        onChanged: (v) {
          _classementPomme = v;
          changerClassementPomme(v);
        },
      ),
    ];
  }

  List<Reglage> _avance() {
    final l = context.l10n;
    return [
      _interrupteur(
        icone: Icons.rule,
        titre: l.atoutobligatoire,
        aide: '${l.communjassmise}. ${l.atoutobligatoireaide}',
        valeur: AffichageJeu.atoutObligatoire,
        onChanged: AffichageJeu.definirAtoutObligatoire,
      ),
      _interrupteur(
        icone: Icons.person_pin,
        titre: l.designationobligatoire,
        aide: l.designationobligatoireaide,
        valeur: AffichageJeu.designationObligatoire,
        onChanged: AffichageJeu.definirDesignationObligatoire,
      ),
      _interrupteur(
        icone: Icons.visibility_off,
        titre: l.blindobligatoire,
        aide: l.blindobligatoireaide,
        valeur: AffichageJeu.blindObligatoire,
        onChanged: AffichageJeu.definirBlindObligatoire,
      ),
      _affichageNom(
        icone: Icons.flag,
        titre: l.saisieobjectif,
        aide: l.saisieobjectifaide,
        valeur: AffichageJeu.saisieObjectif,
        onChoix: AffichageJeu.definirSaisieObjectif,
      ),
      _affichageNom(
        icone: Icons.person,
        titre: l.affichernomsjoueurs,
        aide: l.affichagenomaide,
        valeur: AffichageJeu.nomsJoueurs,
        onChoix: AffichageJeu.definirNomsJoueurs,
      ),
      _affichageNom(
        icone: Icons.group,
        titre: l.affichernomsequipes,
        aide: l.affichagenomaide,
        valeur: AffichageJeu.nomsEquipes,
        onChoix: AffichageJeu.definirNomsEquipes,
      ),
      _choix<int>(
        icone: Icons.format_list_bulleted,
        titre: l.joueursvisibles,
        aide: l.joueursvisiblesaide,
        valeur: AffichageJeu.joueursVisibles,
        valeurs: [
          for (
            var n = AffichageJeu.joueursVisiblesMin;
            n <= AffichageJeu.joueursVisiblesMax;
            n++
          )
            n,
        ],
        nom: (n) => '$n',
        onChoix: AffichageJeu.definirJoueursVisibles,
      ),
      _choix<int>(
        icone: Icons.filter_3,
        titre: l.nombrepins,
        aide: l.nombrepinsaide,
        actif: AffichageJeu.pins,
        valeur: AffichageJeu.nombrePins,
        valeurs: [
          for (
            var n = AffichageJeu.nombrePinsMin;
            n <= AffichageJeu.nombrePinsMax;
            n++
          )
            n,
        ],
        nom: (n) => '$n',
        onChoix: AffichageJeu.definirNombrePins,
      ),
      _choix<TailleCartes>(
        icone: Icons.photo_size_select_large,
        titre: l.taillecartes,
        aide: l.taillecartesaide,
        valeur: AffichageJeu.tailleCartes,
        valeurs: TailleCartes.values,
        nom: (t) => switch (t) {
          TailleCartes.ecran => l.tailleecran,
          TailleCartes.petite => l.taillepetite,
          TailleCartes.moyenne => l.taillemoyenne,
          TailleCartes.grande => l.taillegrande,
        },
        onChoix: AffichageJeu.definirTailleCartes,
      ),
      _interrupteur(
        icone: Icons.pie_chart,
        titre: l.tartesetchips,
        aide: '${l.skinpommesaide}. ${l.tartesetchipsaide}',
        valeur: AffichageJeu.tartesEtChips,
        onChanged: AffichageJeu.definirTartesEtChips,
      ),
      _interrupteur(
        icone: Icons.location_on,
        titre: l.enregistrerlieux,
        aide: l.enregistrerlieuxaide,
        valeur: Localisation.active,
        onChanged: _changerLieux,
      ),
    ];
  }

  /// Les réglages généraux, pour un seul jeu.
  List<Reglage> _jeuParJeu(String mode) => [
    if (_equipes.contains(mode)) _disposition([mode]),
    _points([mode]),
    if (_joueurs.contains(mode)) _progression([mode]),
    if (_equipes.contains(mode)) ...[_atout([mode]), _objectif([mode])],
  ];

  List<Reglage> _chute() {
    final l = context.l10n;
    return [
      for (final (reglage, icone, titre, aide) in [
        (ReglageChute.cartes, Icons.style, l.chutecartes, ''),
        (
          ReglageChute.poidsBoutons,
          Icons.fitness_center,
          l.chutepoidsboutons,
          l.chutepoidsaide,
        ),
        (
          ReglageChute.poidsCartes,
          Icons.fitness_center,
          l.chutepoidscartes,
          l.chutepoidsaide,
        ),
        (ReglageChute.gravite, Icons.arrow_downward, l.chutegravite, ''),
        (ReglageChute.rebond, Icons.sports_basketball, l.chuterebond, ''),
        (ReglageChute.secousses, Icons.vibration, l.chutesecousses, ''),
        (
          ReglageChute.impulsion,
          Icons.open_with,
          l.chuteimpulsion,
          l.chuteimpulsionaide,
        ),
      ])
        Reglage(
          titre: titre,
          aide: aide,
          ligne: _buildCurseurChute(reglage, icone, titre, aide: aide),
        ),
      Reglage(
        titre: l.reinitialiser,
        ligne: TextButton.icon(
          onPressed: () => setState(() {
            ReglageChute.reinitialiser();
          }),
          icon: Icon(Icons.restart_alt, size: AppIconSize.md),
          label: Text(l.reinitialiser),
        ),
      ),
    ];
  }

  // ================= ÉLÉMENTS VISUELS =================
  Widget _buildCurseurChute(
    ReglageChute reglage,
    IconData icone,
    String titre, {
    String aide = '',
  }) {
    final valeur = reglage.valeur;
    return LigneCurseur(
      icone: icone,
      titre: titre,
      aide: aide,
      valeur: valeur,
      min: reglage.min,
      max: reglage.max,
      pas: reglage.pas,
      texte: reglage == ReglageChute.cartes ? '$valeur' : '$valeur %',
      onChanged: (v) => setState(() {
        reglage.definir(v);
      }),
    );
  }

  Widget _buildCarte(List<Widget> lignes) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: lignes,
    ),
  );

  List<Widget> _lignes(List<Reglage> reglages) => [
    for (final r in reglages) r.ligne,
  ];

  Widget _buildMenu(IconData icone, String titre, List<Widget> lignes) =>
      _buildCarte([
        ExpansionTile(
          onExpansionChanged: Sons.deplier,
          key: PageStorageKey(titre),
          shape: const Border(),
          leading: Icon(icone),
          title: Text(titre, style: AppTypography.subtitle),
          children: lignes,
        ),
      ]);

  Widget _buildMenuJeu(String mode) => ExpansionTile(
    onExpansionChanged: Sons.deplier,
    key: PageStorageKey('jeu_$mode'),
    shape: const Border(),
    leading: const Icon(Icons.tune),
    title: Text(_nomJeu(mode), style: AppTypography.bodyStrong),
    children: _lignes(_jeuParJeu(mode)),
  );

  Widget _buildRecherche() => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: ChampRecherche(
      indice: context.l10n.rechercherreglage,
      onChanged: (v) => setState(() => _recherche = v),
    ),
  );

  /// Tous les réglages trouvés, menu par menu, même s'ils sont fermés.
  List<Widget> _buildResultats() {
    final l = context.l10n;
    final groupes = [
      (l.general, _general()),
      (l.affichagedesparties, _affichage()),
      (l.regles, _regles()),
      (l.avance, _avance()),
      for (final m in _tous) ('${l.avance} · ${_nomJeu(m)}', _jeuParJeu(m)),
      (l.ramasse36, _chute()),
    ];
    final trouves = [
      for (final (titre, reglages) in groupes)
        (
          titre,
          reglages
              .where((r) => correspond(_recherche, [titre, r.titre, r.aide]))
              .toList(),
        ),
    ].where((g) => g.$2.isNotEmpty);
    return [
      for (final (titre, reglages) in trouves) ...[
        TitreGroupe(titre),
        _buildCarte(_lignes(reglages)),
      ],
      if (trouves.isEmpty)
        Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            l.aucunreglage,
            textAlign: TextAlign.center,
            style: AppTypography.body,
          ),
        ),
    ];
  }

  /// ORDRE des menus : déplacer une ligne pour réorganiser.
  List<Widget> _buildMenus() {
    final l = context.l10n;
    return [
      TitreGroupe(l.general),
      _buildCarte(_lignes(_general())),
      TitreGroupe(l.partie),
      _buildMenu(
        Icons.dashboard,
        l.affichagedesparties,
        _lignes(_affichage()),
      ),
      _buildMenu(Icons.gavel, l.regles, _lignes(_regles())),
      _buildMenu(Icons.build, l.avance, [
        ..._lignes(_avance()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TitreGroupe(l.jeuparjeu),
          ),
        ),
        for (final m in _tous) _buildMenuJeu(m),
      ]),
      _buildMenu(Icons.layers, l.ramasse36, _lignes(_chute())),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarreApp(context.l10n.parametres),
    body: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          children: [
            _buildRecherche(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                children: _recherche.trim().isEmpty
                    ? _buildMenus()
                    : _buildResultats(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
