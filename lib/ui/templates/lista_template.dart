import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';

/// Plantilla de pantalla de lista: barra superior, zona de búsqueda o
/// filtros opcional arriba y el contenido debajo.
class ListaTemplate extends StatelessWidget {
  const ListaTemplate({
    super.key,
    required this.title,
    required this.body,
    this.top,
    this.fab,
  });

  final String title;
  final Widget body;
  final Widget? top;
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: fab,
      body: Column(
        children: [
          if (top != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.sm,
                Spacing.lg,
                Spacing.md,
              ),
              child: top,
            ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
