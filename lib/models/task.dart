/// Modelo simple de una tarea (Semana 2 - Sesión 3).
class Task {
  const Task({
    required this.id,
    required this.title,
    this.priority = 'Media',
    this.completed = false,
  });

  final int id;
  final String title;
  final String priority;
  final bool completed;

  Task copyWith({String? title, String? priority, bool? completed}) {
    return Task(
      id: id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
    );
  }
}
