import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/main.dart';

void main() {
  // Tamaño de teléfono para que los botones queden visibles en la prueba.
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

  testWidgets('La bienvenida muestra app, curso, estudiante y contador', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());

    expect(find.text('TaskFlow'), findsWidgets);
    expect(find.text('Quinto "B"'), findsOneWidget);
    expect(find.text('Creador: Raúl Cedeño Mendoza'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('tareas pendientes'), findsOneWidget);
  });

  testWidgets('Agregar y completar cambian los contadores', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());

    await tester.tap(find.text('Agregar tarea'));
    await tester.pump();
    expect(find.text('6'), findsOneWidget);

    await tester.tap(find.text('Completar'));
    await tester.pump();
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Completadas: 1'), findsOneWidget);
  });

  testWidgets('Completar se deshabilita al llegar a cero pendientes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Completar'));
      await tester.pump();
    }

    expect(find.text('0'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Completar'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(button.onPressed, isNull);
  });
}
