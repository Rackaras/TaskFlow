import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/data/local_tasks.dart';
import 'package:taskflow/main.dart';
import 'package:taskflow/widgets/task_card.dart';

void main() {
  // Tamaño de teléfono para que la lista quepa en la prueba.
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

  testWidgets('La lista desplazable llega hasta la última tarea local', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());

    expect(localTasks.length, greaterThanOrEqualTo(5));
    expect(find.byType(TaskCard), findsWidgets);

    // ListView.builder solo construye lo visible: hay que desplazarse.
    await tester.scrollUntilVisible(
      find.text(localTasks.last.title),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text(localTasks.last.title), findsOneWidget);
  });

  testWidgets('Completar una tarea actualiza el contador de pendientes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());
    final pending = localTasks.where((task) => !task.completed).length;
    expect(find.text('$pending'), findsOneWidget);

    await tester.tap(find.byTooltip('Marcar como completada').first);
    await tester.pump();

    expect(find.text('${pending - 1}'), findsOneWidget);
  });

  testWidgets('Lista, detalle y regreso al listado', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());

    await tester.tap(find.text('Repasar variables y tipos en Dart'));
    await tester.pumpAndSettle();
    expect(find.text('Detalle de tarea'), findsOneWidget);
    expect(find.text('Prioridad: Media'), findsOneWidget);
    expect(find.text('Estado: pendiente'), findsOneWidget);

    await tester.tap(find.text('Volver al listado'));
    await tester.pumpAndSettle();
    expect(find.byType(TaskCard), findsWidgets);
    expect(find.text('Detalle de tarea'), findsNothing);
  });

  testWidgets('El detalle muestra el estado actual de la tarea', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());

    await tester.tap(find.byTooltip('Marcar como completada').first);
    await tester.pump();
    await tester.tap(find.text('Repasar variables y tipos en Dart'));
    await tester.pumpAndSettle();

    expect(find.text('Estado: completada'), findsOneWidget);
  });
}
