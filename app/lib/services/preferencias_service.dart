import 'package:shared_preferences/shared_preferences.dart';

/// Preferências locais do app (persistem entre aberturas): tema e desbloqueio por biometria.
class PreferenciasService {
  PreferenciasService(this._prefs);
  final SharedPreferencesAsync _prefs;

  static const _temaEscuro = 'tema_escuro';
  static const _biometria = 'biometria_ativa';

  Future<bool?> temaEscuro() => _prefs.getBool(_temaEscuro);
  Future<void> salvarTemaEscuro(bool? v) => v == null ? _prefs.remove(_temaEscuro) : _prefs.setBool(_temaEscuro, v);

  Future<bool> biometriaAtiva() async => await _prefs.getBool(_biometria) ?? false;
  Future<void> salvarBiometria(bool v) => _prefs.setBool(_biometria, v);
}
