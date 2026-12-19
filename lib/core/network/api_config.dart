/// Datos de conexión con la API. Se pasan al ejecutar la app, no se escriben
/// en el código (así no hay URLs ni claves dentro del repositorio):
///
///   flutter run -d windows \
///     --dart-define=API_BASE_URL=https://tu-api.onrender.com \
///     --dart-define=API_TOKEN=eyJhbGci...
///
/// En el emulador de Android `localhost` es el propio emulador: la API de tu
/// computador se ve como `http://10.0.2.2:3000`.
abstract final class ApiConfig {
  /// Dirección de la API. Vacía = no hay API: se usan los datos falsos.
  static const baseUrl = String.fromEnvironment('API_BASE_URL');

  /// Token de desarrollo (temporal). En la clase 7 el token sale del login.
  static const token = String.fromEnvironment('API_TOKEN');

  /// `true` si se indicó una dirección de API.
  static bool get usarApi => baseUrl.isNotEmpty;
}
