import 'task.dart';

/// Filtro por estado de la tarea.
enum TaskStatusFilter {
  all('Todas'),
  pending('Pendientes'),
  completed('Completadas');

  const TaskStatusFilter(this.label);

  final String label;

  static TaskStatusFilter fromName(String? name) {
    for (final filter in values) {
      if (filter.name == name) return filter;
    }
    return all;
  }

  bool matches(Task task) => switch (this) {
    all => true,
    pending => !task.completed,
    completed => task.completed,
  };
}

/// Combina búsqueda por título, estado y prioridad.
class TaskFilter {
  const TaskFilter({
    this.query = '',
    this.status = TaskStatusFilter.all,
    this.priority,
  });

  final String query;
  final TaskStatusFilter status;

  /// `null` significa cualquier prioridad.
  final String? priority;

  bool get isActive =>
      query.trim().isNotEmpty ||
      status != TaskStatusFilter.all ||
      priority != null;

  List<Task> apply(List<Task> tasks) {
    final needle = normalizeText(query.trim());
    return [
      for (final task in tasks)
        if (status.matches(task) &&
            (priority == null || task.priority == priority) &&
            (needle.isEmpty || normalizeText(task.title).contains(needle)))
          task,
    ];
  }
}

const _accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u'};

/// Minúsculas y sin tildes, para que "titulo" encuentre "Título".
String normalizeText(String text) {
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString();
}
