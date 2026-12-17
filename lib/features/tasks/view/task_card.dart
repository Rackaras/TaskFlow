import 'package:flutter/material.dart';

import '../domain/task.dart';
import '../../../core/app_colors.dart';

/// Tarjeta reutilizable que muestra título, prioridad, estado e icono.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, this.onTap, this.onToggle});

  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;

  Color get _priorityColor => switch (task.priority) {
    'Alta' => AppColors.accent,
    'Baja' => AppColors.secondary,
    _ => AppColors.card,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      child: ListTile(
        leading: IconButton(
          tooltip: task.completed
              ? 'Marcar como pendiente'
              : 'Marcar como completada',
          onPressed: onToggle,
          icon: Icon(
            task.completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: task.completed ? AppColors.secondary : AppColors.primary,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            color: AppColors.textPrimary,
            decoration: task.completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          task.completed ? 'Completada' : 'Pendiente',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: Chip(
          label: Text(task.priority),
          backgroundColor: _priorityColor,
          side: BorderSide.none,
        ),
        onTap: onTap,
      ),
    );
  }
}
