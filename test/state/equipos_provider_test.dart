import 'package:app_mantenimiento/core/errors/app_exception.dart';
import 'package:app_mantenimiento/data/mock/mock_data.dart';
import 'package:app_mantenimiento/data/models/enums.dart';
import 'package:app_mantenimiento/data/models/equipo.dart';
import 'package:app_mantenimiento/data/repositories/equipos_repository.dart';
import 'package:app_mantenimiento/state/carga_notifier.dart';
import 'package:app_mantenimiento/state/equipos_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repositorio falso para probar el provider sin red ni esperas.
class _RepoFalso implements EquiposRepository {
  bool falla = false;

  @override
  Future<List<Equipo>> listar() async {
    if (falla) throw const AppException('Sin conexión');
    return equiposMock;
  }
}

void main() {
  late _RepoFalso repo;
  late EquiposProvider provider;

  setUp(() {
    repo = _RepoFalso();
    provider = EquiposProvider(repo);
  });

  test('empieza cargando y pasa a datos', () async {
    final estados = <EstadoCarga>[];
    provider.addListener(() => estados.add(provider.estadoCarga));

    expect(provider.estadoCarga, EstadoCarga.cargando);
    await provider.cargar();

    expect(estados, [EstadoCarga.cargando, EstadoCarga.datos]);
    expect(provider.items, hasLength(8));
    expect(provider.error, isNull);
  });

  test('si el repositorio falla queda en error y se recupera al reintentar',
      () async {
    repo.falla = true;
    await provider.cargar();
    expect(provider.estadoCarga, EstadoCarga.error);
    expect(provider.error, 'Sin conexión');

    repo.falla = false;
    await provider.cargar();
    expect(provider.estadoCarga, EstadoCarga.datos);
    expect(provider.error, isNull);
  });

  test('buscar y filtrar por estado combinan sus criterios', () async {
    await provider.cargar();

    provider.buscar('compresor');
    expect(provider.filtrados, hasLength(1));

    provider.buscar('');
    provider.filtrarPorEstado(EstadoEquipo.enMantenimiento);
    expect(provider.filtrados, hasLength(3));

    provider.buscar('taladro');
    expect(provider.filtrados.single.codigo, 'EQ-0005');

    provider.buscar('compresor');
    expect(provider.filtrados, isEmpty);
  });

  test('porId devuelve el equipo o null', () async {
    await provider.cargar();
    expect(provider.porId(2)?.nombre, 'Generador eléctrico');
    expect(provider.porId(999), isNull);
  });

  test('no notifica si se destruye mientras carga', () async {
    final carga = provider.cargar();
    provider.dispose();
    await expectLater(carga, completes);
  });
}
