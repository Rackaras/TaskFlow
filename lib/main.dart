import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/taskflow_app.dart';
import 'core/settings_store.dart';
import 'features/settings/settings_viewmodel.dart';
import 'features/tasks/data/api_task_repository.dart';
import 'features/tasks/data/task_api_service.dart';
import 'features/tasks/data/task_repository.dart';
import 'features/tasks/viewmodel/tasks_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Las preferencias se leen antes de mostrar la app para evitar parpadeos.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        Provider<SettingsStore>.value(
          value: SharedPreferencesSettingsStore(prefs),
        ),
        ChangeNotifierProvider<SettingsViewModel>(
          create: (context) => SettingsViewModel(context.read<SettingsStore>()),
        ),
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
