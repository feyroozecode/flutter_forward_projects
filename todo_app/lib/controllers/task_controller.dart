import 'package:get/get.dart';
import 'package:todo_app/models/task.dart';

class TaskController extends GetxController {
  var tasks = <Task>[].obs; // un Etat Observable

  // Ajouter une tache
  void addTask(Task task) {
    tasks.add(task);
  }

  // Supprimer une tache
  void removeTask(String task) {
    tasks.remove(task);
  }

  // Marquer une tache comme completee
  void toggleTaskCompletion(int index) {
    if (index >= 0 && index < tasks.length) {
      tasks[index].isCompleted = !tasks[index].isCompleted;
      tasks.refresh(); // Notifier les ecouteurs de la modification
    }
    
  }

  // supprimer toutes les taches
  void clearTasks() {
    tasks.clear();
  }

  void updateTask(int index, Task newTask) {
    if (index >= 0 && index < tasks.length) {
      tasks[index] = newTask;
    }
  }

  // Obtenir le nombre de taches
  int get totalTasks => tasks.length;
}
