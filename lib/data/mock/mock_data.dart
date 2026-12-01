// Datos falsos para el prototipo (clases 1 a 3). En la clase 4 los
// reemplaza un repositorio con Provider y en la 5 la API real vía Dio.
import '../models/categoria.dart';
import '../models/enums.dart';
import '../models/equipo.dart';
import '../models/mantenimiento.dart';

const _neumatica = Categoria(
  id: 1,
  nombre: 'Neumática',
  descripcion: 'Compresores y herramientas de aire',
);
const _electrica = Categoria(
  id: 2,
  nombre: 'Eléctrica',
  descripcion: 'Generadores y tableros',
);
const _hidraulica = Categoria(
  id: 3,
  nombre: 'Hidráulica',
  descripcion: 'Prensas y bombas',
);
const _climatizacion = Categoria(
  id: 4,
  nombre: 'Climatización',
  descripcion: 'Aire acondicionado y chillers',
);

const categoriasMock = [_neumatica, _electrica, _hidraulica, _climatizacion];

const equiposMock = [
  Equipo(
    id: 1,
    codigo: 'EQ-0001',
    nombre: 'Compresor industrial',
    marca: 'Atlas Copco',
    ubicacion: 'Planta 1',
    estado: EstadoEquipo.operativo,
    categoria: _neumatica,
  ),
  Equipo(
    id: 2,
    codigo: 'EQ-0002',
    nombre: 'Generador eléctrico',
    marca: 'Cummins',
    ubicacion: 'Bodega norte',
    estado: EstadoEquipo.enMantenimiento,
    categoria: _electrica,
  ),
  Equipo(
    id: 3,
    codigo: 'EQ-0003',
    nombre: 'Prensa hidráulica',
    marca: 'Enerpac',
    ubicacion: 'Taller',
    estado: EstadoEquipo.operativo,
    categoria: _hidraulica,
  ),
  Equipo(
    id: 4,
    codigo: 'EQ-0004',
    nombre: 'Aire acondicionado split',
    marca: 'Carrier',
    ubicacion: 'Oficinas',
    estado: EstadoEquipo.operativo,
    categoria: _climatizacion,
  ),
  Equipo(
    id: 5,
    codigo: 'EQ-0005',
    nombre: 'Taladro neumático',
    marca: 'Ingersoll Rand',
    ubicacion: 'Taller',
    estado: EstadoEquipo.enMantenimiento,
    categoria: _neumatica,
  ),
  Equipo(
    id: 6,
    codigo: 'EQ-0006',
    nombre: 'Tablero de distribución',
    marca: 'Siemens',
    ubicacion: 'Planta 2',
    estado: EstadoEquipo.operativo,
    categoria: _electrica,
  ),
  Equipo(
    id: 7,
    codigo: 'EQ-0007',
    nombre: 'Bomba hidráulica',
    marca: 'Parker',
    ubicacion: 'Planta 1',
    estado: EstadoEquipo.operativo,
    categoria: _hidraulica,
  ),
  Equipo(
    id: 8,
    codigo: 'EQ-0008',
    nombre: 'Chiller',
    marca: 'Trane',
    ubicacion: 'Azotea',
    estado: EstadoEquipo.enMantenimiento,
    categoria: _climatizacion,
  ),
];

final mantenimientosMock = [
  Mantenimiento(
    id: 1,
    equipo: equiposMock[1],
    tipo: TipoMantenimiento.correctivo,
    descripcion:
        'Falla en el arranque; cambio de batería y revisión del alternador.',
    estado: EstadoMantenimiento.abierto,
    fechaInicio: DateTime(2026, 11, 3),
  ),
  Mantenimiento(
    id: 2,
    equipo: equiposMock[4],
    tipo: TipoMantenimiento.preventivo,
    descripcion: 'Lubricación y revisión de mangueras.',
    estado: EstadoMantenimiento.abierto,
    fechaInicio: DateTime(2026, 11, 5),
  ),
  Mantenimiento(
    id: 3,
    equipo: equiposMock[7],
    tipo: TipoMantenimiento.correctivo,
    descripcion: 'Fuga de refrigerante; recarga y sellado.',
    estado: EstadoMantenimiento.abierto,
    costo: 380,
    fechaInicio: DateTime(2026, 11, 4),
  ),
  Mantenimiento(
    id: 4,
    equipo: equiposMock[0],
    tipo: TipoMantenimiento.preventivo,
    descripcion: 'Cambio de filtros y revisión de presión.',
    estado: EstadoMantenimiento.cerrado,
    costo: 120,
    fechaInicio: DateTime(2026, 10, 20),
    fechaCierre: DateTime(2026, 10, 21),
  ),
  Mantenimiento(
    id: 5,
    equipo: equiposMock[2],
    tipo: TipoMantenimiento.preventivo,
    descripcion: 'Inspección de sellos y cambio de aceite.',
    estado: EstadoMantenimiento.cerrado,
    costo: 90,
    fechaInicio: DateTime(2026, 10, 10),
    fechaCierre: DateTime(2026, 10, 10),
  ),
];

Equipo? equipoPorId(int? id) {
  for (final e in equiposMock) {
    if (e.id == id) return e;
  }
  return null;
}

List<Mantenimiento> mantenimientosDe(int equipoId) =>
    mantenimientosMock.where((m) => m.equipo.id == equipoId).toList();
