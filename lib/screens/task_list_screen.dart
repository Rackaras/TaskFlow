import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/local_tasks.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/task_card.dart';

/// Listado local de tareas (Semana 2 - Sesión 3).
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  static const String appName = 'TaskFlow';
  static const String courseName = 'Quinto "B"';
  static const String studentName = 'Raúl Cedeño Mendoza';

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Task> _tasks = List.of(localTasks);

  int get _pendingCount => _tasks.where((task) => !task.completed).length;

  void _toggle(int id) {
    setState(() {
      _tasks = [
        for (final task in _tasks)
          if (task.id == id)
            task.copyWith(completed: !task.completed)
          else
            task,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(TaskListScreen.appName),
        centerTitle: true,
      ),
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
                  '$_pendingCount',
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
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  onTap: () => context.push('/task/${task.id}', extra: task),
                  onToggle: () => _toggle(task.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
