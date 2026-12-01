import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/enums.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../atoms/status_badge.dart';
import '../molecules/app_snack_bar.dart';
import '../molecules/filter_chips_row.dart';
import '../molecules/search_field.dart';
import '../organisms/confirm_dialog.dart';
import '../organisms/equipo_card.dart';
import '../organisms/estado_view.dart';
import '../organisms/mantenimiento_card.dart';
import '../organisms/skeleton_card.dart';

/// Catálogo vivo de componentes, en el orden de Atomic Design.
/// Sirve para comparar la app con el archivo de Figma.
class GaleriaPage extends StatefulWidget {
  const GaleriaPage({super.key});

  @override
  State<GaleriaPage> createState() => _GaleriaPageState();
}

class _GaleriaPageState extends State<GaleriaPage> {
  EstadoEquipo? _filtro;

  Widget _seccion(String titulo, Widget hijo) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Spacing.md,
    children: [
      Text(titulo, style: Theme.of(context).textTheme.titleLarge),
      hijo,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final roles = <String, Color>{
      'primary': cs.primary,
      'primaryContainer': cs.primaryContainer,
      'secondaryContainer': cs.secondaryContainer,
      'tertiaryContainer': cs.tertiaryContainer,
      'error': cs.error,
      'errorContainer': cs.errorContainer,
      'surface': cs.surface,
      'surfaceContainerLow': cs.surfaceContainerLow,
      'surfaceContainerHighest': cs.surfaceContainerHighest,
      'outline': cs.outline,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Galería de diseño')),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.xxl,
            children: [
              _seccion(
                'Personalizar tema',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in const <String, Color>{
                      'Azul': Color(0xFF0B5FA5),
                      'Verde': Color(0xFF388E3C),
                      'Morado': Color(0xFF7952B3),
                      'Rojo': Color(0xFFC62828),
                      'Naranja': Color(0xFFEF6C00),
                      'Turquesa': Color(0xFF00897B),
                    }.entries)
                      ChoiceChip(
                        label: Text(item.key),
                        avatar: CircleAvatar(backgroundColor: item.value),
                        selected: AppTheme.selectedSeed.value == item.value,
                        onSelected: (_) =>
                            AppTheme.selectedSeed.value = item.value,
                      ),
                  ],
                ),
              ),
              _seccion(
                'Color',
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final r in roles.entries)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 96,
                            height: 48,
                            decoration: BoxDecoration(
                              color: r.value,
                              borderRadius: BorderRadius.circular(Radii.md),
                              border: Border.all(color: cs.outlineVariant),
                            ),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            r.key,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              _seccion(
                'Átomos · Botón',
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final s in AppButtonStyle.values) ...[
                      AppButton(label: s.name, style: s, onPressed: () {}),
                      AppButton(label: s.name, style: s, onPressed: null),
                    ],
                    AppButton(
                      label: 'Con icono',
                      icon: Icons.add,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              _seccion(
                'Átomos · Badge de estado',
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final e in EstadoEquipo.values) StatusBadge.equipo(e),
                    for (final e in EstadoMantenimiento.values)
                      StatusBadge.estadoMantenimiento(e),
                    for (final t in TipoMantenimiento.values)
                      StatusBadge.tipo(t),
                  ],
                ),
              ),
              _seccion(
                'Átomos · Campo de texto',
                const Column(
                  spacing: Spacing.lg,
                  children: [
                    AppTextField(
                      label: 'Nombre del equipo',
                      helper: 'Texto de ayuda',
                    ),
                  ],
                ),
              ),
              _seccion(
                'Moléculas · Barra de búsqueda',
                const SearchField(hint: 'Buscar equipo'),
              ),
              _seccion(
                'Moléculas · Fila de filtros',
                FilterChipsRow<EstadoEquipo?>(
                  options: const {
                    null: 'Todos',
                    EstadoEquipo.operativo: 'Operativos',
                    EstadoEquipo.enMantenimiento: 'En mantenimiento',
                  },
                  selected: _filtro,
                  onSelected: (v) => setState(() => _filtro = v),
                ),
              ),
              _seccion(
                'Moléculas · Snackbar y diálogo',
                Wrap(
                  spacing: Spacing.sm,
                  children: [
                    AppButton(
                      label: 'Mostrar snackbar',
                      style: AppButtonStyle.tonal,
                      onPressed: () => showAppSnackBar(
                        context,
                        'Equipo guardado',
                        actionLabel: 'Deshacer',
                      ),
                    ),
                    AppButton(
                      label: 'Mostrar diálogo',
                      style: AppButtonStyle.tonal,
                      onPressed: () => showConfirmDialog(
                        context,
                        title: '¿Eliminar equipo?',
                        message: 'Esta acción no se puede deshacer.',
                        confirmLabel: 'Eliminar',
                      ),
                    ),
                  ],
                ),
              ),
              _seccion(
                'Organismos · Tarjetas',
                Column(
                  spacing: Spacing.sm,
                  children: [
                    EquipoCard(equipo: equiposMock[0]),
                    EquipoCard(equipo: equiposMock[1]),
                    MantenimientoCard(mantenimiento: mantenimientosMock[0]),
                    MantenimientoCard(mantenimiento: mantenimientosMock[3]),
                  ],
                ),
              ),
              _seccion('Organismos · Skeleton', const SkeletonCard()),
              _seccion(
                'Organismos · Vista de estado',
                const Column(
                  spacing: Spacing.sm,
                  children: [
                    SizedBox(height: 220, child: EstadoView.vacio()),
                    SizedBox(height: 240, child: EstadoView.error()),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
