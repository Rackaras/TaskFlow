import 'dart:async';

import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

/// Repositorio falso: devuelve [tasks], lanza [error] o espera a [gate].
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({this.tasks = const [], this.error, this.gate});

  List<Task> tasks;
  Object? error;
  Completer<void>? gate;
  int calls = 0;

  @override
  Future<List<Task>> getTasks() async {
    calls++;
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return tasks;
  }
}
