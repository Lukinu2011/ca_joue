> ⚠️ **OBSOLÈTE** : ce document n'est plus tenu à jour et n'est gardé que pour mémoire.
> Les règles en vigueur sont dans `.claude/skills/regles-noteapp/SKILL.md`. Ne pas suivre ni modifier ce fichier.

# Règles de code et direction artistique (à lire avant toute modification)

## 1. Arborescence

```
lib/
  main.dart                  démarrage et réglages globaux
  theme/                     app_theme, app_typography, app_dimensions, app_colors
  l10n/                      app_{fr,en,de}.arb, l10n_ext.dart
  models/                    entree_point, annonces
  widgets/                   composants communs (barre, boutons, joueurs, sauvegardes…)
    jeu_equipes/             composants Jass + Mise
    pomme/                   composants Pomme
  pages/                     écrans ; jass/, mise/, pomme/, commun/ (bases partagées)
  compte_joueur, gestionnaire_comptes, partie_enregistree, partie_stat
```

## 2. Créer un fichier

- **Emplacement** : écran dans `pages/`, élément réutilisable dans `widgets/`, donnée dans `models/`.
- **Nommage** : pages `Page_Nom.dart` / `class Page_Nom` (convention existante) ; autres fichiers en `snake_case`, classes en `UpperCamelCase`, identifiants métier en français.
- **Ordre** : en-tête, `library;`, imports (dart, package, projet), types, widget, état.
- **En-tête obligatoire**, à tenir à jour :

```dart
/// ============================================================================
/// nom_du_fichier.dart — Rôle en une phrase.
///
/// Contenu principal :
///  - fonction() : utilité.
/// ============================================================================
library;
```

- **Ordre dans un état** : champs, cycle de vie, valeurs calculées, logique, sauvegarde, fenêtres, éléments visuels, `build`.

## 3. Découpage visuel

- Un élément visuel = une fonction `_build…` / `construire…` ou un widget dédié.
- Un élément ne décide pas de sa position : la disposition est dans **une seule** fonction.
- Un élément utilisé deux fois va dans `widgets/`.
- La logique ne construit pas de widgets ; les widgets reçoivent des valeurs et des callbacks.

## 4. Disposition des écrans (où réorganiser)

| Écran | Fonction à modifier | Zones, de haut en bas |
|---|---|---|
| Jass + Mise (jeu) | `EtatJeuEquipes._buildDisposition()` | équipes, objectif, scores, saisie, validation, annonces ; historique fixe en bas |
| Jass + Mise (setup) | `EtatConfigEquipes.construireElements()` | nom, objectif(s), noms d'équipes, joueurs, actions partie, actions configuration |
| Pomme (setup) | `_Page_Pomme_setupState.construireElements()` | nom, objectif, joueurs, actions |
| Pomme (jeu) | `_Page_Pomme_gameState._buildDisposition()` | objectif, liste des joueurs |
| Accueil | `Page_Acceuil._buildMenu()` | titre, boutons |
| Paramètres | `build()` | thème, langue, règles |
| Joueurs | `build()` | recherche, liste, bouton « + » |
| Thème | `build()` | aperçu, nom, mode sombre, couleurs, cercles, boutons |
| Statistiques | `Page_Statistiques.build()` | sélecteurs, tri, filtres, liste |

| Jass + Mise (face à face) | `EtatJeuEquipes._buildFaceAFace()` | équipe 2 retournée, `BandeCentrale`, équipe 1 |
| Moitié d'une équipe | `MoitieEquipe.build()` | nom, score, objectif, annonces (du milieu vers le bord) |

Mode face à face :
- Les deux moitiés sont le même widget ; celle du haut est dans `RotatedBox(quarterTurns: 2)`. Aucune barre d'application.
- Marge haute et basse identiques (`margeSymetrique`) pour garder la bande au milieu du téléphone.
- Toute fenêtre d'annonce passe par `PanneauDemiEcran` (paramètre `demiEcran`).

Réglages d'affichage : `models/affichage_jeu.dart` (un par mode). Un nouveau réglage s'ajoute là, dans `MenuPartie` (option cochable) **et** dans la section du mode de `Page_Parametre`.

