import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../state/carga_notifier.dart';
import 'estado_view.dart';
import 'skeleton_card.dart';

/// Organismo que decide qué mostrar según el estado de carga:
/// skeletons mientras carga, vista de error con reintento, o los datos.
class CargaView extends StatelessWidget {
  const CargaView({
    super.key,
    required this.estado,
    required this.onReintentar,
    required this.datos,
    this.error,
  });

  final EstadoCarga estado;
  final String? error;
  final VoidCallback onReintentar;
  final Widget Function() datos;

  @override
  Widget build(BuildContext context) {
    return switch (estado) {
      EstadoCarga.cargando => ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg, 0, Spacing.lg, Spacing.lg,
          ),
          itemCount: 5,
          separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
          itemBuilder: (_, _) => const SkeletonCard(),
        ),
      EstadoCarga.error => EstadoView.error(
          message: error ?? 'Revisa tu conexión e inténtalo de nuevo.',
          onAction: onReintentar,
        ),
      EstadoCarga.datos => datos(),
    };
  }
}
