import 'enums.dart';
import 'equipo.dart';

class Mantenimiento {
  const Mantenimiento({
    required this.id,
    required this.equipo,
    required this.tipo,
    required this.descripcion,
    required this.estado,
    required this.fechaInicio,
    this.costo,
    this.fechaCierre,
  });

  final int id;
  final Equipo equipo;
  final TipoMantenimiento tipo;
  final String descripcion;
  final EstadoMantenimiento estado;
  final double? costo;
  final DateTime fechaInicio;
  final DateTime? fechaCierre;
}
