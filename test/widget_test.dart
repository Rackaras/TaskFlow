import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/view/task_card.dart';

import 'support/test_app.dart';

void main() {
  usePhoneSize();

  const tasks = LocalTaskRepository.sampleTasks;

  testWidgets('La lista desplazable llega hasta la última tarea local', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(tasks.length, greaterThanOrEqualTo(5));
    expect(find.byType(TaskCard), findsWidgets);

    // ListView.builder solo construye lo visible: hay que desplazarse.
    await tester.scrollUntilVisible(
      find.text(tasks.last.title),
      200,
      // El campo de búsqueda también tiene un Scrollable: se usa el de la lista.
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text(tasks.last.title), findsOneWidget);
  });

  testWidgets('Completar una tarea actualiza el contador de pendientes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    final pending = tasks.where((task) => !task.completed).length;
    expect(find.text('$pending'), findsOneWidget);

    final toggle = find.byTooltip('Marcar como completada').first;
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pump();

    expect(find.text('${pending - 1}'), findsOneWidget);
  });

  testWidgets('Lista, detalle y regreso al listado', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();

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

  testWidgets('Completar desde el detalle también actualiza la lista', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    final pending = tasks.where((task) => !task.completed).length;

    await tester.tap(find.text('Repasar variables y tipos en Dart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar como completada'));
    await tester.pump();
    expect(find.text('Estado: completada'), findsOneWidget);

    await tester.tap(find.text('Volver al listado'));
    await tester.pumpAndSettle();
    expect(find.text('${pending - 1}'), findsOneWidget);
  });

  testWidgets('Un id inexistente muestra Tarea no encontrada', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    final context = tester.element(find.byType(TaskCard).first);
    GoRouter.of(context).go('/task/999');
    await tester.pumpAndSettle();

    expect(find.text('Tarea no encontrada'), findsOneWidget);
    await tester.tap(find.text('Volver al listado'));
    await tester.pumpAndSettle();
    expect(find.byType(TaskCard), findsWidgets);
  });
}
