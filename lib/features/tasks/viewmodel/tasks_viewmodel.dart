import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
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
  TaskFailure? _lastFailure;
  bool _isLoading = false;
  bool _isSaving = false;

  TasksStatus get status => _status;
  List<Task> get tasks => _tasks;
  String? get errorMessage => _errorMessage;

  /// Último fallo tipado, para decidir si ofrecer Reintentar.
  TaskFailure? get lastFailure => _lastFailure;

  /// `true` mientras se envía una escritura; evita envíos duplicados.
  bool get isSaving => _isSaving;
  int get pendingCount => _tasks.where((task) => !task.completed).length;

  Task? taskById(int id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  /// Carga (o recarga) las tareas; también se usa para Reintentar.
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _status = TasksStatus.loading;
    _clearError();
    notifyListeners();
    try {
      _tasks = List.of(await _repository.getTasks());
      _status = _tasks.isEmpty ? TasksStatus.empty : TasksStatus.loaded;
    } catch (error) {
      _tasks = const [];
      _status = TasksStatus.error;
      _setError(error, loadErrorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crea la tarea en el repositorio y la agrega al inicio de la lista.
  Future<bool> addTask({
    required String title,
    String description = '',
    String priority = 'Media',
    DateTime? dueDate,
  }) {
    final draft = Task(
      id: 0,
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      dueDate: dueDate,
    );
    return _save(createErrorMessage, () async {
      final created = await _repository.createTask(draft);
      // Se conservan los datos del formulario; del repositorio solo el id.
      _tasks = [draft.copyWith(id: created.id), ..._tasks];
      _status = TasksStatus.loaded;
    });
  }

  /// Envía los cambios y reemplaza la tarea en la lista si salen bien.
  Future<bool> updateTask(Task task) {
    return _save(updateErrorMessage, () async {
      await _repository.updateTask(task);
      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
    });
  }

  Future<bool> deleteTask(int id) {
    return _save(deleteErrorMessage, () async {
      await _repository.deleteTask(id);
      _tasks = _tasks.where((task) => task.id != id).toList();
      _status = _tasks.isEmpty ? TasksStatus.empty : TasksStatus.loaded;
    });
  }

  Future<bool> toggle(int id) async {
    final task = taskById(id);
    if (task == null) return false;
    return updateTask(task.copyWith(completed: !task.completed));
  }

  /// Ejecuta una escritura de una en una; la lista solo cambia si sale bien.
  Future<bool> _save(String fallback, Future<void> Function() action) async {
    if (_isSaving) return false;
    _isSaving = true;
    _clearError();
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      _setError(error, fallback);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void _clearError() {
    _errorMessage = null;
    _lastFailure = null;
  }

  void _setError(Object error, String fallback) {
    debugPrint('$fallback $error');
    if (error is TaskFailure) {
      _lastFailure = error;
      _errorMessage = error.message;
    } else {
      _lastFailure = null;
      _errorMessage = fallback;
    }
  }
}
