import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/spacing.dart';
import '../../state/equipos_provider.dart';

import '../../data/models/enums.dart';
import '../molecules/filter_chips_row.dart';
import '../molecules/search_field.dart';
import '../organisms/equipo_card.dart';
import '../organisms/estado_view.dart';
import '../templates/lista_template.dart';

class EquiposPage extends StatefulWidget {
  const EquiposPage({super.key});

  @override
  State<EquiposPage> createState() => _EquiposPageState();
}

class _EquiposPageState extends State<EquiposPage> {
  String _query = '';
  EstadoEquipo? _estado; // null = Todos

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final equipos = context.watch<EquiposProvider>().equipos.where((e) {
      final coincideEstado = _estado == null || e.estado == _estado;
      final coincideTexto =
          q.isEmpty ||
          e.nombre.toLowerCase().contains(q) ||
          e.codigo.toLowerCase().contains(q);
      return coincideEstado && coincideTexto;
    }).toList();

    return ListaTemplate(
      title: 'Equipos',
      top: Column(
        spacing: Spacing.md,
        children: [
          SearchField(
            hint: 'Buscar equipo',
            onChanged: (v) => setState(() => _query = v),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChipsRow<EstadoEquipo?>(
              options: const {
                null: 'Todos',
                EstadoEquipo.operativo: 'Operativos',
                EstadoEquipo.enMantenimiento: 'En mantenimiento',
              },
              selected: _estado,
              onSelected: (v) => setState(() => _estado = v),
            ),
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: () => context.push('/equipos/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: equipos.isEmpty
          ? const EstadoView.vacio(
              title: 'Sin equipos',
              message: 'Ningún equipo coincide con la búsqueda o el filtro.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, 88),
              itemCount: equipos.length,
              separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
              itemBuilder: (context, i) => EquipoCard(
                equipo: equipos[i],
                onTap: () => context.push('/equipos/${equipos[i].id}'),
              ),
            ),
    );
  }
}
