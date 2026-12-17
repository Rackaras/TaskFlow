import 'package:flutter/foundation.dart';

import '../data/task_repository.dart';
import '../domain/task.dart';

/// Estados posibles del listado.
enum TasksStatus { loading, loaded, empty, error }

/// Convierte los datos del repositorio en estado para la interfaz.
class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._repository);

  static const String loadErrorMessage = 'No se pudieron cargar las tareas.';

  final TaskRepository _repository;

  TasksStatus _status = TasksStatus.loading;
  List<Task> _tasks = const [];
  String? _errorMessage;

  TasksStatus get status => _status;
  List<Task> get tasks => _tasks;
  String? get errorMessage => _errorMessage;
  int get pendingCount => _tasks.where((task) => !task.completed).length;

  Task? taskById(int id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  /// Carga (o recarga) las tareas; también se usa para Reintentar.
  Future<void> load() async {
    _status = TasksStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _tasks = List.of(await _repository.getTasks());
      _status = _tasks.isEmpty ? TasksStatus.empty : TasksStatus.loaded;
    } catch (error) {
      debugPrint('Error al cargar tareas: $error');
      _tasks = const [];
      _errorMessage = loadErrorMessage;
      _status = TasksStatus.error;
    }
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
