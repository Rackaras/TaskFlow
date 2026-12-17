import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/features/settings/settings_viewmodel.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_filter.dart';
import 'package:taskflow/features/tasks/view/task_card.dart';

import 'support/fake_task_repository.dart';
import 'support/memory_settings_store.dart';
import 'support/test_app.dart';

const _tasks = [
  Task(id: 1, title: 'Leer el capítulo', priority: 'Alta'),
  Task(id: 2, title: 'Práctica de Dart', completed: true),
  Task(id: 3, title: 'Resumen del capítulo', priority: 'Baja'),
  Task(id: 4, title: 'Entregar práctica', priority: 'Alta', completed: true),
];

List<int> _ids(List<Task> tasks) => [for (final task in tasks) task.id];

List<String> _visibleTitles(WidgetTester tester) => [
  for (final card in tester.widgetList<TaskCard>(find.byType(TaskCard)))
    card.task.title,
];

void main() {
  group('TaskFilter', () {
    test('sin criterios devuelve todo y no está activo', () {
      const filter = TaskFilter();
      expect(filter.isActive, isFalse);
      expect(_ids(filter.apply(_tasks)), [1, 2, 3, 4]);
    });

    test('busca por título sin importar mayúsculas ni tildes', () {
      expect(_ids(const TaskFilter(query: 'CAPITULO').apply(_tasks)), [1, 3]);
      expect(_ids(const TaskFilter(query: '  practica ').apply(_tasks)), [
        2,
        4,
      ]);
    });

    test('un texto de solo espacios no cuenta como filtro', () {
      expect(const TaskFilter(query: '   ').isActive, isFalse);
    });

    test('combina estado y prioridad', () {
      const filter = TaskFilter(
        status: TaskStatusFilter.completed,
        priority: 'Alta',
      );
      expect(filter.isActive, isTrue);
      expect(_ids(filter.apply(_tasks)), [4]);
      expect(
        _ids(const TaskFilter(status: TaskStatusFilter.pending).apply(_tasks)),
        [1, 3],
      );
    });
  });

  group('Último filtro en preferencias', () {
    test('se guarda, se recupera y se limpia', () async {
      final store = MemorySettingsStore();
      final settings = SettingsViewModel(store);
      await settings.setStatusFilter(TaskStatusFilter.pending);
      await settings.setPriorityFilter('Baja');

      final reopened = SettingsViewModel(store);
      expect(reopened.statusFilter, TaskStatusFilter.pending);
      expect(reopened.priorityFilter, 'Baja');

      await reopened.clearFilters();
      expect(store.values, isEmpty);
    });

    test('ignora una prioridad guardada que no existe', () {
      final settings = SettingsViewModel(
        MemorySettingsStore({SettingsViewModel.priorityFilterKey: 'Urgente'}),
      );
      expect(settings.priorityFilter, isNull);
    });
  });

  group('Búsqueda y filtros en la interfaz', () {
    usePhoneSize();

    Future<void> pumpList(WidgetTester tester, [MemorySettingsStore? store]) {
      return tester
          .pumpWidget(
            buildTestApp(
              repository: FakeTaskRepository(tasks: _tasks),
              settingsStore: store,
            ),
          )
          .then((_) => tester.pumpAndSettle());
    }

    testWidgets('buscar filtra la lista y se puede limpiar', (tester) async {
      await pumpList(tester);
      expect(find.text('Mostrando 4 de 4'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'capitulo');
      await tester.pump();
      expect(_visibleTitles(tester), [
        'Leer el capítulo',
        'Resumen del capítulo',
      ]);
      expect(find.text('Mostrando 2 de 4'), findsOneWidget);

      await tester.tap(find.byTooltip('Limpiar búsqueda'));
      await tester.pump();
      expect(find.text('Mostrando 4 de 4'), findsOneWidget);
    });

    testWidgets('los chips filtran por estado y prioridad', (tester) async {
      final store = MemorySettingsStore();
      await pumpList(tester, store);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Completadas'));
      await tester.pumpAndSettle();
      expect(_visibleTitles(tester), ['Práctica de Dart', 'Entregar práctica']);

      await tester.tap(find.widgetWithText(FilterChip, 'Alta'));
      await tester.pumpAndSettle();
      expect(_visibleTitles(tester), ['Entregar práctica']);
      expect(store.values[SettingsViewModel.statusFilterKey], 'completed');
      expect(store.values[SettingsViewModel.priorityFilterKey], 'Alta');

      // Tocar otra vez la prioridad la desmarca.
      await tester.tap(find.widgetWithText(FilterChip, 'Alta'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskCard), findsNWidgets(2));
    });

    testWidgets('sin resultados muestra un mensaje y Limpiar filtros', (
      tester,
    ) async {
      await pumpList(
        tester,
        MemorySettingsStore({SettingsViewModel.statusFilterKey: 'pending'}),
      );
      // El filtro guardado se aplica al abrir.
      expect(find.byType(TaskCard), findsNWidgets(2));

      await tester.enterText(find.byType(TextField), 'práctica');
      await tester.pump();
      expect(
        find.text('Sin resultados para la búsqueda o los filtros.'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Limpiar filtros'));
      await tester.pumpAndSettle();
      expect(find.text('Mostrando 4 de 4'), findsOneWidget);
      expect(find.text('Limpiar filtros'), findsNothing);
    });

    testWidgets('el listado cumple las pautas de accesibilidad', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpList(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
