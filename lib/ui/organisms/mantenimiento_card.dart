import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/equipo.dart';
import '../../data/models/mantenimiento.dart';
import '../atoms/status_badge.dart';

/// Organismo "Tarjeta de mantenimiento" de Figma.
class MantenimientoCard extends StatelessWidget {
  const MantenimientoCard({
    super.key,
    required this.mantenimiento,
    this.onTap,
    this.equipoActual,
  });

  final Mantenimiento mantenimiento;
  final Equipo? equipoActual;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final m = mantenimiento;
    final equipo = equipoActual ?? m.equipo;
    return Card.filled(
      margin: EdgeInsets.zero,
      color: cs.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.sm,
            children: [
              Row(
                spacing: Spacing.sm,
                children: [
                  StatusBadge.tipo(m.tipo),
                  StatusBadge.estadoMantenimiento(m.estado),
                ],
              ),
              Text(
                '${equipo.nombre} · ${equipo.codigo}',
                style: theme.textTheme.titleMedium,
              ),
              Text(
                m.descripcion,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Inicio · ${formatFecha(m.fechaInicio)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    formatMoneda(m.costo),
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
