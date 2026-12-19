# APE · Gestión de estado con MultiProvider

La aplicación conserva las pantallas de mantenimiento de equipos. El prototipo académico sirve de referencia para separar navegación, listas, formularios y estado compartido.

## Cómo se organiza

- `lib/app.dart` coloca AppProviders sobre MaterialApp.router. El navegador se conserva al cambiar de tema.
- `lib/state/app_providers.dart` registra dos ChangeNotifierProvider independientes y después un ProxyProvider que depende del catálogo.
- `TemaProvider` sigue al sistema hasta elegir el modo oscuro o claro en Perfil. El selector de color de la galería sigue disponible.
- `EquiposProvider` parte de los equipos de muestra. Valida y guarda altas y cambios en memoria. Rechaza códigos repetidos, incluso si cambia el uso de mayúsculas. Conserva el identificador y estado al editar.
- `ResumenCategorias` recalcula los totales por categoría al cambiar el catálogo. La pantalla de categorías consume ese resultado sin modificar contadores.
- Las pantallas usan `context.watch` para reaccionar a cambios y `context.read` para ejecutar acciones. Los campos del formulario y los filtros siguen siendo locales.

## Cómo comprobarlo

Desde la raíz del proyecto en VS Code, ejecutar cada comando por separado.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8080
```

Abrir http://127.0.0.1:8080 y pasar la validación de acceso del prototipo.

1. Consultar los totales de Categorías. En Equipos, agregar un equipo con código APE-01 y categoría Eléctrica. Verificar que aparezca en el listado y que el total aumente en uno.
2. Intentar registrar ape-01. El formulario debe informar el conflicto sin duplicar la ficha.
3. Abrir la ficha original, modificar el nombre y cambiar la categoría a Hidráulica. Verificar el detalle y los dos conteos.
4. En Perfil, cambiar el modo oscuro. Regresar a Equipos y verificar que la edición se conserve.
5. Editar un equipo con historial. Los mantenimientos asociados deben mostrar el nombre y código actualizados.

## Alcance

Los cambios duran mientras se ejecuta la aplicación. El reinicio restaura los datos de muestra. La conexión a la API, la persistencia y el alta real de mantenimientos quedan fuera de este avance. El panel de gráficos conserva su conjunto de demostración independiente.
