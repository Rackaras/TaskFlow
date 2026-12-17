import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../viewmodel/tasks_viewmodel.dart';
import 'task_card.dart';

/// Listado de tareas; el estado vive en [TasksViewModel].
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  static const String appName = 'TaskFlow';
  static const String courseName = 'Quinto "B"';
  static const String studentName = 'Raúl Cedeño Mendoza';

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text(appName), centerTitle: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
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
                  '${viewModel.pendingCount}',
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
                        'Creador: $studentName · $courseName',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: viewModel.tasks.length,
              itemBuilder: (context, index) {
                final task = viewModel.tasks[index];
                return TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  onTap: () => context.push('/task/${task.id}'),
                  onToggle: () =>
                      context.read<TasksViewModel>().toggle(task.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
