/// Tipos de fallo que la interfaz trata de forma distinta.
enum TaskFailureKind { network, timeout, server, validation }

/// Error comprensible para el usuario, traducido desde los detalles técnicos.
class TaskFailure implements Exception {
  const TaskFailure(this.message, this.kind);

  final String message;
  final TaskFailureKind kind;

  /// Reintentar tiene sentido si el problema puede pasar solo; no si la API
  /// rechazó los datos.
  bool get canRetry => kind != TaskFailureKind.validation;

  @override
  String toString() => 'TaskFailure(${kind.name}): $message';
}
