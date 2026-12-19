import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/mock/mock_data.dart';
import 'equipos_provider.dart';
import 'tema_provider.dart';

/// Las rutas comparten las mismas instancias durante la sesión.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => TemaProvider()),
      ChangeNotifierProvider(create: (_) => EquiposProvider(equiposMock)),
      ProxyProvider<EquiposProvider, ResumenCategorias>(
        update: (_, catalogo, _) => ResumenCategorias(catalogo.equipos),
      ),
    ],
    child: child,
  );
}
