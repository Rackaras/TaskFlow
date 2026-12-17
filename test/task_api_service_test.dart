import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/features/tasks/data/api_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import 'support/fake_http_adapter.dart';

void main() {
  group('Task.fromJson', () {
    test('convierte id, título y estado de la API', () {
      final task = Task.fromJson({
        'userId': 1,
        'id': 7,
        'title': 'Leer documentación',
        'completed': true,
      });

      expect(task.id, 7);
      expect(task.title, 'Leer documentación');
      expect(task.completed, isTrue);
    });

    test('usa valores por defecto cuando faltan campos', () {
      final task = Task.fromJson({'id': 1, 'title': 'Sin extras'});

      expect(task.description, '');
      expect(task.priority, 'Media');
      expect(task.completed, isFalse);
    });
  });

  group('TaskApiService.fetchTasks', () {
    test('pide /todos del usuario y devuelve una lista de Task', () async {
      final adapter = FakeHttpAdapter(
        (_) => (
          200,
          [
            {'userId': 1, 'id': 1, 'title': 'Primera', 'completed': false},
            {'userId': 1, 'id': 2, 'title': 'Segunda', 'completed': true},
          ],
        ),
      );
      final service = TaskApiService(dio: fakeDio(adapter));

      final tasks = await service.fetchTasks();

      expect(adapter.requests.single.path, '/todos');
      expect(adapter.requests.single.queryParameters, {
        'userId': TaskApiService.userId,
      });
      expect(tasks.map((task) => task.title), ['Primera', 'Segunda']);
      expect(tasks.last.completed, isTrue);
    });
  });

  group('Escrituras', () {
    late FakeHttpAdapter adapter;
    late TaskApiService service;

    setUp(() {
      adapter = FakeHttpAdapter(
        (options) => switch (options.method) {
          'POST' => (201, {...options.data as Map, 'id': 201}),
          _ => (200, <String, dynamic>{}),
        },
      );
      service = TaskApiService(dio: fakeDio(adapter));
    });

    test('createTask hace POST con toJson y el userId', () async {
      final created = await service.createTask(
        const Task(id: 0, title: 'Nueva', priority: 'Alta'),
      );

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/todos');
      expect(request.data, {
        'title': 'Nueva',
        'description': '',
        'priority': 'Alta',
        'completed': false,
        'userId': TaskApiService.userId,
      });
      expect(created.id, 201);
    });

    test('updateTask hace PATCH a /todos/:id', () async {
      await service.updateTask(
        const Task(id: 5, title: 'Editada', completed: true),
      );

      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/todos/5');
      expect((request.data as Map)['completed'], isTrue);
    });

    test('deleteTask hace DELETE a /todos/:id', () async {
      await service.deleteTask(5);

      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.path, '/todos/5');
    });
  });

  group('ApiTaskRepository', () {
    test('no envía a la API las tareas creadas localmente', () async {
      final adapter = FakeHttpAdapter((_) => (200, <String, dynamic>{}));
      final repository = ApiTaskRepository(
        TaskApiService(dio: fakeDio(adapter)),
      );

      await repository.updateTask(const Task(id: 201, title: 'Local'));
      await repository.deleteTask(201);
      expect(adapter.requests, isEmpty);

      await repository.deleteTask(3);
      expect(adapter.requests.single.path, '/todos/3');
    });
  });
}
