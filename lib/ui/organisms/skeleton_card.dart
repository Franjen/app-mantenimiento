import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';

/// Organismo "Skeleton": marcador de posición mientras carga una lista.
/// Es estático a propósito; la animación queda como mejora.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget barra(double ancho, double alto) => Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Radii.xs),
      ),
    );
    return Card.filled(
      margin: EdgeInsets.zero,
      color: cs.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.sm,
          children: [barra(72, 12), barra(200, 16), barra(120, 20)],
        ),
      ),
    );
  }
}
