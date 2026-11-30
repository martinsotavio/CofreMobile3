import '../core/api_client.dart';
import '../models/usuario.dart';

/// `/usuarios/me`: dados da conta logada.
class UsuarioService {
  UsuarioService(this._api);
  final ApiClient _api;

  Future<Usuario> me() async => Usuario.fromJson(await _api.get('/usuarios/me') as Map<String, dynamic>);

  /// Trocar e-mail ou senha exige a senha atual.
  Future<Usuario> atualizar({String? nome, String? email, String? senha, String? senhaAtual}) async {
    final body = {
      'nome': ?nome,
      'email': ?email,
      'senha': ?senha,
      'senhaAtual': ?senhaAtual,
    };
    return Usuario.fromJson(await _api.put('/usuarios/me', body) as Map<String, dynamic>);
  }

  Future<void> excluirConta() => _api.delete('/usuarios/me');
}
