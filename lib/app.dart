import 'package:provider/provider.dart';
import 'package:app_mantenimiento/core/router/app_router.dart';
import 'package:app_mantenimiento/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'state/app_providers.dart';
import 'state/tema_provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) =>
      const AppProviders(child: _Aplicacion());
}

class _Aplicacion extends StatefulWidget {
  const _Aplicacion();

  @override
  State<_Aplicacion> createState() => _AppState();
}

class _AppState extends State<_Aplicacion> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modo = context.watch<TemaProvider>().modo;
    return ValueListenableBuilder<Color>(
      valueListenable: AppTheme.selectedSeed,
      builder: (context, color, child) => MaterialApp.router(
        title: 'Mantenimiento',
        debugShowCheckedModeBanner: false,
        themeMode: modo,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routerConfig: _router,
      ),
    );
  }
}
