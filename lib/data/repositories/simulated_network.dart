import '../../core/errors/app_exception.dart';
import '../mock/demo_settings.dart';

/// Imita una llamada a la red: tarda un poco y puede fallar.
/// Se va quitando: Categorías ya usa Dio (clase 5); desaparece cuando
/// Equipos (clase 6) y Mantenimientos (clase 8) también lo hagan.
Future<T> simularRed<T>(
  DemoSettings demo,
  T Function() datos, {
  Duration latencia = const Duration(milliseconds: 600),
}) async {
  await Future<void>.delayed(latencia);
  if (demo.simularError) {
    throw const AppException('No pudimos conectar con el servidor.');
  }
  return datos();
}
