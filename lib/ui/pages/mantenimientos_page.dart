import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/enums.dart';
import '../../state/equipos_provider.dart';
import '../organisms/estado_view.dart';
import '../organisms/mantenimiento_card.dart';
import '../templates/lista_template.dart';

class MantenimientosPage extends StatefulWidget {
  const MantenimientosPage({super.key});

  @override
  State<MantenimientosPage> createState() => _MantenimientosPageState();
}

class _MantenimientosPageState extends State<MantenimientosPage> {
  EstadoMantenimiento _estado = EstadoMantenimiento.abierto;

  @override
  Widget build(BuildContext context) {
    final catalogo = context.watch<EquiposProvider>();
    final lista = mantenimientosMock.where((m) => m.estado == _estado).toList();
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
          selected: {_estado},
          onSelectionChanged: (s) => setState(() => _estado = s.first),
        ),
      ),
      body: lista.isEmpty
          ? const EstadoView.vacio(
              title: 'Sin mantenimientos',
              message: 'No hay mantenimientos en este estado.',
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
              itemCount: lista.length,
              separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
              itemBuilder: (context, i) => MantenimientoCard(
                mantenimiento: lista[i],
                equipoActual: catalogo.porId(lista[i].equipo.id),
              ),
            ),
    );
  }
}
