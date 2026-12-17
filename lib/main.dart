import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/taskflow_app.dart';
import 'features/tasks/data/api_task_repository.dart';
import 'features/tasks/data/task_api_service.dart';
import 'features/tasks/data/task_repository.dart';
import 'features/tasks/viewmodel/tasks_viewmodel.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<TaskApiService>(create: (_) => TaskApiService()),
        Provider<TaskRepository>(
          create: (context) =>
              ApiTaskRepository(context.read<TaskApiService>()),
        ),
        ChangeNotifierProvider<TasksViewModel>(
          create: (context) =>
              TasksViewModel(context.read<TaskRepository>())..load(),
        ),
      ],
      child: const TaskFlowApp(),
    ),
  );
}
