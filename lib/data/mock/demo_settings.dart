import 'package:flutter/foundation.dart';

/// Ajustes solo para la demo. `simularError` hace que los repositorios
/// falsos fallen, para ver los estados de error sin apagar el Wi-Fi.
class DemoSettings extends ChangeNotifier {
  bool _simularError = false;

  bool get simularError => _simularError;

  set simularError(bool valor) {
    _simularError = valor;
    notifyListeners();
  }
}
