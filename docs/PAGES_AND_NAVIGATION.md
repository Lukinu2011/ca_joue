# Pages et navigation

Toute la navigation utilise `Navigator` avec des `MaterialPageRoute` (pas de routes nommées).

## Vue d'ensemble

```
MyApp (main.dart)
└─ Page_Acceuil
   ├─ Page_Parametre ──> Page_Theme_Personnalise
   ├─ Page_Jass_setup ──> Page_Jass_game
   ├─ Page_Pomme_setup ──> Page_Pomme_game
   ├─ Page_Autres_Jeux_Selection ─┬─> Page_Mise_setup ──> Page_Mise_game
   │                              └─> Page_Rams_setup ──> Page_Rams_game
   ├─ Page_Statistiques ─┬─> Page_Carte
   │                     └─> Page_Calendrier
   └─ Page_Compte ──> Page_Pins   (Page_Compte : aussi ouverte depuis les 4 pages de préparation)

Page_Regles : ouverte depuis les 4 pages de préparation et les 4 parties
```

## Écrans

| Page (fichier) | Rôle | Données | États principaux |
|---|---|---|---|
| `MyApp` (`main.dart`) | Démarrage, thème, langue, règle d'égalité | Hive `settings_box` | thème, langue |
| `Page_Acceuil` | Menu principal | réglages reçus de `MyApp` | aucun |
| `Page_Autres_Jeux_Selection` | Choix d'un autre jeu (Mise, Ram's) ; « Ramasse 36 » fait tomber les boutons (`ZoneGravite`), avec des cartes (36 au plus, réglable) ; un nouvel appui les projette | accéléromètre et gyroscope, rien d'enregistré | rangée, en chute (jusqu'à la sortie de la page ou au retour de la Mise) |
| `Page_Jass_setup` | Préparer un Jass | comptes, objectif, 2 équipes | partie chargeable, configuration chargeable |
| `Page_Mise_setup` | Préparer une Mise | idem, 2 objectifs | idem |
| `Page_Pomme_setup` | Préparer une Pomme | comptes, objectif, joueurs | idem ; moins de 2 joueurs : fenêtre pour compléter |
| `Page_Jass_game` / `Page_Mise_game` | Compter les points | historique des plis, annonces, points spéciaux | saisie valide / invalide, vue cercles / barres, normal / face à face / même sens, bloqué sans atout (réglage), fin manuelle ; suivi de l'atout : bouton « Chibrer » (l'atout passe au coéquipier suivant, jamais au premier) |
| `Page_Pomme_game` | Compter points et pommes | joueurs, historique, classement | en cours, terminée, fin manuelle ; blind suivie : bouton « Qui a pris la blind ? » (absent avec la variante sans blind) |
| `Page_Rams_setup` | Préparer un Ram's | comptes, objectif (21), points perdus par pomme (5), joueurs | idem ; moins de 2 joueurs : fenêtre pour compléter ; pas de variante |
| `Page_Rams_game` | Plis de chaque joueur (passe, 0 à 5) à chaque tour | joueurs, tours, blind prise ; carte du plot (donneur) et blind en premier (joueur suivant) ; calcul dans `models/rams.dart` | tour incomplet (chaque joueur indiqué, 5 plis répartis ou tous passent), terminée, égalité, fin manuelle |
| `Page_Comptage` (`commun/`) | Comptage avancé : répartir les cartes, toutes ou en partie | `Comptage` de la partie (en mémoire, vidé à la fin du tour) | atout, cartes restantes, plis incomplets (cartes pas multiples du nombre de joueurs : validation bloquée), dernier pli, match |
| `Page_Statistiques` | Statistiques et parties enregistrées | Hive `comptes_box`, `parties_box` | vue parties / joueurs, mode, recherche, filtres ; menus : tri (critère et sens), période (jour, semaine, mois, année, avec flèches et calendrier), lieu (absent sans lieu enregistré) ; période et lieu valent pour les deux vues, rien d'enregistré ; la carte dépliée d'un joueur montre sa courbe seule (`GraphiquePoints.compact`), sauf pour les anciennes statistiques |
| `Page_Carte` | Où les parties ont été jouées : carte OpenStreetMap (internet) et liste des lieux ; deux parties à moins de 50 m sont au même lieu | `lieu` des parties (`parties_box`), `nomsLieux` | aucun lieu (réglage activé ou non), hors ligne (fond vide, liste visible) |
| `Page_Graphique` | Courbes lisses des scores, selon le temps de jeu ou une action par pas, au choix sous le graphique (anciennes parties sans heures : actions) ; toucher ou glisser montre les scores à ce moment ; toucher un nom ne laisse que sa courbe, le retoucher les remet toutes | `CourbePoints` (calculé, rien d'enregistré) | aucun point, moment choisi, courbe seule |
| `Page_Calendrier` | Nombre de parties par jour, une carte par année (un mois par ligne) ; toucher ou glisser montre le jour | `CalendrierParties` (calculé depuis `parties_box` et les anciennes statistiques des comptes, rien d'enregistré) | jeu choisi ou tous, jour choisi, aucune partie |
| `Page_Regles` | Règles et variantes d'un jeu, avec l'avertissement « Vos règles avant tout ! » | textes de `models/regles_jeu.dart` et `models/variante.dart` | lecture seule, variantes dépliables |
| `Page_Compte` | Créer, modifier, supprimer des joueurs | Hive `comptes_box` | chargement, recherche, liste vide |
| `Page_Pins` | Pins d'un joueur, cases de même taille (médaille, nom, barre, avancée) : obtenus en relief, les autres gris, secrets en silhouette ; recherche (jamais un secret pas obtenu) ; toucher un pin ouvre sa description | `CalculPins` (calculé depuis `parties_box`), choix dans `comptes_box` | niveau, avancée, pin choisi, recherche |
| `Page_Parametre` | Recherche, « Général » (thème ; « Système » : couleurs d'Android 12+, langue, tailles du texte et des icônes, retour haptique, volume des effets sonores), puis menus « Affichage des parties », « Règles », « Avancé » et « Ramasse 36 ». Un choix vaut pour tous les jeux concernés ; « Avancé » le permet jeu par jeu (« Selon le jeu » s'ils diffèrent) | Hive `settings_box` | recherche, menus dépliés, thème choisi |
| `Page_Theme_Personnalise` | Créer ou modifier un thème | palette de travail | aperçu en direct |

## Navigations

On ne quitte une partie que par le menu « ☰ » ou la fenêtre de fin : glisser depuis le bord ouvre l'historique, et le bouton retour ferme seulement ce qui est ouvert (`widgets/page_partie.dart`).

| Depuis | Vers | Déclencheur | Paramètres | Retour |
|---|---|---|---|---|
| Accueil | Paramètres | icône ⚙ | `actuelTheme`, `actuelLocale`, `egaliteraobjectif` et les 3 callbacks `on…Changed` | callbacks |
| Accueil | Jass / Pomme / Autres jeux / Statistiques / Joueurs | boutons | aucun | aucun |
| Autres jeux | Mise setup, Rams setup | boutons « Mise », « Ram's » | aucun | aucun |
| Partie (×4), Statistiques | `Page_Graphique` | « Graphique » à côté de l'historique ; icône d'une partie terminée | `courbe` (`CourbePoints`) | aucun |
| Statistiques | `Page_Carte` | icône carte de la barre | aucun | aucun |
| Statistiques | `Page_Calendrier` | icône calendrier de la barre | aucun | aucun |
| Paramètres | Thème personnalisé | « Ajouter un thème » ou ✏ | `existant` (`ThemePerso?`), `depart` (palette du thème utilisé), `onThemeChanged` | `String?` : id du thème enregistré |
| `Page_Compte` | `Page_Pins` | toucher un joueur (même avec les pins désactivés) | `compte` | au retour : recharge les comptes |
| Setup (×3) | Partie | « Commencer » (mémorise d'abord la configuration) | voir ci-dessous, `ouvrirchargementauto: false` | au retour : revérifie les sauvegardes |
| Setup (×3) | Partie | « Charger » (bloc Partie) | mêmes champs, `ouvrirchargementauto: true` | idem |
| Setup (×3) | `Page_Compte` | feuille de choix › « Ajouter un joueur » | `ouvrirCreationAuto: true` | au retour : recharge les comptes |
| Setup (×3), partie (×3) | `Page_Regles` | icône livre de la barre ; menu › « Règles et variantes » | `mode` | aucun |
| Partie (×3) | `Page_Comptage` | icône calculatrice, à côté des couleurs | `comptage`, `participants`, `atout`, `onAtout`, `nbJoueurs`, `pomme` | `true` : points repris dans la saisie (Jass, Mise) ; Pomme : point au meilleur, pomme sous 21, tour terminé |
| Partie | Setup (remplacement) | « Annuler » dans le chargement ouvert automatiquement | aucun | `pushReplacement` |
| Partie | Accueil | « Quitter », « Sauvegarder et quitter », « Revenir à l'accueil » | aucun | `popUntil(isFirst)` |
| `Page_Compte` (auto) | page précédente | joueur créé | aucun | ferme le dialogue puis la page |

### Paramètres des pages de partie

- **Jass** : `nompartie`, `objectif`, `nomequipe1`, `nomequipe2`, `joueurequipe1`, `joueurequipe2`.
- **Mise** : comme le Jass, avec `objectif1` et `objectif2`.
- **Jass et Mise** : `atout` (`OrdreAtout?`), null si la partie ne suit pas l'atout. À la Mise, seule la plus petite équipe fait atout, chacun son tour (`OrdreAtout.quiFaitAtout`) ; `depart` est une position parmi ces joueurs.
- **Pomme** : `nompartie`, `objectif`, `joueurs`, `suiviBlind`, `blind` (id du joueur), `blindAntiHoraire`.
- **Ram's** : `nompartie`, `objectif`, `penalite`, `joueurs`, `antiHoraire`, `donneur` (id : a la carte du plot ; la blind en premier va au suivant).
- Un joueur est une `Map` `{'id', 'nom'}` ; les invités ont un id `invite_…` ; sans nom, ils s'appellent « Invité 1 », « Invité 2 »… (`models/invites.dart`).
- Objectif vide : `objectifBase_<mode>` (Jass, Mise ; 1000 à l'origine) ou 7 (Pomme). En Mise, celui de l'équipe avec le moins de joueurs est obligatoire.

## Fenêtres, feuilles et panneaux (sans changement de page)

| Écran | Élément | Fonction | Résultat |
|---|---|---|---|
| Setup et parties | Sauvegarder | `dialogueSauvegarde()` | `bool` |
| Setup et parties | Charger | `dialogueChargement()` | callback `onCharger(data)` |
| Setup Pomme / Ram's | Joueurs autour de la table (ajout, retrait, échange, mélange, sens) | `dialogueBlind(onAjouter: …)` | `ChoixBlind?` |
| Setup | Choix d'un joueur / invité | `choisirJoueur()`, `saisirInvite()` | callbacks |
| Setup Jass / Mise (suivi de l'atout activé) | Nombre de joueurs invalide : moins de 4 (Jass) ou 3 (Mise), ou équipes mal réparties | `dialogueNombreJoueurs()` | continuer, compléter, changer les équipes (si déplacer des joueurs suffit) ou `null` |
| Lancement, revanche, menu Pomme et Ram's | Table : sens, qui peut prendre la blind (`seulementBlind` au lancement et à la revanche ; ordre aussi depuis le menu) | `dialogueBlind()` | `ChoixBlind?` ; `idBlind` null = pas de suivi |
| Setup, lancement, revanche, menu Jass / Mise | Table : joueurs (ajout et retrait en setup seulement), équipes, sens, qui fait atout ; au lancement, objectif(s) | `dialogueTable()` | `ChoixTable?` |
| Jass / Mise | Aperçu d'une partie à charger (toucher la carte) | `dialogueApercuPartie()` | lecture seule |
| Pomme | Aperçu d'une partie à charger (toucher la carte) | `dialogueApercuPomme()` | lecture seule |
| Jass / Mise | Annonces | `dialogueAnnonces()` | `onChoix(ctx, clé, points)` |
| Jass / Mise (face à face) | Ajouter les points (bande centrale) | `dialogueSaisiePlis()` | `bool` : validé ; retournable vers l'autre côté |
| Lancement Pomme / Ram's | Moins de 2 joueurs : invités sans nom jusqu'au nombre choisi (2 à 7), ou table | `dialogueCompleterTable()` | `ChoixCompleter?` : `nombre` null = choisir les joueurs |
| Jass / Mise | Qui a annoncé (réglage `demandeNoms`, qui montre aussi un bouton « Dernier pli » par équipe, sans fenêtre) ; face à face : question dans le panneau d'annonces | `dialogueChoixJoueur()` | `ReponseJoueur?` : `id` null = passé |
| Carte | Parties d'un lieu, nom du lieu | `_ouvrirLieu()`, `_renommer()` | enregistre `nomsLieux` |
| Jass / Mise | Conflit d'annonces | `dialogueConflitAnnonce()` | `'retirer'`, `'continuer'` ou `null` |
| Jass / Mise | Annonce / points spéciaux | `dialogueMenuSpecial()` puis `dialogueAnnonceForcee()` ou `dialoguePointsSpeciaux()` | callbacks |
| Jass / Mise | Fin de partie | `_dialogueFin()` | accueil, annuler/reprendre, résumé (ouvre le panneau), revanche |
| Jass / Mise | Historique | `drawer` (`PanneauHistorique`) | sa fermeture revérifie la victoire |
| Pomme | Historique | `drawer` (`PanneauHistoriquePomme`) | lecture seule |
| Pomme | Qui a pris la blind (bouton, ou « Tour suivant » si c'est obligatoire) | `dialogueBlindPrise()` | `Set<String>?` : clés des joueurs, vide = personne |
| Pomme | Fin de partie | `_afficherDialogueVictoire()` | continuer, accueil, annuler/reprendre, revanche |
| Jass / Mise (variante calculée par l'app) | « Tour non terminé » : changer l'atout après une annonce | `confirmer()` | `bool` ; le tour est recalculé |
| Setup, parties, chargement, statistiques | Règle de la variante (icône « i ») | `dialogueVariante()` | lecture seule |
| Ram's | Historique | `drawer` (`PanneauHistoriqueRams`) | lecture seule |
| Ram's | Fin de partie | `_dialogueFin()` | accueil, annuler/reprendre, revanche |
| Toutes les parties | Terminer / quitter | `confirmer()` | `bool` |
| Statistiques | Filtres parties / joueurs, suppression | `_Dialogue….ouvrir()` | filtres choisis ou `bool?` |
| Accueil | Nouveaux pins (si activés), au retour d'une partie | `annoncerNouveauxPins()` | aucun |
| Joueurs | Formulaire, suppression | `_ouvrirPopupCompte()`, `confirmer()` | enregistrement Hive |
| Paramètres | Explication d'un réglage (icône « i »), nombre à écrire | `TitreReglage`, `LigneNombre` (`widgets/reglages.dart`) | aucun ; nombre choisi |
| Pins | Description d'un pin, bouton « Afficher à côté du nom » s'il est obtenu | `_ouvrirPin()` | enregistre `pinsChoisis` |
| Thème | Sélecteur de couleur | `_choisir()` | `Color?` |

## Données persistantes (ne pas renommer)

| Stockage | Clés |
|---|---|
| Hive | `comptes_box`, `parties_box`, `settings_box` |
| Affichage (dans `settings_box`) | `disposition_<mode>` (`normal` par défaut, `faceAFace`, `memeSens` ; sinon ancien `faceAFace_<mode>`, bool), `barres_<mode>` (aussi `pomme`, `rams`), `progression_<mode>` (`pomme` : `fond` par défaut, `rams` : `barre` ; `desactivee`), `atout_<mode>` (`jass`, `mise`) ; `objectifBase_<mode>` ; `variante_<mode>` (`jass`, `mise`, `pomme` ; `classique` par défaut, noms de `models/variante.dart`) ; communs : `atoutObligatoire` et `designationObligatoire` (bool, désactivés par défaut ; « Forcer les informations » change les deux), `blindObligatoire` (Pomme, bool, désactivé par défaut), `demandeNoms` (`jamais`, `facultatif` par défaut, `obligatoire`), `cartesAllemandes` (bool), `skinPomme` (`pomme` par défaut, `patate`), `tartesEtChips` (bool, activé par défaut), `barresAnnulees` (Pomme, Ram's, bool, désactivé par défaut), `tailleCartes` (`ecran` par défaut, `petite`, `moyenne`, `grande`), `saisieObjectif`, `joueursVisibles`, `pinsJoueurs` (bool, activé par défaut ; désactivé : rien à côté des noms ni annonce, mais `Page_Pins` marche), `nombrePins` (1 à 5, 3 par défaut), `affichageNomsJoueurs`, `affichageNomsEquipes` (`actif`, `desactive`, `auto`) |
| Ramasse 36 (dans `settings_box`) | `chute_<réglage>` (entiers) : `cartes` (0 à 36) ; en % : `poidsBoutons`, `poidsCartes`, `gravite`, `rebond`, `secousses`, `impulsion` |
| Lieux | `settings_box` : `enregistrerLieux` (bool, désactivé par défaut), `nomsLieux` (liste de `{lieu: [latitude, longitude], nom}`) ; `parties_box` : `lieu` = `[latitude, longitude]`, absent si inconnu |
| Tailles de l'interface (dans `settings_box`) | `tailleTexte`, `tailleIcones` (`petite`, `moyenne` par défaut, `grande`) |
| Retour haptique (dans `settings_box`) | `retourHaptique` (bool, désactivé par défaut) |
| Graphiques (dans `settings_box`) | `graphiqueParActions` (bool, désactivé par défaut : temps de jeu) |
| Effets sonores (dans `settings_box`) | `volumeSons` (entier de 0 à 100, 70 par défaut ; 0 : aucun son) |
| Parties Jass / Mise | `<mode>_saved_games_index`, `<mode>_auto_save`, `<mode>_save_<nom>` |
| Parties Ram's | `rams_saved_games_index`, `rams_auto_save`, `rams_save_<nom>` ; `joueurs`, `penalite`, `antiHoraire`, `premier` (id, tour en cours), `tours` : `{plis, plot, premier, blind, heure}` (`plis` dans l'ordre des joueurs, `null` : passe ; `plot`, `premier`, `blind` : positions, absents si inconnus) ou, au début, la seule liste des plis. `parties_box` : `joueursRams`, `toursRams`, `penaliteRams` |
| Parties Pomme | `sauvegarde_partie_pomme`, `sauvegarde_auto_pomme`, `pomme_save_<nom>` |
| Champs JSON de l'atout | partie : `atout` (`depart`, `antiHoraire`) ; pli : `atoutPar` (id du joueur qui choisit vraiment), `atoutEquipe` (1 ou 2), `chibres` (ids de ceux qui ont chibré, dans l'ordre) ; annonce : `annoncePar`, pli et tour en cours : `dernierPli` (équipe, 1 ou 2 ; un id de joueur dans quelques parties du 31.12.2026, converti à la lecture) ; absents si pas indiqués ; tour en cours : `chibres` (longueur de l'historique à chaque chibre, pour annuler) ; configuration : `atoutAntiHoraire` |
| Champs JSON de la couleur d'atout | `couleurAtout` (`pique`, `coeur`, `trefle`, `carreau`, quel que soit le jeu de cartes affiché) : partie en cours (tour actuel), pli (Jass, Mise, aussi dans `parties_box`), ligne `tour` (Pomme) |
| Variante | partie, configuration et `parties_box` : `variante` (absent = `classique` ; absent d'une configuration = choix actuel gardé) |
| Pins | jamais enregistrés : calculés par `calcul_pins.dart`. `comptes_box` : `pinsChoisis` (ids de `models/pins.dart`, à ne pas renommer ; absent si vide). `parties_box`, Mise : `objectifBase` (absent s'il vaut 1000) |
| Points doublés (Jass, Mise, selon la variante) | entrée d'historique (partie et `parties_box`) : `compteDouble` (absent = false), les points enregistrés sont déjà × 2 ; partie seulement : `atoutsRemplaces` (atouts changés pendant le tour, pour annuler) ; anciennes parties : entrée `special` séparée, description `Atout double` |
| Champs JSON de la blind (Pomme) | partie : `suiviBlind`, `blind`, `blindAntiHoraire`, ligne d'historique `{'type': 'tour', 'avant', 'cartes', 'blinds'}` (`blinds` : clés de ceux qui l'ont prise, vide = personne, absent = pas indiqué ; tour en cours : `blindPrise`) (`cartes` : points du comptage avancé par joueur, facultatif), action `comptage: true` (ajoutée par le comptage, annulée avec le tour) ; configuration : `blindAntiHoraire` ; ancienne variante `pommeBlind` lue comme `classique` |
| Heures | partie en cours et `parties_box` : `chrono` = `[début (s depuis 1970), dernière action, puis de, à de chaque absence retirée]`, en secondes depuis le début (`models/chronometre.dart`) ; une absence est notée si elle dépasse dix minutes et que la partie est rechargée, et retirée de la durée au-delà d'une heure. Chaque pli, annonce, action ou tour : `heure` (`h` dans `actionsPomme`). Absent : ancienne partie |
| Revanche | partie en cours et `parties_box` : `revancheDe` (id de la partie juste avant ; elle peut avoir été supprimée) |
| Autres champs de `parties_box` | `actionsPomme` (déroulement, `models/action_pomme.dart`), `antiHoraire`, `atoutDepart`, `egaliteObjectif`, `classementComplet`. Les valeurs vides, fausses ou nulles ne sont pas écrites |
| Configurations | `<mode>_config_saves_index`, `<mode>_config_auto_save`, `<mode>_config_save_<nom>` |
