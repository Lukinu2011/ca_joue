---
name: regles-noteapp
description: Règles de code et direction artistique de l'app Flutter ca_joue (Jass, Mise, Pomme). À utiliser AVANT toute création ou modification de code, d'écran, de widget, de couleur, de texte, de traduction ou de données enregistrées dans lib/, même pour un petit changement.
---

# Règles de code et direction artistique

À appliquer à chaque modification de `lib/`. Avant de commencer, lire aussi `docs/PAGES_AND_NAVIGATION.md` si la demande touche une page, une navigation, une fenêtre ou une clé de stockage.

Ne modifier que ce que la demande concerne. Si du code voisin ne respecte pas ces règles, le signaler sans le corriger.

## 1. Arborescence

```
lib/
  main.dart                  démarrage et réglages globaux
  theme/                     app_theme, app_typography, app_dimensions, app_colors
  l10n/                      app_{fr,fr_CH,en,de,rm}.arb, l10n_ext.dart
  models/                    entree_point, annonces, rams (calcul des points),
                             chronometre (heures), action_pomme
  widgets/                   composants communs (barre, boutons, joueurs, sauvegardes…)
    jeu_equipes/             composants Jass + Mise
    pomme/                   composants Pomme
    rams/                    composants Ram's
  pages/                     écrans ; jass/, mise/, pomme/, rams/, commun/ (bases partagées)
  compte_joueur, gestionnaire_comptes, partie_enregistree, partie_stat, calcul_pins, localisation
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
| Jass + Mise (jeu) | `EtatJeuEquipes._buildDisposition()` | équipes, variante, objectif, scores, couleur d'atout, saisie (et dernier pli par équipe), validation, annonces ; historique et graphique fixes en bas |
| Jass + Mise (setup) | `EtatConfigEquipes.construireElements()` | nom, objectif(s), noms d'équipes, joueurs (ou bouton de la table si le suivi de l'atout est activé), actions partie, actions configuration, variante |
| Pomme (setup) | `_Page_Pomme_setupState.construireElements()` | nom, objectif, bouton de la table (joueurs), actions, variante |
| Pomme (jeu) | `_Page_Pomme_gameState._buildDisposition()` | objectif, variante, couleur d'atout, liste des joueurs, blind prise et « Tour suivant » (si la blind est suivie), historique |
| Ram's (setup) | `_Page_Rams_setupState.construireElements()` | nom, objectif, points par pomme, bouton de la table (joueurs), actions |
| Ram's (jeu) | `_Page_Rams_gameState._buildDisposition()` | objectif et valeur d'une pomme, joueurs (blind et plis), validation, historique |
| Comptage avancé | `Page_Comptage.build()` | atout, cartes, équipes ou joueurs, état, bouton |
| Accueil | `Page_Acceuil._buildMenu()` | titre, boutons |
| Paramètres | `_buildMenus()` ; contenu : `_general()`, `_affichage()`, `_regles()`, `_avance()`, `_jeuParJeu()`, `_chute()` | recherche, « Général », menus « Affichage des parties », « Règles », « Avancé », « Ramasse 36 » |
| Joueurs | `build()` | recherche, liste (toucher un joueur ouvre ses pins), bouton « + » |
| Pins d'un joueur | `Page_Pins.build()`, case : `_buildPin()` | recherche, nombre et aide, puis un groupe par jeu ; ordre dans `models/pins.dart` |
| Thème | `build()` | aperçu, nom, mode sombre, couleurs, cercles, atout, boutons |
| Graphique | `GraphiquePoints.build()` (`widgets/graphique_points.dart`) | courbes, légende avec les scores du moment |
| Parties par jour | `Page_Calendrier.build()` | jeu, jour touché, légende, une carte par année |
| Carte | `Page_Carte.build()` | carte, liste des lieux |
| Statistiques | `Page_Statistiques.build()` | sélecteurs, recherche et filtres, menus (tri, période, lieu ; `_OutilsStats`), totaux, liste |
| Jass + Mise (face à face) | `EtatJeuEquipes._buildFaceAFace()` | équipe 2 retournée, `BandeCentrale`, équipe 1 |
| Jass + Mise (même sens) | `EtatJeuEquipes._buildMemeSens()` | équipe 1, `BandeCentrale`, équipe 2 ; rien de retourné |
| Fenêtre de la table (atout) | `_DialogueTableState._buildContenu()` | mode, table, aide, outils (cadenas, mélange), équipes |
| Moitié d'une équipe | `MoitieEquipe.build()` | nom, score, objectif, annonces (du milieu vers le bord) |

Mode face à face :
- Les deux moitiés sont le même widget ; celle du haut est dans `RotatedBox(quarterTurns: 2)`. Aucune barre d'application.
- Marge haute et basse identiques (`margeSymetrique`) pour garder la bande au milieu du téléphone.
- Page : `SafeArea` autour du corps (`top: false` avec une barre) ; les barres du téléphone sont cachées.
- Toute fenêtre d'annonce passe par `PanneauDemiEcran` (paramètre `demiEcran`).

Réglages d'affichage : `models/affichage_jeu.dart` (un par mode). Un nouveau réglage s'ajoute là, dans `MenuPartie` (option cochable du sous-menu « Affichage ») **et** une seule fois dans `Page_Parametre` (`_affichage()` ou `_regles()`, pour tous les jeux ; `_jeuParJeu()` s'il dépend du jeu ; `_avance()` s'il sert rarement), avec les lignes de `widgets/reglages.dart` et une aide dans l'icône « i ».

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
- **Couleurs hors thème** : toutes dans `theme/app_colors.dart` (`AppColors`), nommées selon leur rôle. Aucun `Colors.x`, `Color(0x…)` ni `Color.fromARGB(…)` constant dans `pages/` ou `widgets/` ; seules les couleurs calculées (sélecteur RVB) y restent.
- **Couleurs d'état** : `AppColors` (`danger`, `succes`, `edition`, `annonce` orange, `special` violet, `pli` bleu, `discret`). Jass et Mise : mêmes codes.
- **Scores** : anneau de l'équipe par-dessus celui de l'adversaire, couleurs issues du thème.
- **Espacements** : `AppSpacing` (2, 4, 8, 12, 16, 24).
- **Arrondis** : `AppRadius` (6, 8, 12, 16 pour les cartes, 20, 30).
- **Relief** : pas d'ombre sur les cartes ni les boutons, la couleur suffit (`surfaceContainer` pour une carte, `surfaceContainerHighest` pour un bouton ou un champ). `AppElevation` (2, 3, 6, 10) seulement pour ce qui passe au-dessus de la page.
- **Champs** : style commun dans `inputDecorationTheme`, pas de bordure dans les pages.
- **Action principale** : `FilledButton` (couleur d'accent), une seule par écran ; les autres en `ElevatedButton`. `Appui` fait réagir un gros bouton dès le toucher. `TitreGroupe` : titre discret d'un groupe.
- **Nombres de pommes** : `couleurPommes(context)`, brun avec les patates.
- **Icônes** : `AppIconSize` (16, 20, 24, 30), qui suit la taille choisie : jamais dans un `const` ni un `static final`.
- **Recherche** : `ChampRecherche` et `correspond()` (sans accents).
- **Boutons** : `context.boutons.<style>`, pas de `styleFrom` de couleur dans les pages.
- **Barre** : toujours `BarreApp`. **Confirmation** : `confirmer()`. **Messages** : `afficherSucces()` / `afficherErreur()`.
- **Interdit** : valeur hors charte. S'il en manque une, l'ajouter d'abord dans `theme/`. Exception : dimensions de dessin (bâtons, podium, proportions d'écran).

## 7. Textes et traductions

- Une pomme comptée s'affiche en icône : `🍎` (et `🐦` pour l'oiseau du Ram's) dans la traduction et `TextePomme`, qui suit l'apparence réglée (pomme ou patate) (`widgets/icone_pomme.dart`). Le nom du jeu et les règles restent en texte.

- Aucun texte visible en dur : `context.l10n.maCle` (import `l10n/l10n_ext.dart`).
- Ajouter la clé dans **les cinq** `.arb`, sinon le texte s'affiche en anglais en romanche :
  - `fr`, `en`, `de` : vraie traduction ;
  - `rm` : vraie traduction en romanche (rumantsch grischun), jamais du français ;
  - `fr_CH` : version humoristique ; copier le texte de `fr`, sans toucher aux textes déjà détournés (« Chibre », « Poutz »).
- Clés en français, minuscules, collées (`supprimerlapartie`).
- Paramètres : `{nom}` avec métadonnées `@cle` ; pluriels en syntaxe ICU. Ne pas concaténer des bouts de phrase.
- Dans `initState`, les traductions ne sont pas accessibles (utiliser `didChangeDependencies`).
- Exceptions : noms des langues, valeurs enregistrées.

## 8. À ne jamais casser

- Les clés d'annonces (`models/annonces.dart`) sont **enregistrées** et servent aux statistiques : on traduit seulement l'affichage (`libelleAnnonce`).
- Les clés de stockage et les champs JSON (voir `PAGES_AND_NAVIGATION.md`).
- Les signatures `sauvegarderlaconfigauto()` et `peutcharger()`.
- Les anciennes parties et sauvegardes doivent rester lisibles : `fromMap` donne une valeur par défaut à tout champ manquant.

## 9. Données des parties (statistiques)

Garder le plus d'information possible en prenant le moins de place :
- enregistrer toute donnée brute qu'on ne peut pas recalculer ;
- ne jamais enregistrer ce qui se déduit du reste (totaux, ratios, vainqueur) : le calculer à la lecture dans `PartieEnregistree` ;
- pour un nouveau champ, omettre de `toMap` les valeurs vides ou par défaut ;
- garder les anciennes parties lisibles.

### Pins

Un pin est calculé depuis les parties, jamais enregistré, et ne doit pas pouvoir être perdu en jouant : un total, un record ou un exploit, pas un pourcentage qui redescend. Pour en ajouter un : `models/pins.dart` (dessin, paliers), `calcul_pins.dart` (valeur), `models/textes_pins.dart` et les cinq `.arb` (`pin<cle>nom`, `pin<cle>aide`), sa rareté dans `raretesPins` s'il est sans niveau, puis un test dans `test/pins_test.dart`. Icône pleine seulement (`solid…` si elle existe). Aucun pin dans l'ajout de joueur ni la préparation (trop lent). Idées : `Idees_pins.md`.

## 10. Vérifier avant de rendre

1. `flutter gen-l10n` si un `.arb` a changé, puis `flutter analyze` : aucun nouveau problème.
2. Vérifier que l'application démarre toujours, avec un dossier personnel temporaire pour ne pas toucher aux vraies données :

   ```bash
   flutter build linux --debug
   T=$(mktemp -d); HOME="$T" XDG_DATA_HOME="$T" XDG_DOCUMENTS_DIR="$T" timeout 15 build/linux/x64/debug/bundle/jassapp
   ```

   Le code 124 (arrêt par `timeout`) sans exception dans la sortie = démarrage correct.
3. Contrôler que l'élément modifié ne recouvre et ne bloque rien sur sa page (débordement, bouton caché). **Ne pas contrôler les pages non modifiées.**
4. L'utilisateur fait lui-même l'essai final. Lui donner la courte liste de ce qu'il doit regarder, et dire clairement ce qui n'a pas été testé.

## 11. Noter la modification

- **`changement.txt`** : ajouter une ligne à la fin pour chaque modification, avec la date et l'heure suisses données par `TZ=Europe/Zurich date '+%d.%m.%Y %H:%M'` :

  ```
  26.12.2026 22:30 - Ce qui a changé, en une phrase
  ```

- **`docs/PAGES_AND_NAVIGATION.md`** : mettre à jour si une page, une navigation, une fenêtre, un paramètre ou une clé de stockage a changé.
- **En-tête des fichiers modifiés** : le tenir à jour.

## 12. Envoyer sur Git

Une fois la tâche terminée, vérifiée et notée, faire un commit et un `git push` sans attendre qu'on le demande : étapes et précautions dans `CLAUDE.md`, « After every task: push to Git ». Le dépôt est public.
