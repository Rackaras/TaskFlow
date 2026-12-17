import 'package:flutter/foundation.dart';

import '../../core/settings_store.dart';
import '../tasks/domain/task.dart';
import '../tasks/domain/task_filter.dart';
import '../tasks/domain/task_sort.dart';

/// Preferencias del usuario que se conservan entre sesiones.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._store)
    : _sortOrder = TaskSortOrder.fromName(_store.getString(sortOrderKey)),
      _confirmDelete = _store.getBool(confirmDeleteKey) ?? true,
      _statusFilter = TaskStatusFilter.fromName(
        _store.getString(statusFilterKey),
      ),
      _priorityFilter = _validPriority(_store.getString(priorityFilterKey));

  static const String sortOrderKey = 'sort_order';
  static const String confirmDeleteKey = 'confirm_delete';
  static const String statusFilterKey = 'status_filter';
  static const String priorityFilterKey = 'priority_filter';

  final SettingsStore _store;

  TaskSortOrder _sortOrder;
  bool _confirmDelete;
  TaskStatusFilter _statusFilter;
  String? _priorityFilter;

  /// Orden en que se muestra el listado.
  TaskSortOrder get sortOrder => _sortOrder;

  /// Si se pide confirmación antes de eliminar una tarea.
  bool get confirmDelete => _confirmDelete;

  /// Último filtro de estado usado; se recuerda al volver a abrir la app.
  TaskStatusFilter get statusFilter => _statusFilter;

  /// Último filtro de prioridad usado; `null` es cualquier prioridad.
  String? get priorityFilter => _priorityFilter;

  Future<void> setSortOrder(TaskSortOrder order) async {
    if (order == _sortOrder) return;
    _sortOrder = order;
    notifyListeners();
    await _store.setString(sortOrderKey, order.name);
  }

  Future<void> setConfirmDelete(bool value) async {
    if (value == _confirmDelete) return;
    _confirmDelete = value;
    notifyListeners();
    await _store.setBool(confirmDeleteKey, value);
  }

  Future<void> setStatusFilter(TaskStatusFilter filter) async {
    if (filter == _statusFilter) return;
    _statusFilter = filter;
    notifyListeners();
    await _store.setString(statusFilterKey, filter.name);
  }

  Future<void> setPriorityFilter(String? priority) async {
    final value = _validPriority(priority);
    if (value == _priorityFilter) return;
    _priorityFilter = value;
    notifyListeners();
    if (value == null) {
      await _store.remove(priorityFilterKey);
    } else {
      await _store.setString(priorityFilterKey, value);
    }
  }

  /// Quita los filtros de estado y prioridad.
  Future<void> clearFilters() async {
    _statusFilter = TaskStatusFilter.all;
    _priorityFilter = null;
    notifyListeners();
    await _store.remove(statusFilterKey);
    await _store.remove(priorityFilterKey);
  }

  /// Vuelve a los valores por defecto y borra lo guardado.
  Future<void> reset() async {
    _sortOrder = TaskSortOrder.recent;
    _confirmDelete = true;
    await _store.remove(sortOrderKey);
    await _store.remove(confirmDeleteKey);
    await clearFilters();
  }

  static String? _validPriority(String? value) =>
      Task.priorities.contains(value) ? value : null;
}
