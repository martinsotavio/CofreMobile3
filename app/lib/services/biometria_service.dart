import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Recurso do dispositivo: digital / reconhecimento facial (ou PIN do aparelho como alternativa).
class BiometriaService {
  BiometriaService([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();
  final LocalAuthentication _auth;

  /// O aparelho tem algum bloqueio seguro (biometria ou PIN/padrão) configurado?
  Future<bool> disponivel() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  Future<bool> autenticar(String motivo) async {
    try {
      return await _auth.authenticate(localizedReason: motivo, persistAcrossBackgrounding: true);
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
