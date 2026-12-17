import 'dart:async';

import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

/// Repositorio falso: devuelve [tasks], lanza [error] o espera a [gate].
///
/// [writeError] hace fallar las escrituras (crear, editar, eliminar) y las
/// listas `created`, `updated` y `deleted` registran lo que se envió.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    this.tasks = const [],
    this.error,
    this.gate,
    this.writeError,
  });

  List<Task> tasks;
  Object? error;
  Completer<void>? gate;
  Object? writeError;
  int calls = 0;
  int _nextId = 500;

  final List<Task> created = [];
  final List<Task> updated = [];
  final List<int> deleted = [];

  @override
  Future<List<Task>> getTasks() async {
    calls++;
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return tasks;
  }

  @override
  Future<Task> createTask(Task task) async {
    if (writeError != null) throw writeError!;
    created.add(task);
    return task.copyWith(id: _nextId++);
  }

  @override
  Future<void> updateTask(Task task) async {
    if (writeError != null) throw writeError!;
    updated.add(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    if (writeError != null) throw writeError!;
    deleted.add(id);
  }
}
