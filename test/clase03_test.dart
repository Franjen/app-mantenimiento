import 'package:app_mantenimiento/app.dart';
import 'package:app_mantenimiento/ui/pages/equipos_page.dart';
import 'package:app_mantenimiento/ui/pages/categorias_page.dart';
import 'package:app_mantenimiento/ui/pages/mantenimientos_page.dart';
import 'package:app_mantenimiento/ui/pages/perfil_page.dart';
import 'package:app_mantenimiento/ui/pages/dashboard_page.dart';
import 'package:app_mantenimiento/ui/pages/login_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> iniciarSesion(WidgetTester tester) async {
  await tester.pumpWidget(const App());
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), 'demo@correo.com');
  await tester.enterText(find.byType(TextFormField).at(1), '123456');
  await tester.tap(find.text('Iniciar sesión'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Clase 03: inicio en Login', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
  });
  testWidgets('Clase 03: validacion en tiempo real', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'incorrecto');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un correo válido'), findsOneWidget);
    expect(find.text('Mínimo 6 caracteres'), findsOneWidget);
  });
  testWidgets('Clase 03: login y navegacion', (tester) async {
    await iniciarSesion(tester);
    expect(find.byType(EquiposPage), findsOneWidget);
    final destinos = find.byType(NavigationDestination);
    expect(destinos, findsNWidgets(4));
    await tester.tap(destinos.at(1));
    await tester.pumpAndSettle();
    expect(find.byType(CategoriasPage), findsOneWidget);
    await tester.tap(destinos.at(2));
    await tester.pumpAndSettle();
    expect(find.byType(MantenimientosPage), findsOneWidget);
    await tester.tap(destinos.at(3));
    await tester.pumpAndSettle();
    expect(find.byType(PerfilPage), findsOneWidget);
  });
  testWidgets('Clase 03: acceso al Dashboard desde Perfil', (tester) async {
    await iniciarSesion(tester);
    await tester.tap(find.byType(NavigationDestination).at(3));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Panel de control'));
    await tester.tap(find.text('Panel de control'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });
  testWidgets('Clase 03: formulario de equipo obligatorio', (tester) async {
    await iniciarSesion(tester);
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo equipo'), findsOneWidget);
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Este campo es obligatorio'), findsNWidgets(2));
    expect(find.text('Selecciona una categoría'), findsOneWidget);
  });
  testWidgets('Clase 03: Login sin overflow en pantalla pequena', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
