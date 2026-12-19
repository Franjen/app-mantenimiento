/// Error que la app sabe explicar al usuario. Dio traduce los errores de red
/// y los códigos HTTP (400, 404, 409...) a esta misma clase (ver `api_errors.dart`).
class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  /// Texto para mostrar al usuario.
  final String message;

  /// Código HTTP, si el error vino de la API (null en errores de red).
  final int? statusCode;

  @override
  String toString() => message;
}
