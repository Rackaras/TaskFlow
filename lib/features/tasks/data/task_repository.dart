import '../domain/task.dart';

/// Contrato de la fuente de verdad de las tareas.
///
/// La vista y el ViewModel dependen de este contrato, no de una
/// implementación concreta (API o datos locales).
abstract interface class TaskRepository {
  Future<List<Task>> getTasks();

  /// Guarda [task] y devuelve la versión creada (con el id del servidor).
  Future<Task> createTask(Task task);

  Future<void> updateTask(Task task);

  Future<void> deleteTask(int id);
}
