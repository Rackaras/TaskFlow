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
}
