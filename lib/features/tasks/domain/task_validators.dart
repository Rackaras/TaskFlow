/// Reglas de validación del formulario de tareas.
///
/// Devuelven `null` si el valor es válido o el mensaje de error a mostrar.
abstract final class TaskValidators {
  static const int titleMin = 3;
  static const int titleMax = 80;
  static const int descriptionMax = 200;

  static String? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'El título es obligatorio';
    if (text.length < titleMin) return 'Mínimo $titleMin caracteres';
    if (text.length > titleMax) return 'Máximo $titleMax caracteres';
    return null;
  }

  static String? description(String? value) {
    if ((value?.trim().length ?? 0) > descriptionMax) {
      return 'Máximo $descriptionMax caracteres';
    }
    return null;
  }

  static String? priority(String? value) {
    return value == null ? 'Elige una prioridad' : null;
  }
}
