import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/core/settings_store.dart';
import 'package:taskflow/features/settings/settings_viewmodel.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/viewmodel/tasks_viewmodel.dart';

import 'memory_settings_store.dart';

/// Arma la app con los mismos providers que `main.dart`.
Widget buildTestApp({
  TaskRepository repository = const LocalTaskRepository(),
  SettingsStore? settingsStore,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SettingsViewModel>(
        create: (_) =>
            SettingsViewModel(settingsStore ?? MemorySettingsStore()),
      ),
      Provider<TaskRepository>.value(value: repository),
      ChangeNotifierProvider<TasksViewModel>(
        create: (context) =>
            TasksViewModel(context.read<TaskRepository>())..load(),
      ),
    ],
    child: const TaskFlowApp(),
  );
}

/// Usa un tamaño de teléfono para que la lista quepa en las pruebas.
void usePhoneSize() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });
}

/// Toca la tarjeta con [title] tras desplazarla al inicio de la lista, para
/// que el botón flotante no la tape.
Future<void> tapTask(WidgetTester tester, String title) async {
  final card = find.text(title);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
}
