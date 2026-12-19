import '../mock/demo_settings.dart';
import '../mock/mock_data.dart';
import '../models/equipo.dart';
import 'simulated_network.dart';

/// Contrato: de dónde vienen los equipos no le importa a quien los pide.
abstract class EquiposRepository {
  Future<List<Equipo>> listar();
}

class MockEquiposRepository implements EquiposRepository {
  MockEquiposRepository(this._demo);

  final DemoSettings _demo;

  @override
  Future<List<Equipo>> listar() => simularRed(_demo, () => equiposMock);
}
