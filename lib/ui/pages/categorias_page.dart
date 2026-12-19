import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/spacing.dart';
import '../../data/models/categoria.dart';
import '../../state/categorias_provider.dart';
import '../molecules/app_snack_bar.dart';
import '../organisms/carga_view.dart';
import '../organisms/confirm_dialog.dart';
import '../organisms/estado_view.dart';
import '../templates/lista_template.dart';

class CategoriasPage extends StatelessWidget {
  const CategoriasPage({super.key});

  Future<void> _eliminar(BuildContext context, Categoria c) async {
    final confirmado = await showConfirmDialog(
      context,
      title: '¿Eliminar categoría?',
      message: 'Se eliminará «${c.nombre}». Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
    );
    if (!confirmado || !context.mounted) return;
    try {
      await context.read<CategoriasProvider>().eliminar(c.id);
      if (context.mounted) showAppSnackBar(context, 'Categoría eliminada');
    } on AppException catch (e) {
      // Por ejemplo un 409: la categoría tiene equipos y la API no la borra.
      if (context.mounted) showAppSnackBar(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final categorias = context.watch<CategoriasProvider>();

    return ListaTemplate(
      title: 'Categorías',
      fab: FloatingActionButton.extended(
        heroTag: 'fab-categorias',
        onPressed: () => context.push('/categorias/nueva'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: CargaView(
        estado: categorias.estadoCarga,
        error: categorias.error,
        onReintentar: categorias.cargar,
        datos: () => categorias.items.isEmpty
            ? const EstadoView.vacio(
                title: 'Sin categorías',
                message: 'Crea la primera con el botón «Agregar».',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  0,
                  Spacing.lg,
                  88,
                ),
                itemCount: categorias.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
                itemBuilder: (context, i) {
                  final c = categorias.items[i];
                  return Card.filled(
                    margin: EdgeInsets.zero,
                    color: cs.surfaceContainerLow,
                    child: ListTile(
                      title: Text(c.nombre),
                      subtitle: (c.descripcion ?? '').isEmpty
                          ? null
                          : Text(c.descripcion!),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Editar',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                context.push('/categorias/${c.id}/editar'),
                          ),
                          IconButton(
                            tooltip: 'Eliminar',
                            icon: Icon(Icons.delete_outline, color: cs.error),
                            onPressed: () => _eliminar(context, c),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
