/// Error que la app sabe explicar al usuario. En la clase 5 Dio traduce
/// los códigos HTTP (400, 404, 409...) a esta misma clase.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
