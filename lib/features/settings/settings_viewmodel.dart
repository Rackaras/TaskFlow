import 'package:flutter/foundation.dart';

import '../../core/settings_store.dart';
import '../tasks/domain/task_sort.dart';

/// Preferencias del usuario que se conservan entre sesiones.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._store)
    : _sortOrder = TaskSortOrder.fromName(_store.getString(sortOrderKey)),
      _confirmDelete = _store.getBool(confirmDeleteKey) ?? true;

  static const String sortOrderKey = 'sort_order';
  static const String confirmDeleteKey = 'confirm_delete';

  final SettingsStore _store;

  TaskSortOrder _sortOrder;
  bool _confirmDelete;

  /// Orden en que se muestra el listado.
  TaskSortOrder get sortOrder => _sortOrder;

  /// Si se pide confirmación antes de eliminar una tarea.
  bool get confirmDelete => _confirmDelete;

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

  /// Vuelve a los valores por defecto y borra lo guardado.
  Future<void> reset() async {
    _sortOrder = TaskSortOrder.recent;
    _confirmDelete = true;
    notifyListeners();
    await _store.remove(sortOrderKey);
    await _store.remove(confirmDeleteKey);
  }
}
