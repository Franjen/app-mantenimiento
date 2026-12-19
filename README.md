# Aplicación de mantenimiento · Clases 04 y 05

Integración del material de clase en el prototipo Flutter existente. Se conservan la galería de temas, las rutas de navegación y el panel de gráficos.

## Ejecución desde la raíz

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8080
```

Abrir http://127.0.0.1:8080. El acceso de demostración acepta un correo válido y una clave de seis caracteres o más.

## Arquitectura

```mermaid
flowchart TD
  A[AppProviders] --> B[EquiposProvider]
  A --> C[CategoriasProvider]
  A --> D[MantenimientosProvider]
  B --> E[EquiposRepository]
  C --> F[CategoriasRepository]
  D --> G[MantenimientosRepository]
  E --> H[Implementaciones de prueba]
  F --> H
  F --> J[ApiCategoriasRepository con Dio]
  G --> H
  H --> I[Red simulada y DemoSettings]
```

Las pantallas consumen los proveedores. CargaNotifier centraliza los estados de carga, datos y error. CargaView presenta la vista correspondiente. El formulario de equipo sigue siendo de demostración, sin persistencia remota.

## Cómo verificar

1. Iniciar sesión, observar la carga de Equipos, buscar Compresor y alternar los filtros.
2. Desde Perfil activar Simular error de red. Abrir por primera vez una pestaña aún no cargada.
3. Desactivar la simulación en Perfil y volver a la pestaña para pulsar Reintentar.
4. Abrir el detalle de un equipo y verificar sus campos en Editar. Comprobar también el Panel de control en Perfil.

## Preguntas de la clase 4

1. **Estado compartido.** setState actualiza un widget y sus descendientes. Un proveedor permite que varias rutas observen la misma lista.
2. **Lectura.** watch observa el catálogo, read ejecuta una acción sin escuchar y select permite observar solo filtroEstado.
3. **Notificaciones.** notifyListeners avisa a los suscriptores para que lean el nuevo estado.
4. **Contratos.** La inversión de dependencias de SOLID permite cambiar el repositorio simulado por otro HTTP sin cambiar el proveedor.
5. **Filtros.** EquiposProvider combina búsqueda y estado con una única regla que puede probarse sin la interfaz.
6. **Carga diferida.** El proveedor se crea cuando se solicita por primera vez. Allí comienza la carga del catálogo.
7. **Ciclo de vida.** Notificar después de dispose causa un error en depuración. CargaNotifier evita avisar al finalizar una petición si ya fue descartado.

## Clase 05 · CRUD de categorías

Sin API_BASE_URL se utiliza una lista en memoria. Crear una categoría, editarla y confirmar su eliminación. Al intentar eliminar una categoría con equipos vinculados, el repositorio simula el conflicto 409. Los datos de equipos y mantenimientos siguen siendo locales.

Para usar un servidor compatible, reemplazar los valores de ejemplo solo en la terminal.

```sh
flutter run -d windows --dart-define=API_BASE_URL=https://tu-servicio.example --dart-define=API_TOKEN=TOKEN_TEMPORAL
```

En web, agregar las mismas opciones al comando web-server y permitir el origen de la aplicación en el servidor. Si la API no requiere autenticación, omitir API_TOKEN. Las definiciones de compilación quedan en el cliente. No distribuir una compilación con credenciales de administrador.

## Preguntas de la clase 5

1. La configuración externa permite alternar servidores y evita guardar credenciales en Git.
2. El interceptor agrega Authorization cuando hay un token. Centraliza su envío en un cliente Dio.
3. El repositorio encapsula las rutas, el JSON y la traducción de errores para que los widgets no dependan del transporte.
4. Un conflicto 409 conserva la categoría y presenta el mensaje al usuario.
5. cargar(silencioso: true) actualiza la lista después de guardar sin sustituirla por indicadores de carga.

Las pruebas de test/data usan un servidor HTTP local. Las de test/ui cubren el formulario, la confirmación, el CRUD y el conflicto. No requieren la API de producción.
