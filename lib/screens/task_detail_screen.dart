import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/local_tasks.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';

/// Detalle de una tarea (Semana 2 - Sesión 4).
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId, this.task});

  final String taskId;
  final Task? task;

  /// Usa la tarea recibida o, si se abrió solo con el id, la busca localmente.
  Task? get _resolvedTask {
    if (task != null) return task;
    final id = int.tryParse(taskId);
    for (final item in localTasks) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final current = _resolvedTask;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: current == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Tarea no encontrada'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Volver al listado'),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    current.title,
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (current.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(current.description),
                  ],
                  const SizedBox(height: 16),
                  Text('Prioridad: ${current.priority}'),
                  const SizedBox(height: 8),
                  Text(
                    current.completed
                        ? 'Estado: completada'
                        : 'Estado: pendiente',
                  ),
                  const SizedBox(height: 8),
                  Text('Identificador: ${current.id}'),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Volver al listado'),
                  ),
                ],
              ),
            ),
    );
  }
}
