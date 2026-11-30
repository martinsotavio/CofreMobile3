import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../services/preferencias_service.dart';

/// Preferências do usuário neste aparelho (SharedPreferences).
class PreferenciasState extends ChangeNotifier {
  PreferenciasState(this._service);
  final PreferenciasService _service;

  ThemeMode _tema = ThemeMode.system;
  bool _biometriaAtiva = false;

  ThemeMode get tema => _tema;
  bool get biometriaAtiva => _biometriaAtiva;

  Future<void> carregar() async {
    final escuro = await _service.temaEscuro();
    _tema = switch (escuro) { true => ThemeMode.dark, false => ThemeMode.light, null => ThemeMode.system };
    _biometriaAtiva = await _service.biometriaAtiva();
    notifyListeners();
  }

  Future<void> definirTema(ThemeMode tema) async {
    _tema = tema;
    notifyListeners();
    await _service.salvarTemaEscuro(switch (tema) { ThemeMode.dark => true, ThemeMode.light => false, _ => null });
  }

  Future<void> definirBiometria(bool ativa) async {
    _biometriaAtiva = ativa;
    notifyListeners();
    await _service.salvarBiometria(ativa);
  }
}
