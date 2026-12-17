import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Panel de bienvenida de TaskFlow con estado local (Semana 1 - Sesión 2).
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  static const String appName = 'TaskFlow';
  static const String courseName = 'Quinto "B"';
  static const String studentName = 'Raúl Cedeño Mendoza';
  static const String welcomeMessage =
      'Organiza tu día, una tarea a la vez. ¡Bienvenido a tu nuevo gestor de tareas!';
  static const int initialPendingTasks = 5;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _pendingTasks = WelcomeScreen.initialPendingTasks;
  int _completedTasks = 0;

  void _addTask() {
    setState(() => _pendingTasks++);
  }

  void _completeTask() {
    setState(() {
      _pendingTasks--;
      _completedTasks++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(WelcomeScreen.appName),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.secondary,
                  child: Icon(
                    Icons.task_alt,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  WelcomeScreen.appName,
                  style: textTheme.headlineLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  WelcomeScreen.courseName,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Creador: ${WelcomeScreen.studentName}',
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  WelcomeScreen.welcomeMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),
                _PendingTasksCard(
                  pending: _pendingTasks,
                  completed: _completedTasks,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _addTask,
                        icon: const Icon(Icons.add),
                        label: const Text('Agregar tarea'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        // Sin pendientes no hay nada que completar.
                        onPressed: _pendingTasks > 0 ? _completeTask : null,
                        icon: const Icon(Icons.check),
                        label: const Text('Completar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta con los contadores de tareas pendientes y completadas.
class _PendingTasksCard extends StatelessWidget {
  const _PendingTasksCard({required this.pending, required this.completed});

  final int pending;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent, width: 2),
      ),
      child: Column(
        children: [
          Text(
            '$pending',
            style: textTheme.displayMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'tareas pendientes',
            style: textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Completadas: $completed',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
