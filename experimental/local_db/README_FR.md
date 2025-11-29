# local_db — Documentation (Français)

Bienvenue dans le projet local_db — une application Flutter d'apprentissage locale utilisant Hive (package `hive_ce`) pour stocker des notes d\'étude.

## Objectif

L'application est conçue pour stocker des notes/ressources d'étude en local sur l'appareil. L'interface propose une vue moderne avec une en-tête, une liste animée de cartes et un formulaire modal (en bas) pour ajouter/modifier des notes. Les champs de données sont en français pour correspondre au contexte scolaire.

## Fonctionnalités principales

- Ajouter, modifier et supprimer des notes d'étude
- Chaque note contient : `Titre`, `Description`, `Filière`, `Matière` (tous en français)
- Persistance via Hive (package `hive_ce`), boîte `notes`
- Interface moderne : entête, liste animée, modal bottom-sheet pour la saisie

## Structure des fichiers importants

- `lib/models/note.dart` — Modèle `Note` et `NoteAdapter` (adaptateur Hive)
  - Champs : `titre`, `description`, `filiere`, `matiere`, `createdAt`
- `lib/services/hive_service.dart` — Initialisation Hive et ouverture de la boîte `notes`
- `lib/repositories/note_repository.dart` — Méthodes d'accès au stockage : `add`, `update`, `delete`, `getAll`, `watch` (stream)
- `lib/screens/home_screen.dart` — UI principale : entête, liste, cartes animées et formulaire pour ajouter/éditer (en français)

## Dépendances

Le projet utilise :

- `flutter` (SDK)
- `hive_ce` — version incluse dans `pubspec.yaml` (fournit l'API Hive)
- `path_provider` — pour initialiser Hive sur les plateformes mobile (répertoire d'app Documents)

Si vous avez besoin d'ajouter/mettre à jour :

```bash
flutter pub add hive_ce
flutter pub add path_provider
flutter pub get
```

## Initialisation & Exécution

1. Récupérer les dépendances :

```bash
flutter pub get
```

2. Lancer l'application :

```bash
flutter run
```

Le point d'entrée `lib/main.dart` appelle `HiveService.init()` avant `runApp()` pour s'assurer que Hive est correctement initialisé.

## Détails d'implémentation

### Modèle (Note)
- Le modèle `Note` est défini dans `lib/models/note.dart` avec les champs français.
- Un `NoteAdapter` est implémenté manuellement pour gérer la sérialisation d'un `Note` vers Hive.

> Remarque : on peut convertir le modèle pour utiliser la génération automatique d'adapters (`hive_generator`) à l'avenir si souhaité.

### Service Hive
- `HiveService.init()` :
  - Pour mobile (iOS/Android) : utilise `path_provider` pour déterminer le répertoire et appelle `Hive.init(dir.path)`.
  - Enregistre l'adapter `NoteAdapter` et ouvre la boîte `notes`.

### Repository
- `NoteRepository` est un simple wrapper autour de la boîte Hive :
  - `add`, `update`, `delete`, `getAll`.
  - `watch` (Stream<BoxEvent>) : écoute les événements du box afin de rafraîchir l'UI.

### UI (HomeScreen)
- `lib/screens/home_screen.dart` fournit :
  - Un `AppBar` moderne, un header en haut avec le nombre de notes et un bouton 'Ajouter'.
  - La liste des notes s'affiche sous forme de cartes (`AnimatedNoteCard`) avec une animation d'apparition.
  - Le formulaire d'ajout/édition s'ouvre via un `showModalBottomSheet` en français (`Titre`, `Description`, `Filière`, `Matière`).
  - Les boutons `Ajouter`, `Editer`, `Supprimer` affichent des snackbars pour le feedback utilisateur.

## Points d'amélioration / suggestions

- Utiliser `hive_flutter` pour `Hive.initFlutter();` et `Box.listenable()` si vous préférez l'approche réactive via `ValueListenable` (actuellement nous utilisons `watch()` et `StreamBuilder`).
- Convertir `Note` en `HiveObject` et utiliser les annotations + `hive_generator` pour générer des adapters automatiquement. Cela rendra la maintenance plus facile.
- Ajouter des tests unitaires pour `NoteRepository`.
- Ajouter des validations front-end (ex : longueur maximale, champs requis) et une gestion d'erreurs plus robuste.
- Sauvegarde / export des données (JSON CSV) ou synchronisation cloud si nécessaire.

## Trucs & astuces / Dépannage

- Si vous rencontrez des erreurs d'import de `hive`, vérifiez `pubspec.yaml` et exécutez `flutter pub get`.
- Pour réinitialiser la base de données locale : supprimez l'application de l'appareil/simulateur ou supprimez l'entrée Hive dans le dossier de l'app (debug).
- Sur le web, Hive stocke dans IndexedDB ; pas besoin d'initialiser un chemin de stockage.

## Utilisation

- Ouvrez l'app et appuyez sur le bouton `Ajouter` (+) ou `Ajouter` dans l'en-tête pour afficher le formulaire en bas.
- Entrez `Titre`, `Description`, `Filière` et `Matière`, puis `Ajouter`. La note est stockée en local et affichée immédiatement.
- Appuyez sur l'icône `Edit` pour modifier, `Delete` pour supprimer (confirmation demandée).

## Licence & Contact

- Le projet est pour des fins pédagogiques.
- Pour des questions ou contributions, merci d'ouvrir un ticket ou un pull request.

---

Si vous voulez, je peux :
- Ajouter un README en anglais aussi (ou remplacer `README.md`),
- Ajouter des tests unitaires pour le dépôt et l'UI,
- Convertir la solution pour utiliser `hive_generator` et `hive_flutter` (je peux vous montrer comment générer les adapters et adapter le code),
- Améliorer l'accessibilité et les animations.

Souhaitez-vous que je fasse l'une des actions ci-dessus maintenant ?
