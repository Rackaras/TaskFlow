import '../domain/task.dart';

/// Contrato de la fuente de verdad de las tareas.
///
/// La vista y el ViewModel dependen de este contrato, no de una
/// implementación concreta: hoy son datos locales y luego será una API.
abstract interface class TaskRepository {
  Future<List<Task>> getTasks();
}
