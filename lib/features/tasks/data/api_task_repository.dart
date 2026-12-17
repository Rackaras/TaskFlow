import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

/// [TaskRepository] que obtiene y modifica las tareas en la API REST.
///
/// Traduce los errores de red y de formato a [TaskFailure] para que el
/// ViewModel no dependa de Dio.
class ApiTaskRepository implements TaskRepository {
  ApiTaskRepository(this._apiService);

  /// Mayor id que existe en JSONPlaceholder.
  ///
  /// La API simula las escrituras: las tareas creadas no quedan guardadas,
  /// así que editar o borrar un id mayor respondería con error. Esas tareas
  /// solo existen en la app y no se envían.
  static const int maxRemoteId = 200;

  final TaskApiService _apiService;
  int _nextLocalId = maxRemoteId + 1;

  @override
  Future<List<Task>> getTasks() => _guard(_apiService.fetchTasks);

  /// Envía el POST y asigna un id local único: la API siempre responde 201.
  @override
  Future<Task> createTask(Task task) async {
    await _guard(() => _apiService.createTask(task));
    return task.copyWith(id: _nextLocalId++);
  }

  @override
  Future<void> updateTask(Task task) async {
    if (task.id > maxRemoteId) return;
    await _guard(() => _apiService.updateTask(task));
  }

  @override
  Future<void> deleteTask(int id) async {
    if (id > maxRemoteId) return;
    await _guard(() => _apiService.deleteTask(id));
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      debugPrint('Error de red: $error');
      throw mapDioException(error);
    } on FormatException catch (error) {
      debugPrint('Respuesta inesperada: $error');
      throw _unexpectedData;
    } on TypeError catch (error) {
      debugPrint('Respuesta inesperada: $error');
      throw _unexpectedData;
    }
  }

  static const _unexpectedData = TaskFailure(
    'La API devolvió datos inesperados.',
    TaskFailureKind.server,
  );

  @visibleForTesting
  static TaskFailure mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TaskFailure(
          'El servidor tardó demasiado en responder.',
          TaskFailureKind.timeout,
        );
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode ?? 0;
        if (status == 400 || status == 422) {
          return const TaskFailure(
            'La API rechazó los datos enviados.',
            TaskFailureKind.validation,
          );
        }
        return TaskFailure(
          'El servidor respondió con un error (HTTP $status).',
          TaskFailureKind.server,
        );
      default:
        return const TaskFailure(
          'Sin conexión. Revisa tu internet.',
          TaskFailureKind.network,
        );
    }
  }
}
