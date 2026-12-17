import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../domain/task.dart';

/// Aísla los detalles de red: URL base, método HTTP y conversión del JSON.
class TaskApiService {
  TaskApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  /// Usuario de JSONPlaceholder cuyas tareas muestra la app.
  static const int userId = 1;

  final Dio _dio;

  /// GET /todos?userId=1 y conversión de cada elemento a [Task].
  Future<List<Task>> fetchTasks() async {
    final response = await _dio.get<List<dynamic>>(
      '/todos',
      queryParameters: const {'userId': userId},
    );
    final rows = response.data ?? const [];
    debugPrint('GET /todos?userId=$userId → ${rows.length} tareas');
    return [
      for (final row in rows) Task.fromJson(Map<String, dynamic>.from(row)),
    ];
  }

  /// POST /todos. Devuelve la tarea con el id que asignó el servidor.
  Future<Task> createTask(Task task) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/todos',
      data: {...task.toJson(), 'userId': userId},
    );
    debugPrint('POST /todos → HTTP ${response.statusCode}');
    return Task.fromJson(response.data!);
  }

  /// PATCH /todos/:id con los campos editables.
  Future<void> updateTask(Task task) async {
    final response = await _dio.patch<dynamic>(
      '/todos/${task.id}',
      data: task.toJson(),
    );
    debugPrint('PATCH /todos/${task.id} → HTTP ${response.statusCode}');
  }

  /// DELETE /todos/:id.
  Future<void> deleteTask(int id) async {
    final response = await _dio.delete<dynamic>('/todos/$id');
    debugPrint('DELETE /todos/$id → HTTP ${response.statusCode}');
  }
}
