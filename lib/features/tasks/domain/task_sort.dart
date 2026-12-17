import 'task.dart';

/// Criterios de orden disponibles para el listado.
enum TaskSortOrder {
  recent('Recientes'),
  priority('Prioridad'),
  title('Título');

  const TaskSortOrder(this.label);

  final String label;

  /// Convierte el nombre guardado en preferencias; si no existe, usa recientes.
  static TaskSortOrder fromName(String? name) {
    for (final order in values) {
      if (order.name == name) return order;
    }
    return recent;
  }
}

/// Devuelve una copia ordenada de [tasks]; no modifica la lista original.
List<Task> sortTasks(List<Task> tasks, TaskSortOrder order) {
  final sorted = List.of(tasks);
  switch (order) {
    case TaskSortOrder.recent:
      break; // La lista ya llega con las más nuevas primero.
    case TaskSortOrder.priority:
      // A igual prioridad se mantiene el orden original.
      _stableSort(
        sorted,
        (a, b) => _priorityRank(a.priority) - _priorityRank(b.priority),
      );
    case TaskSortOrder.title:
      _stableSort(
        sorted,
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
  }
  return sorted;
}

int _priorityRank(String priority) {
  final index = Task.priorities.indexOf(priority);
  return index == -1 ? Task.priorities.length : index;
}

/// Ordenamiento estable por inserción (las listas son pequeñas).
void _stableSort(List<Task> list, int Function(Task, Task) compare) {
  for (var i = 1; i < list.length; i++) {
    final current = list[i];
    var j = i - 1;
    while (j >= 0 && compare(list[j], current) > 0) {
      list[j + 1] = list[j];
      j--;
    }
    list[j + 1] = current;
  }
}
