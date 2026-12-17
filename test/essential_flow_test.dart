import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/view/task_card.dart';

import 'support/test_app.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  usePhoneSize();

  setUpAll(() {
    registerFallbackValue(const Task(id: 0, title: 'fallback'));
  });

  testWidgets('flujo esencial: ver, completar, crear y eliminar', (
    tester,
  ) async {
    final repository = MockTaskRepository();
    when(() => repository.getTasks()).thenAnswer(
      (_) async => const [
        Task(id: 1, title: 'Leer el capítulo 3', priority: 'Alta'),
        Task(id: 2, title: 'Hacer el resumen'),
      ],
    );
    when(() => repository.updateTask(any())).thenAnswer((_) async {});
    when(() => repository.deleteTask(any())).thenAnswer((_) async {});
    when(() => repository.createTask(any())).thenAnswer(
      (call) async =>
          (call.positionalArguments.first as Task).copyWith(id: 201),
    );

    await tester.pumpWidget(buildTestApp(repository: repository));
    await tester.pumpAndSettle();

    // 1. Ver la lista cargada.
    expect(find.byType(TaskCard), findsNWidgets(2));
    expect(find.text('2'), findsOneWidget);

    // 2. Abrir el detalle y completar la tarea.
    await tester.tap(find.text('Leer el capítulo 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar como completada'));
    await tester.pumpAndSettle();
    expect(find.text('Estado: completada'), findsOneWidget);
    await tester.tap(find.text('Volver al listado'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    // 3. Crear una tarea nueva.
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Repasar notas');
    await tester.tap(find.text('Prioridad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Media').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Repasar notas'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    // 4. Eliminar la tarea creada.
    await tester.tap(find.text('Repasar notas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Repasar notas'), findsNothing);
    expect(find.byType(TaskCard), findsNWidgets(2));
    verify(() => repository.updateTask(any())).called(1);
    verify(() => repository.createTask(any())).called(1);
    verify(() => repository.deleteTask(201)).called(1);
  });
}
