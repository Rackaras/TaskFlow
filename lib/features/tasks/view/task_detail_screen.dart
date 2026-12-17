import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../../core/date_format.dart';
import '../viewmodel/tasks_viewmodel.dart';

/// Detalle de una tarea; la busca por id en el ViewModel compartido.
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final id = int.tryParse(taskId);
    final task = id == null ? null : viewModel.taskById(id);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: task == null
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
                    task.title,
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(task.description),
                  ],
                  const SizedBox(height: 16),
                  Text('Prioridad: ${task.priority}'),
                  const SizedBox(height: 8),
                  Text(
                    task.completed ? 'Estado: completada' : 'Estado: pendiente',
                  ),
                  if (task.dueDate != null) ...[
                    const SizedBox(height: 8),
                    Text('Fecha límite: ${formatDate(task.dueDate!)}'),
                  ],
                  const SizedBox(height: 8),
                  Text('Identificador: ${task.id}'),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () =>
                        context.read<TasksViewModel>().toggle(task.id),
                    child: Text(
                      task.completed
                          ? 'Marcar como pendiente'
                          : 'Marcar como completada',
                    ),
                  ),
                  const SizedBox(height: 12),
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
