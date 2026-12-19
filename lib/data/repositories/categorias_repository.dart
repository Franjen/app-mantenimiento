import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/api_errors.dart';
import '../mock/demo_settings.dart';
import '../mock/mock_data.dart';
import '../models/categoria.dart';
import 'simulated_network.dart';

/// Contrato: qué se puede hacer con las categorías. De dónde vienen los
/// datos (API o datos falsos) no le importa a quien lo usa.
abstract class CategoriasRepository {
  Future<List<Categoria>> listar();
  Future<Categoria> crear({required String nombre, String? descripcion});
  Future<Categoria> actualizar(
    int id, {
    required String nombre,
    String? descripcion,
  });
  Future<void> eliminar(int id);
}

/// Implementación real: habla con la API de Mantenimiento usando Dio.
/// Dio vive SOLO en los repositorios, nunca en los providers ni en las pantallas.
class ApiCategoriasRepository implements CategoriasRepository {
  ApiCategoriasRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<Categoria>> listar() => llamarApi(() async {
    // GET /categorias devuelve un arreglo simple (no { data, meta }).
    final r = await _dio.get<List<dynamic>>('/categorias');
    return [
      for (final j in r.data!) Categoria.fromJson(j as Map<String, dynamic>),
    ];
  });

  @override
  Future<Categoria> crear({required String nombre, String? descripcion}) =>
      llamarApi(() async {
        final r = await _dio.post<Map<String, dynamic>>(
          '/categorias',
          data: _cuerpo(nombre, descripcion),
        );
        return Categoria.fromJson(r.data!);
      });

  @override
  Future<Categoria> actualizar(
    int id, {
    required String nombre,
    String? descripcion,
  }) => llamarApi(() async {
    final r = await _dio.patch<Map<String, dynamic>>(
      '/categorias/$id',
      data: _cuerpo(nombre, descripcion),
    );
    return Categoria.fromJson(r.data!);
  });

  @override
  Future<void> eliminar(int id) =>
      llamarApi(() => _dio.delete<dynamic>('/categorias/$id'));

  /// El cuerpo JSON que espera la API (`CreateCategoriaDto`).
  Map<String, dynamic> _cuerpo(String nombre, String? descripcion) => {
    'nombre': nombre.trim(),
    'descripcion': (descripcion ?? '').trim(),
  };
}

/// Implementación con datos falsos: sirve sin API ni internet y en las pruebas.
class MockCategoriasRepository implements CategoriasRepository {
  MockCategoriasRepository(this._demo);

  final DemoSettings _demo;
  final List<Categoria> _datos = [...categoriasMock];
  int _siguienteId = 100;

  @override
  Future<List<Categoria>> listar() => simularRed(_demo, () => List.of(_datos));

  @override
  Future<Categoria> crear({required String nombre, String? descripcion}) =>
      simularRed(_demo, () {
        final c = Categoria(
          id: _siguienteId++,
          nombre: nombre.trim(),
          descripcion: descripcion?.trim(),
        );
        _datos.add(c);
        return c;
      });

  @override
  Future<Categoria> actualizar(
    int id, {
    required String nombre,
    String? descripcion,
  }) => simularRed(_demo, () {
    final i = _datos.indexWhere((c) => c.id == id);
    if (i < 0) {
      throw const AppException('Registro no encontrado', statusCode: 404);
    }
    return _datos[i] = Categoria(
      id: id,
      nombre: nombre.trim(),
      descripcion: descripcion?.trim(),
    );
  });

  @override
  Future<void> eliminar(int id) => simularRed(_demo, () {
    // Igual que la API: no se borra una categoría que tiene equipos (409).
    if (equiposMock.any((e) => e.categoria.id == id)) {
      throw const AppException(
        'Operación no permitida: hay registros relacionados o la '
        'referencia no existe',
        statusCode: 409,
      );
    }
    _datos.removeWhere((c) => c.id == id);
  });
}
