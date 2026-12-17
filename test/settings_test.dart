import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:taskflow/core/settings_store.dart';
import 'package:taskflow/features/settings/settings_viewmodel.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_sort.dart';
import 'package:taskflow/features/tasks/view/task_card.dart';

import 'support/fake_task_repository.dart';
import 'support/memory_settings_store.dart';
import 'support/test_app.dart';

const _tasks = [
  Task(id: 1, title: 'beta', priority: 'Baja'),
  Task(id: 2, title: 'Alfa', priority: 'Media'),
  Task(id: 3, title: 'gamma', priority: 'Alta'),
  Task(id: 4, title: 'delta', priority: 'Media'),
];

List<int> _ids(List<Task> tasks) => [for (final task in tasks) task.id];

void main() {
  group('sortTasks', () {
    test('recientes conserva el orden recibido', () {
      expect(_ids(sortTasks(_tasks, TaskSortOrder.recent)), [1, 2, 3, 4]);
    });

    test('prioridad va de Alta a Baja y es estable', () {
      expect(_ids(sortTasks(_tasks, TaskSortOrder.priority)), [3, 2, 4, 1]);
    });

    test('título ignora mayúsculas', () {
      expect(_ids(sortTasks(_tasks, TaskSortOrder.title)), [2, 1, 4, 3]);
    });

    test('no modifica la lista original', () {
      final original = List.of(_tasks);
      sortTasks(original, TaskSortOrder.title);
      expect(_ids(original), [1, 2, 3, 4]);
    });

    test('un nombre guardado desconocido vuelve a recientes', () {
      expect(TaskSortOrder.fromName('otro'), TaskSortOrder.recent);
      expect(TaskSortOrder.fromName('title'), TaskSortOrder.title);
    });
  });

  group('SettingsViewModel', () {
    test('usa valores por defecto sin datos guardados', () {
      final settings = SettingsViewModel(MemorySettingsStore());
      expect(settings.sortOrder, TaskSortOrder.recent);
      expect(settings.confirmDelete, isTrue);
    });

    test('guarda los cambios y los recupera en otra instancia', () async {
      final store = MemorySettingsStore();
      final settings = SettingsViewModel(store);

      await settings.setSortOrder(TaskSortOrder.priority);
      await settings.setConfirmDelete(false);

      final reopened = SettingsViewModel(store);
      expect(reopened.sortOrder, TaskSortOrder.priority);
      expect(reopened.confirmDelete, isFalse);
    });

    test('restablecer borra lo guardado', () async {
      final store = MemorySettingsStore({
        SettingsViewModel.sortOrderKey: 'title',
        SettingsViewModel.confirmDeleteKey: false,
      });
      final settings = SettingsViewModel(store);

      await settings.reset();

      expect(settings.sortOrder, TaskSortOrder.recent);
      expect(settings.confirmDelete, isTrue);
      expect(store.values, isEmpty);
    });

    test('funciona sobre shared_preferences', () async {
      SharedPreferences.setMockInitialValues({
        SettingsViewModel.sortOrderKey: 'title',
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsViewModel(SharedPreferencesSettingsStore(prefs));
      expect(settings.sortOrder, TaskSortOrder.title);

      await settings.setConfirmDelete(false);
      expect(prefs.getBool(SettingsViewModel.confirmDeleteKey), isFalse);
    });
  });

  group('Preferencias en la interfaz', () {
    usePhoneSize();

    testWidgets('cambiar el orden reordena el listado y se guarda', (
      tester,
    ) async {
      final store = MemorySettingsStore();
      await tester.pumpWidget(
        buildTestApp(
          repository: FakeTaskRepository(tasks: _tasks),
          settingsStore: store,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Preferencias'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Título'));
      await tester.pumpAndSettle();
      expect(store.values[SettingsViewModel.sortOrderKey], 'title');

      await tester.pageBack();
      await tester.pumpAndSettle();

      final titles = [
        for (final card in tester.widgetList<TaskCard>(find.byType(TaskCard)))
          card.task.title,
      ];
      // La lista es perezosa: se comparan las tarjetas que se alcanzan a construir.
      const expected = ['Alfa', 'beta', 'delta', 'gamma'];
      expect(titles, isNotEmpty);
      expect(titles, expected.take(titles.length).toList());
    });

    testWidgets('sin confirmación se elimina directamente', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          repository: const LocalTaskRepository(),
          settingsStore: MemorySettingsStore({
            SettingsViewModel.confirmDeleteKey: false,
          }),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repasar variables y tipos en Dart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar tarea'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Tarea eliminada'), findsOneWidget);
      expect(find.text('Repasar variables y tipos en Dart'), findsNothing);
    });
  });
}
