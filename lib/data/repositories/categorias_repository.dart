import '../mock/demo_settings.dart';
import '../mock/mock_data.dart';
import '../models/categoria.dart';
import 'simulated_network.dart';

abstract class CategoriasRepository {
  Future<List<Categoria>> listar();
}

class MockCategoriasRepository implements CategoriasRepository {
  MockCategoriasRepository(this._demo);

  final DemoSettings _demo;

  @override
  Future<List<Categoria>> listar() => simularRed(_demo, () => categoriasMock);
}
