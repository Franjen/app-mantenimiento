import 'categoria.dart';
import 'enums.dart';

class Equipo {
  const Equipo({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.estado,
    required this.categoria,
    this.marca,
    this.ubicacion,
  });

  final int id;
  final String codigo;
  final String nombre;
  final String? marca;
  final String? ubicacion;
  final EstadoEquipo estado;
  final Categoria categoria;
}
