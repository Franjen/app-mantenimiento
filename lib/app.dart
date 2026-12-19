import 'package:app_mantenimiento/core/router/app_router.dart';
import 'package:app_mantenimiento/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'state/app_providers.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: ValueListenableBuilder<Color>(
        valueListenable: AppTheme.selectedSeed,
        builder: (context, color, child) => MaterialApp.router(
          title: 'Mantenimiento',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          routerConfig: _router,
        ),
      ),
    );
  }
}
