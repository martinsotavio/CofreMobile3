import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../models/ativacao_2fa.dart';
import '../models/usuario.dart';

/// Resultado do login. Com 2FA ativo, a primeira tentativa (sem código) volta [Precisa2fa] (RN04).
sealed class ResultadoLogin {
  const ResultadoLogin();
}

final class LoginOk extends ResultadoLogin {
  const LoginOk({required this.token, required this.usuario});
  final String token;
  final Usuario usuario;
}

final class Precisa2fa extends ResultadoLogin {
  const Precisa2fa();
}

/// `/auth`: registro, login e verificação em duas etapas.
class AuthService {
  AuthService(this._api);
  final ApiClient _api;

  Future<Usuario> registrar({required String nome, required String email, required String senha}) async {
    final json = await _api.post('/auth/registro', {'nome': nome, 'email': email, 'senha': senha});
    return Usuario.fromJson(json as Map<String, dynamic>);
  }

  Future<ResultadoLogin> login({required String email, required String senha, String? codigo}) async {
    try {
      final json = await _api.post('/auth/login', {
        'email': email,
        'senha': senha,
        'codigo': ?codigo,
      }) as Map<String, dynamic>;
      return LoginOk(token: json['token'] as String, usuario: Usuario.fromJson(json['usuario'] as Map<String, dynamic>));
    } on ApiException catch (e) {
      if (e.codigo == 'TOTP_REQUIRED') return const Precisa2fa();
      rethrow;
    }
  }

  Future<Ativacao2fa> iniciarAtivacao2fa() async =>
      Ativacao2fa.fromJson(await _api.post('/auth/2fa/ativar') as Map<String, dynamic>);

  Future<void> confirmar2fa(String codigo) => _api.post('/auth/2fa/verificar', {'codigo': codigo});

  Future<void> desativar2fa({required String senha, required String codigo}) =>
      _api.post('/auth/2fa/desativar', {'senha': senha, 'codigo': codigo});
}
