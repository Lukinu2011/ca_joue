# 🔍 Vue d’ensemble du projet *noteapp*  
*(Documentation destinée aux nouveaux agents IA ou à toute personne qui rejoint le code)*

## 1. Contexte & objectifs
* **Application mobile Flutter** (support Android, iOS, Web, Desktop)  
* Gestion de parties de **Jass**, **Mise** et **Pomme** (jeux de cartes)  
* Suivi des comptes joueurs, points, objectifs et statistiques  
* Interface multilingue (FR, FR‑CH, EN, DE, RM) et thèmes clair/sombre

## 2. Structure de l’arborescence
```
/home/lukal/noteapp/
├─ .agents
├─ .continue
├─ .dart_tool
├─ .idea
├─ .vscode
├─ android
├─ assets
├─ build
├─ ios
├─ lib
│  ├─ pages
│  │  ├─ Page_Acceuil.dart
│  │  ├─ Page_Parametre.dart
│  │  ├─ Page_Statistique.dart
│  │  ├─ Page_compte.dart
│  │  ├─ Page_Autres_Jeux_Selection.dart
│  │  ├─ jass
│  │  │  ├─ Page_Jass_setup.dart
│  │  │  └─ Page_Jass_game.dart
│  │  ├─ mise
│  │  │  ├─ Page_Mise_setup.dart
│  │  │  └─ Page_Mise_game.dart
│  │  └─ pomme
│  │     ├─ Page_Pomme_setup.dart
│  │     └─ Page_Pomme_game.dart
│  ├─ compte_joueur.dart
│  ├─ gestionnaire_comptes.dart
│  ├─ partie_stat.dart
│  ├─ main.dart
│  ├─ l10n
│  └─ assets
├─ linux
├─ macos
├─ test
├─ windows
├─ pubspec.yaml
├─ pubspec.lock
└─ README.md
```

## 3. Dépendances principales (pubspec.yaml)
| Package | Version | Rôle |
|---------|---------|------|
| `hive_flutter` | `^1.1.0` | Persistances locale (buckets `comptes_box`, `settings_box`) |
| `percent_indicator` | `^4.2.5` | Indicateurs de progression (ex. barre de points) |
| `adaptive_text` | `^1.0.0` | Gestion de la taille du texte (accessibilité) |
| `intl` | `^0.20.2` | Internationalisation (l10n) |
| `flutter_localizations` | `sdk: flutter` | Locales Flutter |
| `flutter_launcher_icons` | `^0.13.1` | Génération d’icônes d’application |
| `font_awesome_flutter` | `^11.0.0` | Icônes personnalisées |

## 4. Modèle de données
| Classe | Description | Champs clés |
|--------|-------------|-------------|
| `CompteJoueur` | Représente un joueur | `id`, `prenom`, `nom`, `partiesJass`, `partiesMise`, `partiesPomme` |
| `PartieStat` | Statistiques d’une partie | `dateInt`, `resultat`, `pointsPlies`, `pointsAnnonces`, `objectif`, `equipe`, `pommes`, plus champs spécifiques à Jass/Mise/Pomme |
| `GestionComptes` | Gestion CRUD de `CompteJoueur` dans Hive | `sauvegarderCompte`, `trouverJoueurParId`, `recupererTousLesComptes`, `enregistrerStatsPartie*` |

> **Astuce** : Les statistiques sont conservées sous forme de map dans Hive, ce qui les rend faciles à sérialiser/désérialiser.

## 5. Flux principal (navigation)

```mermaid
flowchart TD
    A[Page_Acceuil] --> B[Page_Jass_setup] --> C[Page_Jass_game]
    A --> D[Page_Pomme_setup] --> E[Page_Pomme_game]
    A --> F[Page_Mise_setup] --> G[Page_Mise_game]
    A --> H[Page_Statistique]
    A --> I[Page_compte]
    H --> J[Statistiques globaux] %% Page_Statistique
    I --> K[Liste des joueurs]     %% Page_Compte
```

*La page d’accueil (`Page_Acceuil`) est le point d’entrée de l’application.  
Chaque bouton lance une page de configuration (`*_setup`) qui initialise les données (nom, objectifs, équipes).  
Ensuite vient la page de jeu (`*_game`) où l’on saisit les points et observe les statistiques en temps réel.*

