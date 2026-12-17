import 'package:flutter/foundation.dart';

import '../data/task_repository.dart';
import '../domain/task.dart';

/// Estados posibles del listado.
enum TasksStatus { loading, loaded, empty, error }

/// Convierte los datos del repositorio en estado para la interfaz.
class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._repository);

  static const String loadErrorMessage = 'No se pudieron cargar las tareas.';
  static const String createErrorMessage = 'No se pudo crear la tarea.';
  static const String updateErrorMessage = 'No se pudo actualizar la tarea.';
  static const String deleteErrorMessage = 'No se pudo eliminar la tarea.';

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

  /// Crea la tarea en el repositorio y la agrega al inicio de la lista.
  Future<bool> addTask({
    required String title,
    String description = '',
    String priority = 'Media',
    DateTime? dueDate,
  }) async {
    final draft = Task(
      id: 0,
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      dueDate: dueDate,
    );
    try {
      final created = await _repository.createTask(draft);
      // Se conservan los datos del formulario; del repositorio solo el id.
      final task = draft.copyWith(id: created.id);
      _tasks = [task, ..._tasks];
      _status = TasksStatus.loaded;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('Error al crear tarea: $error');
      _errorMessage = createErrorMessage;
      notifyListeners();
      return false;
    }
  }

  /// Envía los cambios y reemplaza la tarea en la lista si salen bien.
  Future<bool> updateTask(Task task) async {
    try {
      await _repository.updateTask(task);
      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('Error al actualizar tarea: $error');
      _errorMessage = updateErrorMessage;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(int id) async {
    try {
      await _repository.deleteTask(id);
      _tasks = _tasks.where((task) => task.id != id).toList();
      _status = _tasks.isEmpty ? TasksStatus.empty : TasksStatus.loaded;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('Error al eliminar tarea: $error');
      _errorMessage = deleteErrorMessage;
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggle(int id) async {
    final task = taskById(id);
    if (task == null) return false;
    return updateTask(task.copyWith(completed: !task.completed));
  }
}
