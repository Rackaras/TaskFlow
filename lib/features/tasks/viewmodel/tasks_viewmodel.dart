import 'package:flutter/foundation.dart';

import '../data/task_repository.dart';
import '../domain/task.dart';

/// Convierte los datos del repositorio en estado para la interfaz.
class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._repository);

  final TaskRepository _repository;

  List<Task> _tasks = const [];

  List<Task> get tasks => _tasks;
  int get pendingCount => _tasks.where((task) => !task.completed).length;

  Task? taskById(int id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  Future<void> load() async {
    _tasks = List.of(await _repository.getTasks());
    notifyListeners();
  }

  void toggle(int id) {
    _tasks = [
      for (final task in _tasks)
        if (task.id == id) task.copyWith(completed: !task.completed) else task,
    ];
    notifyListeners();
  }
}
