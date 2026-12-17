import '../models/task.dart';

/// Tareas de ejemplo mientras la app no consulta una API.
const List<Task> localTasks = [
  Task(
    id: 1,
    title: 'Instalar Flutter y Android Studio',
    priority: 'Alta',
    completed: true,
  ),
  Task(id: 2, title: 'Repasar variables y tipos en Dart', priority: 'Media'),
  Task(id: 3, title: 'Practicar Column, Row y Card', priority: 'Media'),
  Task(id: 4, title: 'Leer sobre StatefulWidget', priority: 'Baja'),
  Task(id: 5, title: 'Subir avance a GitHub', priority: 'Alta'),
  Task(id: 6, title: 'Preparar preguntas para la clase', priority: 'Baja'),
];
