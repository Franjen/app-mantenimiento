import 'package:material_ui/material_ui.dart';

/// El tema sigue al sistema hasta que el usuario elige un modo en Perfil.
class TemaProvider extends ChangeNotifier {
  ThemeMode _modo = ThemeMode.system;
  ThemeMode get modo => _modo;

  void cambiar(ThemeMode modo) {
    if (_modo == modo) return;
    _modo = modo;
    notifyListeners();
  }
}