## 6. Gestion de l’état
* Aucun gestionnaire d’état externe (Bloc, Provider, Riverpod, …).  
* L’état est stocké localement via des `StatefulWidget` et des variables d’instance (`_tousLesComptes`, `_chargementEnCours`, …).  
* Les données persistantes sont lues/écrites dans Hive dès l’initialisation de l’application (`main.dart`).

## 7. Internationalisation
* Le dossier `l10n` contient les fichiers ARB.  
* `AppLocalizations` est généré via `flutter gen-l10n`.  
* Le widget `MaterialApp` définit `supportedLocales` et `localizationsDelegates` dans `main.dart`.

## 8. Thèmes
* `ThemeCouleurs` customise bordures, remplissage, ombre.  
* Le thème est togglé dans `Page_Parametre` via un `SwitchListTile`.  
* Le réglage est persistant grâce à Hive (`settings_box`).

## 9. Points clés / bonnes pratiques
| Bonnes pratiques | Explications |
|------------------|--------------|
| **Persistances locale** | Hive évite un backend distant, idéal pour une application de comptage. |
| **Modularité** | Chaque jeu a son propre dossier (`jass`, `mise`, `pomme`). |
| **Tests** | Un dossier `test/` est prévu (au besoin, ajouter des tests unitaires pour `GestionComptes`). |
| **Accessibilité** | Utilisation de `adaptive_text` pour la taille du texte. |
| **Code clair** | La logique de jeu est séparée du UI (ex. fonctions de calcul dans `PartieStat`). |

## 10. Points d’attention / pistes d’amélioration
1. **Gestion des erreurs** : les appels Hive ne sont pas entourés de `try/catch` partout.  
2. **Optimisation de performance** : certains `ListView.builder` créent des `Card` lourdes.  
3. **Tests unitaires** : aucun test existant → recommandé d’ajouter des tests pour `GestionComptes` et `PartieStat`.  
4. **Internationalisation de messages d’erreur** : les messages d’erreur sont en dur dans les widgets.  
5. **Documentation** : ajouter des commentaires Javadoc‑style dans les classes principales.

## 11. Mermaid – Diagramme d’architecture globale

```mermaid
flowchart TD
    subgraph UI
        AC[Page_Acceuil] -->|Jass| JS[Page_Jass_setup]
        AC -->|Pomme| PS[Page_Pomme_setup]
        AC -->|Mise| MS[Page_Mise_setup]
        AC -->|Statistiques| ST[Page_Statistique]
        AC -->|Comptes| CO[Page_Compte]
    end
    subgraph GameFlow
        JS -->|Configure| GJ[Page_Jass_game]
        PS -->|Configure| GP[Page_Pomme_game]
        MS -->|Configure| GM[Page_Mise_game]
    end
    subgraph Data
        GJ -->|Save| H[Hive(comptes_box)]
        GP -->|Save| H
        GM -->|Save| H
        ST -->|Load| H
        CO -->|Load| H
    end
    subgraph Settings
        ST -->|Theme| Theme
        ST -->|Language| Lang
    end
```

---

## 🎯 Prochaines étapes possibles
| Action | Description |
|--------|-------------|
| **Ajouter des tests** | Créez des tests unitaires pour `GestionComptes` et `PartieStat`. |
| **Linter & formatting** | Assurez‑vous que `dart analyze` passe sans erreurs. |
| **Optimisation** | Remplacez les `StatefulWidget` répétitifs par des `ValueNotifier` ou `ChangeNotifier`. |
| **Documentation** | Rédigez un README détaillé (ex. API, flow, architecture). |

> *Cette revue résume l’essentiel du projet pour que d’autres agents ou développeurs puissent commencer rapidement sans devoir parcourir chaque fichier.*

---

## ✅ À faire par l'IA après chaque tâche

Quand la tâche est terminée et vérifiée, l'IA fait un commit (message court en français) et un `git push` sur `main`. Étapes et précautions dans `CLAUDE.md`, « After every task: push to Git ». Le dépôt est public : jamais de clé, de mot de passe ni de donnée personnelle.
