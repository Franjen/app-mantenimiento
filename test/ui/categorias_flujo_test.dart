import 'package:app_mantenimiento/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Categorías: crear, editar y eliminar; un 409 se explica', (
    tester,
  ) async {
    // Sin API_BASE_URL la app usa el repositorio falso (con latencia de 600 ms).
    Future<void> esperar() async {
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }

    Future<void> irA(String pestana) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(pestana),
        ),
      );
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex@aitec.edu.ec',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await esperar(); // Equipos termina de cargar
    await irA('Categorías');
    await esperar();
    expect(find.text('Neumática'), findsOneWidget);

    // --- Crear: primero la validación, luego el guardado ---
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Este campo es obligatorio'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Plomería');
    await tester.enterText(find.byType(TextFormField).at(1), 'Tubos y llaves');
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    // Mientras guarda, el botón cambia y queda deshabilitado (no hay doble toque).
    expect(find.text('Guardando…'), findsOneWidget);
    await esperar();
    expect(find.text('Categoría guardada'), findsOneWidget);
    expect(find.text('Plomería'), findsOneWidget);

    // --- Editar la categoría nueva (es la última de la lista) ---
    await tester.tap(find.byTooltip('Editar').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Plomería y gas');
    await tester.tap(find.text('Guardar'));
    await esperar();
    expect(find.text('Plomería y gas'), findsOneWidget);
    expect(find.text('Plomería'), findsNothing);

    // --- Eliminarla: pide confirmación ---
    await tester.tap(find.byTooltip('Eliminar').last);
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar categoría?'), findsOneWidget);
    await tester.tap(find.text('Eliminar'));
    await esperar();
    expect(find.text('Categoría eliminada'), findsOneWidget);
    expect(find.text('Plomería y gas'), findsNothing);

    // --- Una categoría con equipos no se borra: la API responde 409 ---
    await tester.tap(find.byTooltip('Eliminar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await esperar();
    expect(find.textContaining('Operación no permitida'), findsOneWidget);
    expect(find.text('Neumática'), findsOneWidget);
  });
}
