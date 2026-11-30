import 'package:cofre_mobile/core/api_client.dart';
import 'package:cofre_mobile/services/auth_service.dart';
import 'package:cofre_mobile/services/biometria_service.dart';
import 'package:cofre_mobile/services/credencial_service.dart';
import 'package:cofre_mobile/services/lixeira_service.dart';
import 'package:cofre_mobile/services/pasta_service.dart';
import 'package:cofre_mobile/services/preferencias_service.dart';
import 'package:cofre_mobile/services/token_storage.dart';
import 'package:cofre_mobile/services/usuario_service.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockAuthService extends Mock implements AuthService {}

class MockUsuarioService extends Mock implements UsuarioService {}

class MockCredencialService extends Mock implements CredencialService {}

class MockPastaService extends Mock implements PastaService {}

class MockLixeiraService extends Mock implements LixeiraService {}

class MockTokenStorage extends Mock implements TokenStorage {}

class MockBiometriaService extends Mock implements BiometriaService {}

class MockPreferenciasService extends Mock implements PreferenciasService {}

/// Exemplos de JSON como a API devolve.
abstract final class Json {
  static Map<String, dynamic> usuario({bool totpAtivo = false}) => {
        'id': 1,
        'nome': 'Otávio Martins',
        'email': 'otavio@teste.com',
        'totpAtivo': totpAtivo,
        'criadoEm': '2026-11-01T12:00:00.000Z',
      };

  static Map<String, dynamic> credencial({int id = 10, Map<String, dynamic>? pasta}) => {
        'id': id,
        'titulo': 'Gmail',
        'url': 'https://mail.google.com',
        'login': 'otavio@gmail.com',
        'notas': null,
        'pastaId': pasta?['id'],
        'pasta': pasta,
        'usuarioId': 1,
        'criadoEm': '2026-11-01T12:00:00.000Z',
        'atualizadoEm': '2026-11-02T12:00:00.000Z',
        'excluidoEm': null,
        'excluidaComPasta': false,
      };
}
