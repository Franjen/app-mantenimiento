# Aplicación de mantenimiento · Clase 04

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
