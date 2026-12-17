import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/task.dart';
import 'screens/task_detail_screen.dart';
import 'screens/task_list_screen.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const TaskFlowApp());
}

class TaskFlowApp extends StatefulWidget {
  const TaskFlowApp({super.key});

  @override
  State<TaskFlowApp> createState() => _TaskFlowAppState();
}

class _TaskFlowAppState extends State<TaskFlowApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
        GoRoute(
          path: '/task/:id',
          // El id llega en la ruta; la tarea seleccionada viaja en `extra`.
          builder: (context, state) => TaskDetailScreen(
            taskId: state.pathParameters['id']!,
            task: state.extra is Task ? state.extra as Task : null,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          tertiary: AppColors.accent,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