Comportements à conserver :
- Le corps défile ; l'historique Jass / Mise reste en bas.
- Saisie Jass / Mise : l'autre champ reçoit `157 − valeur` ; `257` = match (l'autre vaut 0).
- Chaque modification d'une partie déclenche la sauvegarde automatique.

**Jass et Mise partagent tout.** Un changement visuel se fait dans `pages/commun/` ou `widgets/jeu_equipes/`, jamais dans `Page_Jass_game` ou `Page_Mise_game`. Une différence voulue passe par un membre abstrait (ex. `objectifsSepares`, `avecMelange`).

## 5. Typographie (`theme/app_typography.dart`)

Police unique : `AppTypography.police`. **Aucune `fontSize` ni `fontFamily` en dehors de ce fichier.**

| Style | Taille / graisse | Usage |
|---|---|---|
| `display` | 40 / 700 | titre de l'application |
| `menu` | 28 / 600 | boutons de menu |
| `headline` | 22 / 600 | barre d'application, grand total |
| `title` | 18 / 700 | section, dialogue |
| `subtitle` | 16 / 700 | carte, équipe |
| `body` / `bodyStrong` | 14 / 400 · 700 | texte courant |
| `caption` / `captionStrong` | 12 / 400 · 700 | secondaire |
| `micro` | 10 / 700 | sous une icône |
| `button` | 16 / 700 | bouton |
| `buttonLarge` | 20 / 800 | boutons d'annonces |
| `score` | 20 / 800 | scores |

Couleur : `AppTypography.body.copyWith(color: …)`.

## 6. Couleurs, espacements, formes

- **Couleurs du thème** : `Theme.of(context).colorScheme` et `extension<ThemeCouleurs>()`. Ne jamais supposer un fond clair.
- **Couleurs d'état** : `AppColors` (`danger`, `succes`, `edition`, `annonce` orange, `special` violet, `pli` bleu, `discret`). Jass et Mise : mêmes codes.
- **Scores** : anneau de l'équipe par-dessus celui de l'adversaire, couleurs issues du thème.
- **Espacements** : `AppSpacing` (2, 4, 8, 12, 16, 24).
- **Arrondis** : `AppRadius` (6, 8, 12, 20, 30) ; cartes d'équipe `carteEquipe1` / `carteEquipe2`.
- **Ombres** : `AppElevation` (2, 3, 6, 10). **Icônes** : `AppIconSize` (16, 20, 24, 30).
- **Boutons** : `context.boutons.<style>`, pas de `styleFrom` de couleur dans les pages.
- **Barre** : toujours `BarreApp`. **Confirmation** : `confirmer()`. **Messages** : `afficherSucces()` / `afficherErreur()`.
- **Interdit** : valeur hors charte. S'il en manque une, l'ajouter d'abord dans `theme/`. Exception : dimensions de dessin (bâtons, podium, proportions d'écran).

## 7. Textes et traductions

- Aucun texte visible en dur : `context.l10n.maCle` (import `l10n/l10n_ext.dart`).
- Ajouter la clé dans **les trois** `.arb`. Clés en français, minuscules, collées (`supprimerlapartie`).
- Paramètres : `{nom}` avec métadonnées `@cle` ; pluriels en syntaxe ICU. Ne pas concaténer des bouts de phrase.
- Dans `initState`, les traductions ne sont pas accessibles (utiliser `didChangeDependencies`).
- Exceptions : noms des langues, valeurs enregistrées.

## 8. À ne jamais casser

- Les clés d'annonces (`models/annonces.dart`) sont **enregistrées** et servent aux statistiques : on traduit seulement l'affichage (`libelleAnnonce`).
- Les clés de stockage et les champs JSON (voir `PAGES_AND_NAVIGATION.md`).
- Les signatures `sauvegarderlaconfigauto()` et `peutcharger()`.
- Après modification : `flutter gen-l10n`, `flutter analyze`, puis essai sur appareil.

## 9. À la fin des modifications
- Noter dans le fichier changement.txt les changement exercer.
- Mettre à jour PAGES_AND_NAVIGATION.md

## 10. Toujours enregistré le plus d'information des parties pour les statistiques en prennant le moins de place
