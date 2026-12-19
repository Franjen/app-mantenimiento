import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../state/categorias_provider.dart';
import '../../state/equipos_provider.dart';
import '../organisms/carga_view.dart';
import '../templates/lista_template.dart';

class CategoriasPage extends StatelessWidget {
  const CategoriasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final categorias = context.watch<CategoriasProvider>();
    final equipos = context.watch<EquiposProvider>().items;

    return ListaTemplate(
      title: 'Categorías',
      body: CargaView(
        estado: categorias.estadoCarga,
        error: categorias.error,
        onReintentar: categorias.cargar,
        datos: () => ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          itemCount: categorias.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
          itemBuilder: (context, i) {
            final c = categorias.items[i];
            final cantidad = equipos.where((e) => e.categoria.id == c.id).length;
            return Card.filled(
              margin: EdgeInsets.zero,
              color: cs.surfaceContainerLow,
              child: ListTile(
                title: Text(c.nombre),
                subtitle: Text(c.descripcion ?? ''),
                trailing: Text('$cantidad equipos'),
              ),
            );
          },
        ),
      ),
    );
  }
}
