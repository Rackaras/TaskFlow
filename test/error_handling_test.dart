import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/api_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/viewmodel/tasks_viewmodel.dart';

import 'support/fake_http_adapter.dart';
import 'support/fake_task_repository.dart';
import 'support/test_app.dart';

DioException _dioError(DioExceptionType type, {int? status}) {
  final options = RequestOptions(path: '/todos');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null
        ? null
        : Response(requestOptions: options, statusCode: status),
  );
}

void main() {
  group('ApiTaskRepository traduce los errores', () {
    test('timeout', () {
      final failure = ApiTaskRepository.mapDioException(
        _dioError(DioExceptionType.receiveTimeout),
      );
      expect(failure.kind, TaskFailureKind.timeout);
      expect(failure.canRetry, isTrue);
    });

    test('sin conexiÃ³n', () {
      final failure = ApiTaskRepository.mapDioException(
        _dioError(DioExceptionType.connectionError),
      );
      expect(failure.kind, TaskFailureKind.network);
      expect(failure.message, 'Sin conexiÃ³n. Revisa tu internet.');
    });

    test('error del servidor', () {
      final failure = ApiTaskRepository.mapDioException(
        _dioError(DioExceptionType.badResponse, status: 500),
      );
      expect(failure.kind, TaskFailureKind.server);
      expect(failure.message, contains('HTTP 500'));
    });

    test('validaciÃ³n (400/422) no ofrece reintentar', () {
      final failure = ApiTaskRepository.mapDioException(
        _dioError(DioExceptionType.badResponse, status: 422),
      );
      expect(failure.kind, TaskFailureKind.validation);
      expect(failure.canRetry, isFalse);
    });

    test('una respuesta HTTP 503 llega como TaskFailure de servidor', () async {
      final repository = ApiTaskRepository(
        TaskApiService(dio: fakeDio(FakeHttpAdapter((_) => (503, null)))),
      );

      await expectLater(
        repository.getTasks(),
        throwsA(
          isA<TaskFailure>().having(
            (f) => f.kind,
            'kind',
            TaskFailureKind.server,
          ),
        ),
      );
    });

    test('datos con formato inesperado llegan como TaskFailure', () async {
      final repository = ApiTaskRepository(
        TaskApiService(
          dio: fakeDio(
            FakeHttpAdapter(
              (_) => (
                200,
                [
                  {'id': 'no-es-numero'},
                ],
              ),
            ),
          ),
        ),
      );

      await expectLater(repository.getTasks(), throwsA(isA<TaskFailure>()));
    });
  });

  group('TasksViewModel con fallos', () {
    test('muestra el mensaje del TaskFailure al cargar', () async {
      final viewModel = TasksViewModel(
        FakeTaskRepository(
          error: const TaskFailure('Sin conexiÃ³n.', TaskFailureKind.network),
        ),
      );

      await viewModel.load();

      expect(viewModel.errorMessage, 'Sin conexiÃ³n.');
      expect(viewModel.lastFailure!.kind, TaskFailureKind.network);
    });

    test(
      'ignora un segundo envÃ­o mientras el primero sigue en curso',
      () async {
        final repository = _SlowRepository();
        final viewModel = TasksViewModel(repository);

        final first = viewModel.addTask(title: 'Una');
        final second = await viewModel.addTask(title: 'Dos');
        expect(viewModel.isSaving, isTrue);
        expect(second, isFalse);

        repository.createGate.complete();
        expect(await first, isTrue);
        expect(repository.createCalls, 1);
        expect(viewModel.isSaving, isFalse);
      },
    );
  });

  group('Interfaz ante errores', () {
    usePhoneSize();

    testWidgets('el error de red se muestra y Reintentar recupera', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        error: const TaskFailure(
          'Sin conexiÃ³n. Revisa tu internet.',
          TaskFailureKind.network,
        ),
      );
      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();
      expect(find.text('Sin conexiÃ³n. Revisa tu internet.'), findsOneWidget);

      repository
        ..error = null
        ..tasks = const [Task(id: 1, title: 'Recuperada')];
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Recuperada'), findsOneWidget);
    });

    testWidgets('el SnackBar ofrece Reintentar solo si tiene sentido', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        tasks: const [Task(id: 1, title: 'Tarea')],
        writeError: const TaskFailure(
          'El servidor tardÃ³ demasiado en responder.',
          TaskFailureKind.timeout,
        ),
      );
      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Marcar como completada'));
      await tester.pumpAndSettle();
      expect(
        find.text('El servidor tardÃ³ demasiado en responder.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(SnackBarAction, 'Reintentar'), findsOne);

      repository.writeError = const TaskFailure(
        'La API rechazÃ³ los datos enviados.',
        TaskFailureKind.validation,
      );
      await tester.tap(find.byTooltip('Marcar como completada'));
      await tester.pumpAndSettle();
      expect(find.text('La API rechazÃ³ los datos enviados.'), findsOneWidget);
      expect(find.widgetWithText(SnackBarAction, 'Reintentar'), findsNothing);
    });

    testWidgets('Guardar se deshabilita con un indicador mientras envÃ­a', (
      tester,
    ) async {
      final repository = _SlowRepository();
      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nueva tarea'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Lenta');
      await tester.tap(find.text('Prioridad'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Media').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pump();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      repository.createGate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Lenta'), findsOneWidget);
      expect(repository.createCalls, 1);
    });
  });
}

/// Repositorio cuya creaciÃ³n espera a [createGate] para simular una red lenta.
class _SlowRepository extends FakeTaskRepository {
  final createGate = Completer<void>();
  int createCalls = 0;

  @override
  Future<Task> createTask(Task task) async {
    createCalls++;
    await createGate.future;
    return super.createTask(task);
  }
}
