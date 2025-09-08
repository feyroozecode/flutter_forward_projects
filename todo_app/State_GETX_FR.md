# Guide d'Implémentation de GetX pour la Gestion d'État dans l'Application Todo

Ce guide explique comment implémenter GetX pour la gestion d'état et la sauvegarde des tâches dans notre application Todo Flutter.

## Étape 1 : Installation des Dépendances

Ajoutez les dépendances suivantes dans votre fichier `pubspec.yaml` :

```yaml
dependencies:
  get: ^4.6.5
  get_storage: ^2.1.1
```

Exécutez ensuite :
```bash
flutter pub get
```

## Étape 2 : Création du Contrôleur GetX

Créez un nouveau fichier `lib/controllers/task_controller.dart` :

```dart
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/task.dart';

class TaskController extends GetxController {
  var tasks = <Task>[].obs;
  final storage = GetStorage();
  static const String STORAGE_KEY = 'tasks';

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  void loadTasks() {
    final List<dynamic>? storedTasks = storage.read(STORAGE_KEY);
    if (storedTasks != null) {
      tasks.value = storedTasks.map((task) => Task.fromJson(task)).toList();
    }
  }

  void saveTasks() {
    final List<Map<String, dynamic>> tasksJson = 
      tasks.map((task) => task.toJson()).toList();
    storage.write(STORAGE_KEY, tasksJson);
  }

  void addTask(Task task) {
    tasks.add(task);
    saveTasks();
  }

  void updateTask(int index, Task task) {
    tasks[index] = task;
    saveTasks();
  }

  void deleteTask(int index) {
    tasks.removeAt(index);
    saveTasks();
  }

  void toggleTaskCompletion(int index) {
    tasks[index].isCompleted = !tasks[index].isCompleted;
    saveTasks();
  }
}
```

## Étape 3 : Modification du Modèle Task

Mettez à jour le fichier `lib/models/task.dart` pour ajouter la sérialisation :

```dart
class Task {
  String title;
  String description;
  bool isCompleted;
  DateTime? dueDate;

  Task({
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'],
      description: json['description'],
      isCompleted: json['isCompleted'],
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
    );
  }
}
```

## Étape 4 : Initialisation de GetX dans main.dart

Modifiez votre `main.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'controllers/task_controller.dart';

void main() async {
  await GetStorage.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final taskController = Get.put(TaskController());

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // Votre configuration d'application...
    );
  }
}
```

## Étape 5 : Utilisation dans les Écrans

Dans vos écrans, utilisez le contrôleur comme ceci :

```dart
class HomeScreen extends StatelessWidget {
  final TaskController taskController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => ListView.builder(
        itemCount: taskController.tasks.length,
        itemBuilder: (context, index) {
          final task = taskController.tasks[index];
          return ListTile(
            title: Text(task.title),
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (_) => taskController.toggleTaskCompletion(index),
            ),
            // ...
          );
        },
      )),
      // ...
    );
  }
}
```

## Avantages de cette Implémentation

1. **État Réactif** : GetX fournit une gestion d'état réactive avec `.obs`
2. **Persistence** : Les tâches sont automatiquement sauvegardées localement
3. **Performance** : GetX est optimisé pour les performances
4. **Code Propre** : Séparation claire entre la logique métier et l'UI

## Points Importants

- Les tâches sont automatiquement sauvegardées après chaque modification
- L'état est persisté même après la fermeture de l'application
- La gestion d'état est réactive, l'UI se met à jour automatiquement
- Le code est plus maintenable avec la séparation des responsabilités

## Pour Tester

1. Ajoutez une tâche
2. Fermez l'application
3. Rouvrez l'application
4. Vérifiez que la tâche est toujours présente
