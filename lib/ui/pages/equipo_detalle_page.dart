import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../state/carga_notifier.dart';
import '../../state/equipos_provider.dart';
import '../../state/mantenimientos_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/status_badge.dart';
import '../molecules/app_snack_bar.dart';
import '../organisms/estado_view.dart';
import '../organisms/mantenimiento_card.dart';

class EquipoDetallePage extends StatelessWidget {
  const EquipoDetallePage({super.key, required this.id});

  final int? id;

  @override
  Widget build(BuildContext context) {
    final equipos = context.watch<EquiposProvider>();
    final mantenimientos = context.watch<MantenimientosProvider>();

    if (equipos.estadoCarga == EstadoCarga.cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle del equipo')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final equipo = equipos.porId(id);
    if (equipo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle del equipo')),
        body: equipos.estadoCarga == EstadoCarga.error
            ? EstadoView.error(message: equipos.error!, onAction: equipos.cargar)
            : const EstadoView(
                icon: Icons.search_off,
                title: 'Equipo no encontrado',
                message: 'Puede que haya sido eliminado.',
              ),
      );
    }

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final delEquipo = mantenimientos.delEquipo(equipo.id);

    Widget dato(String etiqueta, String? valor) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                etiqueta,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            Expanded(child: Text(valor ?? '—', style: theme.textTheme.bodyLarge)),
          ],
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del equipo'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/equipos/${equipo.id}/editar'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Text(
            equipo.codigo,
            style: theme.textTheme.labelLarge
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: Spacing.xs),
          Text(equipo.nombre, style: theme.textTheme.headlineSmall),
          const SizedBox(height: Spacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge.equipo(equipo.estado),
          ),
          const SizedBox(height: Spacing.xl),
          Column(
            spacing: Spacing.md,
            children: [
              dato('Categoría', equipo.categoria.nombre),
              dato('Marca', equipo.marca),
              dato('Ubicación', equipo.ubicacion),
            ],
          ),
          const SizedBox(height: Spacing.xl),
          Text('Mantenimientos', style: theme.textTheme.titleLarge),
          const SizedBox(height: Spacing.md),
          if (delEquipo.isEmpty)
            Text(
              'Este equipo aún no tiene mantenimientos.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            )
          else
            Column(
              spacing: Spacing.sm,
              children: [
                for (final m in delEquipo) MantenimientoCard(mantenimiento: m),
              ],
            ),
          const SizedBox(height: Spacing.xl),
          AppButton(
            label: 'Abrir mantenimiento',
            icon: Icons.build,
            style: AppButtonStyle.tonal,
            onPressed: () => showAppSnackBar(
              context,
              'Mantenimiento abierto (demo)',
              actionLabel: 'Deshacer',
            ),
          ),
        ],
      ),
    );
  }
}
