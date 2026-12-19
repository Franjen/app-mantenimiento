import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/enums.dart';
import '../../state/equipos_provider.dart';
import '../molecules/filter_chips_row.dart';
import '../molecules/search_field.dart';
import '../organisms/carga_view.dart';
import '../organisms/equipo_card.dart';
import '../organisms/estado_view.dart';
import '../templates/lista_template.dart';

/// Ya no guarda estado propio: la búsqueda, el filtro y los datos viven
/// en EquiposProvider. `watch` reconstruye la pantalla cuando cambian;
/// `read` solo llama a un método sin suscribirse.
class EquiposPage extends StatelessWidget {
  const EquiposPage({super.key});

  @override
  Widget build(BuildContext context) {
    final equipos = context.watch<EquiposProvider>();
    final lista = equipos.filtrados;

    return ListaTemplate(
      title: 'Equipos',
      top: Column(
        spacing: Spacing.md,
        children: [
          SearchField(hint: 'Buscar equipo', onChanged: equipos.buscar),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChipsRow<EstadoEquipo?>(
              options: const {
                null: 'Todos',
                EstadoEquipo.operativo: 'Operativos',
                EstadoEquipo.enMantenimiento: 'En mantenimiento',
              },
              selected: equipos.filtroEstado,
              onSelected: equipos.filtrarPorEstado,
            ),
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        // Cada botón flotante necesita su propio heroTag: las pestañas viven
        // a la vez y dos botones con la etiqueta por defecto chocan.
        heroTag: 'fab-equipos',
        onPressed: () => context.push('/equipos/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: CargaView(
        estado: equipos.estadoCarga,
        error: equipos.error,
        onReintentar: equipos.cargar,
        datos: () => lista.isEmpty
            ? const EstadoView.vacio(
                title: 'Sin equipos',
                message: 'Ningún equipo coincide con la búsqueda o el filtro.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  0,
                  Spacing.lg,
                  88,
                ),
                itemCount: lista.length,
                separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
                itemBuilder: (context, i) => EquipoCard(
                  equipo: lista[i],
                  onTap: () => context.push('/equipos/${lista[i].id}'),
                ),
              ),
      ),
    );
  }
}
