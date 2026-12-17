import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/features/tasks/domain/task_validators.dart';

void main() {
  group('TaskValidators.title', () {
    test('es obligatorio, aunque solo tenga espacios', () {
      expect(TaskValidators.title(null), 'El título es obligatorio');
      expect(TaskValidators.title('   '), 'El título es obligatorio');
    });

    test('exige entre 3 y 80 caracteres sin contar espacios extremos', () {
      expect(TaskValidators.title(' ab '), 'Mínimo 3 caracteres');
      expect(TaskValidators.title('a' * 81), 'Máximo 80 caracteres');
      expect(TaskValidators.title(' abc '), isNull);
      expect(TaskValidators.title('a' * 80), isNull);
    });
  });

  test('la descripción es opcional y admite hasta 200 caracteres', () {
    expect(TaskValidators.description(null), isNull);
    expect(TaskValidators.description(''), isNull);
    expect(TaskValidators.description('a' * 200), isNull);
    expect(TaskValidators.description('a' * 201), 'Máximo 200 caracteres');
  });

  test('la prioridad es obligatoria', () {
    expect(TaskValidators.priority(null), 'Elige una prioridad');
    expect(TaskValidators.priority('Alta'), isNull);
  });
}
