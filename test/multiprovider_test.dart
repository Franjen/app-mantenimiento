import 'package:app_mantenimiento/app.dart';
import 'package:app_mantenimiento/data/mock/mock_data.dart';
import 'package:app_mantenimiento/state/equipos_provider.dart';
import 'package:app_mantenimiento/state/tema_provider.dart';
import 'package:app_mantenimiento/ui/pages/equipo_form_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  test('El catálogo rechaza códigos duplicados y no altera los datos', () {
    final catalogo = EquiposProvider(equiposMock);
    addTearDown(catalogo.dispose);
    final original = catalogo.equipos;
    final error = catalogo.guardar(
      codigo: ' ${original.first.codigo.toLowerCase()} ',
      nombre: 'Duplicado',
      categoria: categoriasMock.last,
    );
    expect(error, isNotNull);
    expect(catalogo.equipos, same(original));
    expect(() => catalogo.equipos.clear(), throwsUnsupportedError);
  });

  testWidgets('ProxyProvider recalcula al crear y reclasificar un equipo', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    final ctx = tester.element(find.byType(MaterialApp));
    final catalogo = ctx.read<EquiposProvider>();
    final a = categoriasMock.first;
    final b = categoriasMock.last;
    final inicial = ctx.read<ResumenCategorias>();
    expect(
      catalogo.guardar(codigo: 'PR-1', nombre: 'Prensa', categoria: a),
      isNull,
    );
    await tester.pumpAndSettle();
    expect(
      ctx.read<ResumenCategorias>().cantidad(a.id),
      inicial.cantidad(a.id) + 1,
    );
    final nuevo = catalogo.equipos.first;
    expect(
      catalogo.guardar(
        id: nuevo.id,
        codigo: 'PR-1',
        nombre: 'Prensa',
        categoria: b,
      ),
      isNull,
    );
    await tester.pumpAndSettle();
    final actualizado = ctx.read<ResumenCategorias>();
    expect(actualizado.cantidad(a.id), inicial.cantidad(a.id));
    expect(actualizado.cantidad(b.id), inicial.cantidad(b.id) + 1);
    expect(catalogo.equipos.length, equiposMock.length + 1);
    expect(ctx.read<TemaProvider>().modo, ThemeMode.system);
  });

  testWidgets('Editar desde el detalle y cambiar el tema conserva los datos', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(MaterialApp));
    final router =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
            as GoRouter;
    final equipo = equiposMock.first;
    router.go('/equipos/${equipo.id}/editar');
    await tester.pumpAndSettle();
    final campo = find
        .descendant(
          of: find.byType(EquipoFormPage),
          matching: find.byType(TextFormField),
        )
        .at(1);
    await tester.enterText(campo, 'Equipo actualizado');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Equipo actualizado'), findsOneWidget);
    router.go('/perfil');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modo oscuro'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(
      ctx.read<EquiposProvider>().porId(equipo.id)?.nombre,
      'Equipo actualizado',
    );
  });
}
