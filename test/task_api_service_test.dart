import 'package:flutter_test/flutter_test.dart';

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
}
