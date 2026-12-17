import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../settings/settings_viewmodel.dart';
import '../domain/task_sort.dart';
import '../viewmodel/tasks_viewmodel.dart';
import 'task_card.dart';

/// Listado de tareas con una vista para cada estado del ViewModel.
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  static const String appName = 'TaskFlow';
  static const String courseName = 'Quinto "B"';
  static const String studentName = 'Raúl Cedeño Mendoza';

  Future<void> _openCreateForm(BuildContext context) async {
    final created = await context.push<bool>('/new');
    if (!context.mounted || created != true) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Tarea creada')));
  }

  Future<void> _toggle(BuildContext context, int id) async {
    final viewModel = context.read<TasksViewModel>();
    final ok = await viewModel.toggle(id);
    if (ok || !context.mounted) return;
    final canRetry = viewModel.lastFailure?.canRetry ?? true;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            viewModel.errorMessage ?? TasksViewModel.updateErrorMessage,
          ),
          action: canRetry
              ? SnackBarAction(
                  label: 'Reintentar',
                  onPressed: () => _toggle(context, id),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final sortOrder = context.watch<SettingsViewModel>().sortOrder;
    final isLoading = viewModel.status == TasksStatus.loading;
    final visibleTasks = sortTasks(viewModel.tasks, sortOrder);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
      appBar: AppBar(
        title: const Text(appName),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: isLoading
                ? null
                : () => context.read<TasksViewModel>().load(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Preferencias',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SummaryHeader(pendingCount: viewModel.pendingCount),
          Expanded(
            child: switch (viewModel.status) {
              TasksStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              TasksStatus.empty => const _MessageView(
                icon: Icons.inbox_outlined,
                message: 'No hay tareas por ahora.',
                actionLabel: 'Actualizar',
              ),
              TasksStatus.error => _MessageView(
                icon: Icons.cloud_off,
                message:
                    viewModel.errorMessage ?? TasksViewModel.loadErrorMessage,
                actionLabel: 'Reintentar',
              ),
              TasksStatus.loaded => RefreshIndicator(
                onRefresh: () => context.read<TasksViewModel>().load(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: visibleTasks.length,
                  itemBuilder: (context, index) {
                    final task = visibleTasks[index];
                    return TaskCard(
                      key: ValueKey(task.id),
                      task: task,
                      onTap: () => context.push('/task/${task.id}'),
                      onToggle: () => _toggle(context, task.id),
                    );
                  },
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.pendingCount});

  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent, width: 2),
      ),
      child: Row(
        children: [
          Text(
            '$pendingCount',
            style: textTheme.displaySmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'tareas pendientes',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Creador: ${TaskListScreen.studentName} · '
                  '${TaskListScreen.courseName}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Vista para los estados vacío y error, con un botón que vuelve a cargar.
class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    required this.actionLabel,
  });

  final IconData icon;
  final String message;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<TasksViewModel>().load(),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
