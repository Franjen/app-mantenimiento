import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/equipo.dart';
import '../atoms/status_badge.dart';

/// Organismo "Tarjeta de equipo" de Figma.
class EquipoCard extends StatelessWidget {
  const EquipoCard({super.key, required this.equipo, this.onTap});

  final Equipo equipo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card.filled(
      margin: EdgeInsets.zero,
      color: cs.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Row(
            spacing: Spacing.md,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Spacing.xs,
                  children: [
                    Text(
                      equipo.codigo,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(equipo.nombre, style: theme.textTheme.titleMedium),
                    Row(
                      spacing: Spacing.sm,
                      children: [
                        StatusBadge.equipo(equipo.estado),
                        Flexible(
                          child: Text(
                            equipo.categoria.nombre,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
