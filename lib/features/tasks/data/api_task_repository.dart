import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

/// [TaskRepository] que obtiene y modifica las tareas en la API REST.
class ApiTaskRepository implements TaskRepository {
  ApiTaskRepository(this._apiService);

  /// Mayor id que existe en JSONPlaceholder.
  ///
  /// La API simula las escrituras: las tareas creadas no quedan guardadas,
  /// así que editar o borrar un id mayor respondería con error. Esas tareas
  /// solo existen en la app y no se envían.
  static const int maxRemoteId = 200;

  final TaskApiService _apiService;
  int _nextLocalId = maxRemoteId + 1;

  @override
  Future<List<Task>> getTasks() => _apiService.fetchTasks();

  /// Envía el POST y asigna un id local único: la API siempre responde 201.
  @override
  Future<Task> createTask(Task task) async {
    await _apiService.createTask(task);
    return task.copyWith(id: _nextLocalId++);
  }

  @override
  Future<void> updateTask(Task task) async {
    if (task.id > maxRemoteId) return;
    await _apiService.updateTask(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    if (id > maxRemoteId) return;
    await _apiService.deleteTask(id);
  }
}
