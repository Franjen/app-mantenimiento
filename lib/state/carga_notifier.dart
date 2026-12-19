import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

enum EstadoCarga { cargando, datos, error }

/// Base de los providers que cargan una lista. Resuelve una sola vez el
/// patrón cargando → datos / error que se repite en cada pantalla.
abstract class CargaNotifier<T> extends ChangeNotifier {
  EstadoCarga _estadoCarga = EstadoCarga.cargando;
  List<T> _items = const [];
  String? _error;
  bool _disposed = false;

  EstadoCarga get estadoCarga => _estadoCarga;
  List<T> get items => _items;
  String? get error => _error;

  /// Cada provider dice de dónde salen sus datos.
  Future<List<T>> obtener();

  /// Pide los datos. Con [silencioso] la lista actual sigue a la vista (no
  /// vuelven los skeletons): se usa para refrescar después de crear, editar
  /// o eliminar.
  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) {
      _estadoCarga = EstadoCarga.cargando;
      _error = null;
      notifyListeners();
    }
    try {
      _items = await obtener();
      _error = null;
      _estadoCarga = EstadoCarga.datos;
    } on AppException catch (e) {
      _error = e.message;
      _estadoCarga = EstadoCarga.error;
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
      _estadoCarga = EstadoCarga.error;
    }
    // Si la pantalla se cerró mientras esperábamos, no avisamos a nadie.
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
