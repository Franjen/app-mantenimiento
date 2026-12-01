import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../data/mock/mock_data.dart';
import '../templates/lista_template.dart';

class CategoriasPage extends StatelessWidget {
  const CategoriasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListaTemplate(
      title: 'Categorías',
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        itemCount: categoriasMock.length,
        separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
        itemBuilder: (context, i) {
          final c = categoriasMock[i];
          final cantidad = equiposMock
              .where((e) => e.categoria.id == c.id)
              .length;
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
    );
  }
}
