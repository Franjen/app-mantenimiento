import '../data/models/categoria.dart';
import '../data/repositories/categorias_repository.dart';
import 'carga_notifier.dart';

class CategoriasProvider extends CargaNotifier<Categoria> {
  CategoriasProvider(this._repo);

  final CategoriasRepository _repo;

  @override
  Future<List<Categoria>> obtener() => _repo.listar();
}
