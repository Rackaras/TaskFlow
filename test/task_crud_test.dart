import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/viewmodel/tasks_viewmodel.dart';

import 'support/fake_task_repository.dart';
import 'support/test_app.dart';

const _tasks = [
  Task(id: 1, title: 'Primera tarea', priority: 'Alta'),
  Task(id: 2, title: 'Segunda tarea'),
];

void main() {
  group('TasksViewModel CRUD', () {
    late FakeTaskRepository repository;
    late TasksViewModel viewModel;

    setUp(() async {
      repository = FakeTaskRepository(tasks: _tasks);
      viewModel = TasksViewModel(repository);
      await viewModel.load();
    });

    test(
      'addTask envía la tarea y la agrega arriba con el id devuelto',
      () async {
        final ok = await viewModel.addTask(title: ' Nueva ', priority: 'Baja');

        expect(ok, isTrue);
        expect(repository.created.single.title, 'Nueva');
        expect(viewModel.tasks.first.title, 'Nueva');
        expect(viewModel.tasks.first.id, 500);
        expect(viewModel.pendingCount, 3);
      },
    );

    test('updateTask reemplaza la tarea después de enviarla', () async {
      final ok = await viewModel.updateTask(
        _tasks.first.copyWith(title: 'Editada'),
      );

      expect(ok, isTrue);
      expect(repository.updated.single.title, 'Editada');
      expect(viewModel.taskById(1)!.title, 'Editada');
    });

    test('toggle envía el cambio de estado', () async {
      await viewModel.toggle(2);

      expect(repository.updated.single.completed, isTrue);
      expect(viewModel.pendingCount, 1);
    });

    test('deleteTask quita la tarea y pasa a empty con la última', () async {
      await viewModel.deleteTask(1);
      await viewModel.deleteTask(2);

      expect(repository.deleted, [1, 2]);
      expect(viewModel.status, TasksStatus.empty);
    });

    test('si una escritura falla, la lista no cambia y hay mensaje', () async {
      repository.writeError = Exception('sin red');

      expect(await viewModel.toggle(1), isFalse);
      expect(await viewModel.deleteTask(1), isFalse);
      expect(viewModel.tasks, hasLength(2));
      expect(viewModel.taskById(1)!.completed, isFalse);
      expect(viewModel.errorMessage, TasksViewModel.deleteErrorMessage);
    });
  });

  group('CRUD en la interfaz', () {
    usePhoneSize();

    Future<FakeTaskRepository> openDetail(WidgetTester tester) async {
      final repository = FakeTaskRepository(tasks: _tasks);
      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Primera tarea'));
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('editar desde el detalle actualiza la tarea', (tester) async {
      final repository = await openDetail(tester);

      await tester.tap(find.text('Editar tarea'));
      await tester.pumpAndSettle();
      expect(find.text('Primera tarea'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Corregida');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Detalle de tarea'), findsOneWidget);
      expect(find.text('Corregida'), findsOneWidget);
      expect(find.text('Tarea actualizada'), findsOneWidget);
      expect(repository.updated.single.title, 'Corregida');
    });

    testWidgets('Cancelar en la confirmación no elimina', (tester) async {
      final repository = await openDetail(tester);

      await tester.tap(find.text('Eliminar tarea'));
      await tester.pumpAndSettle();
      expect(find.text('¿Seguro que quieres eliminar esta tarea?'), findsOne);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(repository.deleted, isEmpty);
      expect(find.text('Detalle de tarea'), findsOneWidget);
    });

    testWidgets('confirmar elimina y vuelve al listado', (tester) async {
      final repository = await openDetail(tester);

      await tester.tap(find.text('Eliminar tarea'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      expect(repository.deleted, [1]);
      expect(find.text('Detalle de tarea'), findsNothing);
      expect(find.text('Primera tarea'), findsNothing);
      expect(find.text('Tarea eliminada'), findsOneWidget);
    });

    testWidgets('si completar falla en la lista se muestra un SnackBar', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        tasks: _tasks,
        writeError: Exception('sin red'),
      );
      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Marcar como completada').first);
      await tester.pumpAndSettle();

      expect(find.text(TasksViewModel.updateErrorMessage), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });
}
