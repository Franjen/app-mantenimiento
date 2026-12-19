import 'package:app_mantenimiento/app.dart';
import 'package:app_mantenimiento/data/models/enums.dart';
import 'package:app_mantenimiento/state/carga_notifier.dart';
import 'package:app_mantenimiento/ui/atoms/status_badge.dart';
import 'package:app_mantenimiento/ui/organisms/carga_view.dart';
import 'package:app_mantenimiento/ui/organisms/skeleton_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('StatusBadge muestra la etiqueta del estado', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatusBadge.equipo(EstadoEquipo.enMantenimiento),
      ),
    ));
    expect(find.text('En mantenimiento'), findsOneWidget);
  });

  testWidgets('CargaView muestra skeletons, error con reintento y datos',
      (tester) async {
    var reintentos = 0;
    Widget vista(EstadoCarga estado) => MaterialApp(
          home: Scaffold(
            body: CargaView(
              estado: estado,
              error: 'Falló la carga',
              onReintentar: () => reintentos++,
              datos: () => const Text('contenido'),
            ),
          ),
        );

    await tester.pumpWidget(vista(EstadoCarga.cargando));
    expect(find.byType(SkeletonCard), findsWidgets);

    await tester.pumpWidget(vista(EstadoCarga.error));
    expect(find.text('Falló la carga'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(reintentos, 1);

    await tester.pumpWidget(vista(EstadoCarga.datos));
    expect(find.text('contenido'), findsOneWidget);
  });

  testWidgets('login valida, Equipos carga con Provider y el filtro funciona',
      (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    // Sin datos: el formulario no deja pasar.
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un correo válido'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'alex@aitec.edu.ec');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    // pump() y no pumpAndSettle(): este deja correr el reloj hasta que no haya
    // animaciones y se saltaría la espera del repositorio falso (600 ms).
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Los providers se crean al llegar a la pantalla: primero skeletons...
    expect(find.byType(SkeletonCard), findsWidgets);
    expect(find.text('Compresor industrial'), findsNothing);

    // ...y al pasar la latencia del repositorio falso, los datos.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonCard), findsNothing);
    expect(find.text('Compresor industrial'), findsOneWidget);
    expect(find.text('Generador eléctrico'), findsOneWidget);

    // Filtro "Operativos": desaparece el equipo en mantenimiento.
    await tester.tap(find.widgetWithText(FilterChip, 'Operativos'));
    await tester.pumpAndSettle();
    expect(find.text('Compresor industrial'), findsOneWidget);
    expect(find.text('Generador eléctrico'), findsNothing);
  });

  testWidgets('el error de red se muestra y se recupera con Reintentar',
      (tester) async {
    Future<void> irA(String pestana) async {
      await tester.tap(find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(pestana),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> esperarRed() async {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'alex@aitec.edu.ec');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await esperarRed(); // Equipos termina de cargar

    // Activa el error y abre Categorías por primera vez: su carga falla.
    await irA('Perfil');
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await irA('Categorías');
    await esperarRed();
    expect(find.text('No pudimos conectar con el servidor.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    // Apaga el error y reintenta: aparecen los datos.
    await irA('Perfil');
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await irA('Categorías');
    await tester.tap(find.text('Reintentar'));
    await esperarRed();
    expect(find.text('Reintentar'), findsNothing);
    expect(find.text('Neumática'), findsOneWidget);
  });
}
