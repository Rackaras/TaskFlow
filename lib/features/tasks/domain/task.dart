/// Tarea de TaskFlow (Semana 3 - Sesión 5).
///
/// `completed` representa el estado: `false` es pendiente y `true` completada.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = 'Media',
    this.completed = false,
  });

  /// Crea una tarea desde el JSON de la API.
  ///
  /// La API no envía descripción ni prioridad, así que usan sus valores por
  /// defecto cuando faltan.
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      priority: json['priority'] as String? ?? 'Media',
      completed: json['completed'] as bool? ?? false,
    );
  }

  /// Prioridades admitidas, de mayor a menor.
  static const List<String> priorities = ['Alta', 'Media', 'Baja'];

  final int id;
  final String title;
  final String description;
  final String priority;
  final bool completed;

  Task copyWith({
    String? title,
    String? description,
    String? priority,
    bool? completed,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
    );
  }
}
