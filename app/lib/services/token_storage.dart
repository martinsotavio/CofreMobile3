import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Guarda o JWT no armazenamento seguro do sistema (Keystore no Android, Keychain no iOS).
/// Mantém uma cópia em memória para não ler o disco a cada requisição.
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _chave = 'jwt';
  final FlutterSecureStorage _storage;
  String? _cache;
  bool _carregado = false;

  Future<String?> ler() async {
    if (!_carregado) {
      _cache = await _storage.read(key: _chave);
      _carregado = true;
    }
    return _cache;
  }

  Future<void> salvar(String token) async {
    _cache = token;
    _carregado = true;
    await _storage.write(key: _chave, value: token);
  }

  Future<void> apagar() async {
    _cache = null;
    _carregado = true;
    await _storage.delete(key: _chave);
  }
}
