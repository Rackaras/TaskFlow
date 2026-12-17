import '../domain/task.dart';
import 'task_repository.dart';

/// Implementación local de [TaskRepository] con datos de ejemplo.
///
/// La app usa la API; esta versión sirve para pruebas y para trabajar sin red.
class LocalTaskRepository implements TaskRepository {
  const LocalTaskRepository();

  static const List<Task> sampleTasks = [
    Task(
      id: 1,
      title: 'Instalar Flutter y Android Studio',
      description: 'Dejar flutter doctor sin errores para Android.',
      priority: 'Alta',
      completed: true,
    ),
    Task(
      id: 2,
      title: 'Repasar variables y tipos en Dart',
      description: 'String, int, bool, listas, mapas y null safety.',
      priority: 'Media',
    ),
    Task(
      id: 3,
      title: 'Practicar Column, Row y Card',
      description: 'Armar una pantalla con layouts básicos.',
      priority: 'Media',
    ),
    Task(
      id: 4,
      title: 'Leer sobre StatefulWidget',
      description: 'Entender cuándo usar setState().',
      priority: 'Baja',
    ),
    Task(
      id: 5,
      title: 'Subir avance a GitHub',
      description: 'git add, commit con el mensaje sugerido y push.',
      priority: 'Alta',
    ),
    Task(id: 6, title: 'Preparar preguntas para la clase', priority: 'Baja'),
  ];

  @override
  Future<List<Task>> getTasks() async => sampleTasks;

  // Sin servidor: el ViewModel ya mantiene la lista en memoria.
  static int _nextId = 100;

  @override
  Future<Task> createTask(Task task) async => task.copyWith(id: _nextId++);

  @override
  Future<void> updateTask(Task task) async {}

  @override
  Future<void> deleteTask(int id) async {}
}
