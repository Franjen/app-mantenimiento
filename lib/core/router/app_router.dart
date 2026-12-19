import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../ui/pages/categoria_form_page.dart';
import '../../ui/pages/categorias_page.dart';
import '../../ui/pages/equipo_detalle_page.dart';
import '../../ui/pages/equipo_form_page.dart';
import '../../ui/pages/equipos_page.dart';
import '../../ui/pages/galeria_page.dart';
import '../../ui/pages/dashboard_page.dart';
import '../../ui/pages/login_page.dart';
import '../../ui/pages/mantenimientos_page.dart';
import '../../ui/pages/perfil_page.dart';
import '../../ui/templates/app_shell.dart';

/// Rutas de la app. Las pantallas de detalle y formulario usan el navegador
/// raíz (`parentNavigatorKey`) para tapar la barra de navegación inferior.
GoRouter createRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/galeria', builder: (_, _) => const GaleriaPage()),
      GoRoute(path: '/dashboard', builder: (_, _) => const DashboardPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/equipos',
                builder: (_, _) => const EquiposPage(),
                routes: [
                  // 'nuevo' va antes que ':id' para que no lo capture.
                  GoRoute(
                    path: 'nuevo',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const EquipoFormPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) => EquipoDetallePage(
                      id: int.tryParse(s.pathParameters['id']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'editar',
                        parentNavigatorKey: rootKey,
                        builder: (_, s) => EquipoFormPage(
                          id: int.tryParse(s.pathParameters['id']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/categorias',
                builder: (_, _) => const CategoriasPage(),
                routes: [
                  // 'nueva' va antes que ':id', igual que en equipos.
                  GoRoute(
                    path: 'nueva',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const CategoriaFormPage(),
                  ),
                  GoRoute(
                    path: ':id/editar',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) => CategoriaFormPage(
                      id: int.tryParse(s.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mantenimientos',
                builder: (_, _) => const MantenimientosPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/perfil', builder: (_, _) => const PerfilPage()),
            ],
          ),
        ],
      ),
    ],
  );
}
