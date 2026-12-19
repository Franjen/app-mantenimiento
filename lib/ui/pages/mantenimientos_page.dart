import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/enums.dart';
import '../../state/mantenimientos_provider.dart';
import '../organisms/carga_view.dart';
import '../organisms/estado_view.dart';
import '../organisms/mantenimiento_card.dart';
import '../templates/lista_template.dart';

class MantenimientosPage extends StatelessWidget {
  const MantenimientosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mantenimientos = context.watch<MantenimientosProvider>();
    final lista = mantenimientos.filtrados;

    return ListaTemplate(
      title: 'Mantenimientos',
      top: SizedBox(
        width: double.infinity,
        child: SegmentedButton<EstadoMantenimiento>(
          segments: const [
            ButtonSegment(
              value: EstadoMantenimiento.abierto,
              label: Text('Abiertos'),
            ),
            ButtonSegment(
              value: EstadoMantenimiento.cerrado,
              label: Text('Cerrados'),
            ),
          ],
          selected: {mantenimientos.filtroEstado},
          onSelectionChanged: (s) => mantenimientos.filtrarPorEstado(s.first),
        ),
      ),
      body: CargaView(
        estado: mantenimientos.estadoCarga,
        error: mantenimientos.error,
        onReintentar: mantenimientos.cargar,
        datos: () => lista.isEmpty
            ? const EstadoView.vacio(
                title: 'Sin mantenimientos',
                message: 'No hay mantenimientos en este estado.',
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                itemCount: lista.length,
                separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
                itemBuilder: (context, i) =>
                    MantenimientoCard(mantenimiento: lista[i]),
              ),
      ),
    );
  }
}
