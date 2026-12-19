import '../mock/demo_settings.dart';
import '../mock/mock_data.dart';
import '../models/mantenimiento.dart';
import 'simulated_network.dart';

abstract class MantenimientosRepository {
  Future<List<Mantenimiento>> listar();
}

class MockMantenimientosRepository implements MantenimientosRepository {
  MockMantenimientosRepository(this._demo);

  final DemoSettings _demo;

  @override
  Future<List<Mantenimiento>> listar() =>
      simularRed(_demo, () => mantenimientosMock);
}
