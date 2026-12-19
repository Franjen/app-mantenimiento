import '../data/models/enums.dart';
import '../data/models/mantenimiento.dart';
import '../data/repositories/mantenimientos_repository.dart';
import 'carga_notifier.dart';

class MantenimientosProvider extends CargaNotifier<Mantenimiento> {
  MantenimientosProvider(this._repo);

  final MantenimientosRepository _repo;
  EstadoMantenimiento _filtroEstado = EstadoMantenimiento.abierto;

  EstadoMantenimiento get filtroEstado => _filtroEstado;

  List<Mantenimiento> get filtrados =>
      items.where((m) => m.estado == _filtroEstado).toList();

  List<Mantenimiento> delEquipo(int equipoId) =>
      items.where((m) => m.equipo.id == equipoId).toList();

  void filtrarPorEstado(EstadoMantenimiento estado) {
    _filtroEstado = estado;
    notifyListeners();
  }

  @override
  Future<List<Mantenimiento>> obtener() => _repo.listar();
}
