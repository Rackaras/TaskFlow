import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/api_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/viewmodel/tasks_viewmodel.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

class MockTaskApiService extends Mock implements TaskApiService {}

const _network = TaskFailure('Sin conexión.', TaskFailureKind.network);

const _tasks = [
  Task(id: 1, title: 'Leer', priority: 'Alta'),
  Task(id: 2, title: 'Practicar', completed: true),
];

void main() {
  setUpAll(() {
    registerFallbackValue(const Task(id: 0, title: 'fallback'));
  });

  group('TasksViewModel con un repositorio simulado', () {
    late MockTaskRepository repository;
    late TasksViewModel viewModel;

    setUp(() {
      repository = MockTaskRepository();
      viewModel = TasksViewModel(repository);
    });

    test('load pide las tareas una vez y calcula pendientes', () async {
      when(() => repository.getTasks()).thenAnswer((_) async => _tasks);

      await viewModel.load();

      verify(() => repository.getTasks()).called(1);
      expect(viewModel.status, TasksStatus.loaded);
      expect(viewModel.pendingCount, 1);
    });

    test('un fallo deja el estado de error y Reintentar lo recupera', () async {
      when(() => repository.getTasks()).thenThrow(_network);
      await viewModel.load();
      expect(viewModel.status, TasksStatus.error);
      expect(viewModel.errorMessage, 'Sin conexión.');

      when(() => repository.getTasks()).thenAnswer((_) async => _tasks);
      await viewModel.load();
      expect(viewModel.status, TasksStatus.loaded);
      expect(viewModel.errorMessage, isNull);
    });

    test('addTask envía título y descripción sin espacios extremos', () async {
      when(() => repository.getTasks()).thenAnswer((_) async => _tasks);
      when(() => repository.createTask(any())).thenAnswer(
        (call) async =>
            (call.positionalArguments.first as Task).copyWith(id: 300),
      );
      await viewModel.load();

      await viewModel.addTask(
        title: '  Nueva  ',
        description: ' Detalle ',
        priority: 'Baja',
      );

      final sent =
          verify(() => repository.createTask(captureAny())).captured.single
              as Task;
      expect(sent.title, 'Nueva');
      expect(sent.description, 'Detalle');
      expect(sent.priority, 'Baja');
      expect(viewModel.tasks.first.id, 300);
    });

    test('toggle que falla no cambia el estado de la tarea', () async {
      when(() => repository.getTasks()).thenAnswer((_) async => _tasks);
      when(() => repository.updateTask(any())).thenThrow(_network);
      await viewModel.load();

      final ok = await viewModel.toggle(1);

      expect(ok, isFalse);
      expect(viewModel.taskById(1)!.completed, isFalse);
      expect(viewModel.lastFailure, _network);
    });

    test('deleteTask llama al repositorio con el id correcto', () async {
      when(() => repository.getTasks()).thenAnswer((_) async => _tasks);
      when(() => repository.deleteTask(any())).thenAnswer((_) async {});
      await viewModel.load();

      await viewModel.deleteTask(2);

      verify(() => repository.deleteTask(2)).called(1);
      expect(viewModel.taskById(2), isNull);
    });
  });

  group('ApiTaskRepository con un servicio simulado', () {
    late MockTaskApiService api;
    late ApiTaskRepository repository;

    setUp(() {
      api = MockTaskApiService();
      repository = ApiTaskRepository(api);
    });

    test('createTask asigna ids locales únicos por encima de 200', () async {
      when(() => api.createTask(any()))
          .thenAnswer((_) async => const Task(id: 201, title: 'Servidor'));

      final first = await repository.createTask(const Task(id: 0, title: 'A'));
      final second = await repository.createTask(const Task(id: 0, title: 'B'));

      expect(first.id, 201);
      expect(second.id, 202);
      expect(second.title, 'B');
    });

    test('las tareas locales no se envían a la API', () async {
      await repository.updateTask(const Task(id: 250, title: 'Local'));
      await repository.deleteTask(250);

      verifyNever(() => api.updateTask(any()));
      verifyNever(() => api.deleteTask(any()));
    });

    test('un DioException se traduce a TaskFailure', () async {
      when(() => api.fetchTasks()).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/todos'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      await expectLater(
        repository.getTasks(),
        throwsA(
          isA<TaskFailure>().having(
            (f) => f.kind,
            'kind',
            TaskFailureKind.timeout,
          ),
        ),
      );
    });
  });
}
