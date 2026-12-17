import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

/// [TaskRepository] que obtiene las tareas desde la API REST.
class ApiTaskRepository implements TaskRepository {
  ApiTaskRepository(this._apiService);

  final TaskApiService _apiService;

  @override
  Future<List<Task>> getTasks() => _apiService.fetchTasks();
}
