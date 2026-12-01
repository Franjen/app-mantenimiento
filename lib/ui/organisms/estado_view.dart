import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../atoms/app_button.dart';

/// Organismo "Vista de estado": lista vacía o error, con acción opcional.
class EstadoView extends StatelessWidget {
  const EstadoView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  const EstadoView.vacio({
    super.key,
    this.title = 'Sin resultados',
    this.message = 'No hay elementos que coincidan con tu búsqueda.',
    this.actionLabel,
    this.onAction,
  }) : icon = Icons.search_off;

  const EstadoView.error({
    super.key,
    this.title = 'No pudimos cargar los datos',
    this.message = 'Revisa tu conexión e inténtalo de nuevo.',
    this.actionLabel = 'Reintentar',
    this.onAction,
  }) : icon = Icons.error_outline;

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Spacing.sm,
          children: [
            Icon(icon, size: 48, color: cs.onSurfaceVariant),
            Text(title, style: theme.textTheme.titleLarge),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: Spacing.sm),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                style: AppButtonStyle.tonal,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
