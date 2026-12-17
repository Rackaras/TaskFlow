import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/features/tasks/domain/task.dart';

import 'support/fake_task_repository.dart';
import 'support/test_app.dart';

void main() {
  usePhoneSize();

  Future<void> openForm(WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(
        repository: FakeTaskRepository(
          tasks: const [Task(id: 10, title: 'Existente')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();
  }

  testWidgets('muestra errores de validación sin guardar', (tester) async {
    await openForm(tester);

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('El título es obligatorio'), findsOneWidget);
    expect(find.text('Elige una prioridad'), findsOneWidget);
    expect(find.byType(Form), findsOneWidget);
  });

  testWidgets('rechaza títulos demasiado cortos', (tester) async {
    await openForm(tester);

    await tester.enterText(find.byType(TextFormField).first, 'ab');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Mínimo 3 caracteres'), findsOneWidget);
  });

  testWidgets('con datos válidos vuelve al listado con la tarea arriba', (
    tester,
  ) async {
    await openForm(tester);

    await tester.enterText(
      find.byType(TextFormField).first,
      '  Estudiar formularios  ',
    );
    await tester.tap(find.text('Prioridad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alta').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.byType(Form), findsNothing);
    expect(find.text('Tarea creada'), findsOneWidget);
    expect(find.text('Estudiar formularios'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('Cancelar vuelve sin crear la tarea', (tester) async {
    await openForm(tester);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.byType(Form), findsNothing);
    expect(find.text('Tarea creada'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
