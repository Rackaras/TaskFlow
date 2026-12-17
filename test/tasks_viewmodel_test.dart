import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/viewmodel/tasks_viewmodel.dart';

import 'support/fake_task_repository.dart';
import 'support/test_app.dart';

const _tasks = [
  Task(id: 1, title: 'Primera'),
  Task(id: 2, title: 'Segunda', completed: true),
];

void main() {
  group('TasksViewModel.load', () {
    test('pasa de loading a loaded con las tareas del repositorio', () async {
      final viewModel = TasksViewModel(FakeTaskRepository(tasks: _tasks));
      expect(viewModel.status, TasksStatus.loading);

      await viewModel.load();

      expect(viewModel.status, TasksStatus.loaded);
      expect(viewModel.tasks, hasLength(2));
      expect(viewModel.pendingCount, 1);
    });

    test('queda en empty cuando no hay tareas', () async {
      final viewModel = TasksViewModel(FakeTaskRepository());

      await viewModel.load();

      expect(viewModel.status, TasksStatus.empty);
    });

    test('queda en error con mensaje y lista vacía si falla', () async {
      final viewModel = TasksViewModel(
        FakeTaskRepository(error: Exception('sin red')),
      );

      await viewModel.load();

      expect(viewModel.status, TasksStatus.error);
      expect(viewModel.errorMessage, TasksViewModel.loadErrorMessage);
      expect(viewModel.tasks, isEmpty);
    });

    test('reintentar limpia el error y carga las tareas', () async {
      final repository = FakeTaskRepository(error: Exception('sin red'));
      final viewModel = TasksViewModel(repository);
      await viewModel.load();

      repository
        ..error = null
        ..tasks = _tasks;
      await viewModel.load();

      expect(viewModel.status, TasksStatus.loaded);
      expect(viewModel.errorMessage, isNull);
    });
  });

  group('Pantalla del listado', () {
    usePhoneSize();

    testWidgets('muestra un indicador mientras carga', (tester) async {
      final gate = Completer<void>();
      await tester.pumpWidget(
        buildTestApp(
          repository: FakeTaskRepository(tasks: _tasks, gate: gate),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Primera'), findsOneWidget);
    });

    testWidgets('muestra el estado vacío', (tester) async {
      await tester.pumpWidget(buildTestApp(repository: FakeTaskRepository()));
      await tester.pumpAndSettle();

      expect(find.text('No hay tareas por ahora.'), findsOneWidget);
      expect(find.text('Actualizar'), findsOneWidget);
    });

    testWidgets('Reintentar recupera la lista después de un error', (
      tester,
    ) async {
      final repository = FakeTaskRepository(error: Exception('sin red'));
      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();
      expect(find.text(TasksViewModel.loadErrorMessage), findsOneWidget);

      repository
        ..error = null
        ..tasks = _tasks;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Primera'), findsOneWidget);
      expect(repository.calls, 2);
    });

    testWidgets('el botón Actualizar tareas vuelve a consultar', (
      tester,
    ) async {
      final repository = FakeTaskRepository(tasks: _tasks);
      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Actualizar tareas'));
      await tester.pumpAndSettle();

      expect(repository.calls, 2);
    });
  });
}
