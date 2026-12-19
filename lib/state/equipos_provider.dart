import 'package:flutter/foundation.dart';

import '../data/models/categoria.dart';
import '../data/models/enums.dart';
import '../data/models/equipo.dart';

/// Catálogo en memoria. Solo se notifica cuando se acepta la operación.
class EquiposProvider extends ChangeNotifier {
  EquiposProvider(Iterable<Equipo> iniciales)
    : _equipos = List.unmodifiable(iniciales);

  List<Equipo> _equipos;
  List<Equipo> get equipos => _equipos;

  Equipo? porId(int? id) => _equipos.where((e) => e.id == id).firstOrNull;

  /// Devuelve un mensaje si no se puede guardar, o null en caso de éxito.
  String? guardar({
    int? id,
    required String codigo,
    required String nombre,
    required Categoria categoria,
    String marca = '',
    String ubicacion = '',
  }) {
    final actual = porId(id);
    if (id != null && actual == null) return 'Equipo no encontrado';
    final clave = codigo.trim().toUpperCase();
    if (clave.isEmpty || nombre.trim().isEmpty) {
      return 'Completa el código y el nombre';
    }
    if (_equipos.any((e) => e.id != id && e.codigo.toUpperCase() == clave)) {
      return 'Ya existe un equipo con ese código';
    }
    final equipo = Equipo(
      id: id ?? _equipos.fold<int>(0, (max, e) => e.id > max ? e.id : max) + 1,
      codigo: codigo.trim(),
      nombre: nombre.trim(),
      categoria: categoria,
      estado: actual?.estado ?? EstadoEquipo.operativo,
      marca: marca.trim().isEmpty ? null : marca.trim(),
      ubicacion: ubicacion.trim().isEmpty ? null : ubicacion.trim(),
    );
    _equipos = List.unmodifiable([
      if (actual == null) equipo,
      for (final e in _equipos) e.id == id ? equipo : e,
    ]);
    notifyListeners();
    return null;
  }
}

/// Conteos derivados, sin duplicar la lista ni mantener contadores manuales.
class ResumenCategorias {
  ResumenCategorias(Iterable<Equipo> equipos) {
    for (final e in equipos) {
      final id = e.categoria.id;
      _totales[id] = cantidad(id) + 1;
    }
  }
  final _totales = <int, int>{};
  int cantidad(int id) => _totales[id] ?? 0;
}
