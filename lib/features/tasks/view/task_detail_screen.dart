import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../../core/date_format.dart';
import '../../settings/settings_viewmodel.dart';
import '../viewmodel/tasks_viewmodel.dart';

/// Detalle de una tarea; la busca por id en el ViewModel compartido.
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  void _showMessage(
    BuildContext context,
    String message, {
    VoidCallback? onRetry,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: onRetry == null
              ? null
              : SnackBarAction(label: 'Reintentar', onPressed: onRetry),
        ),
      );
  }

  /// Muestra el error de la última escritura y ofrece reintentar si aplica.
  void _showFailure(
    BuildContext context,
    TasksViewModel viewModel,
    VoidCallback retry,
  ) {
    final canRetry = viewModel.lastFailure?.canRetry ?? true;
    _showMessage(
      context,
      viewModel.errorMessage ?? 'Ocurrió un error',
      onRetry: canRetry ? retry : null,
    );
  }

  Future<void> _toggle(BuildContext context, int id) async {
    final viewModel = context.read<TasksViewModel>();
    final ok = await viewModel.toggle(id);
    if (!context.mounted) return;
    if (ok) {
      _showMessage(context, 'Tarea actualizada');
    } else {
      _showFailure(context, viewModel, () => _toggle(context, id));
    }
  }

  Future<void> _edit(BuildContext context, int id) async {
    final updated = await context.push<bool>('/task/$id/edit');
    if (!context.mounted || updated != true) return;
    _showMessage(context, 'Tarea actualizada');
  }

  Future<void> _delete(BuildContext context, int id) async {
    // La confirmación se puede desactivar en Preferencias.
    if (!context.read<SettingsViewModel>().confirmDelete) {
      await _confirmedDelete(context, id);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: const Text('¿Seguro que quieres eliminar esta tarea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _confirmedDelete(context, id);
  }

  Future<void> _confirmedDelete(BuildContext context, int id) async {
    final viewModel = context.read<TasksViewModel>();
    final ok = await viewModel.deleteTask(id);
    if (!context.mounted) return;
    if (ok) {
      _showMessage(context, 'Tarea eliminada');
      context.pop();
    } else {
      _showFailure(context, viewModel, () => _confirmedDelete(context, id));
    }
  }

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
          : SingleChildScrollView(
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
                    onPressed: viewModel.isSaving
                        ? null
                        : () => _toggle(context, task.id),
                    child: Text(
                      task.completed
                          ? 'Marcar como pendiente'
                          : 'Marcar como completada',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: viewModel.isSaving
                        ? null
                        : () => _edit(context, task.id),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar tarea'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: viewModel.isSaving
                        ? null
                        : () => _delete(context, task.id),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Eliminar tarea'),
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
