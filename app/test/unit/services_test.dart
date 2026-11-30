import 'package:cofre_mobile/core/api_exception.dart';
import 'package:cofre_mobile/models/credencial.dart';
import 'package:cofre_mobile/models/lixeira.dart';
import 'package:cofre_mobile/services/auth_service.dart';
import 'package:cofre_mobile/services/credencial_service.dart';
import 'package:cofre_mobile/services/lixeira_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks.dart';

void main() {
  late MockApiClient api;

  setUp(() => api = MockApiClient());

  group('AuthService.login', () {
    test('devolve LoginOk com token e usuário', () async {
      when(() => api.post('/auth/login', any())).thenAnswer((_) async => {
            'token': 'jwt123',
            'tipo': 'Bearer',
            'expiraEm': '1h',
            'usuario': Json.usuario(),
          });
      final r = await AuthService(api).login(email: 'a@b.com', senha: '12345678');
      expect(r, isA<LoginOk>().having((ok) => ok.token, 'token', 'jwt123'));
    });

    test('TOTP_REQUIRED vira Precisa2fa (RN04)', () async {
      when(() => api.post('/auth/login', any()))
          .thenThrow(const ApiException('Informe o código', codigo: 'TOTP_REQUIRED', status: 401));
      final r = await AuthService(api).login(email: 'a@b.com', senha: '12345678');
      expect(r, isA<Precisa2fa>());
    });

    test('envia o código só quando informado', () async {
      when(() => api.post('/auth/login', any())).thenAnswer((_) async => {'token': 't', 'usuario': Json.usuario()});
      await AuthService(api).login(email: 'a@b.com', senha: 's', codigo: '123456');
      final body = verify(() => api.post('/auth/login', captureAny())).captured.single as Map;
      expect(body['codigo'], '123456');
    });

    test('senha errada propaga o erro genérico (RN03)', () async {
      when(() => api.post('/auth/login', any()))
          .thenThrow(const ApiException('E-mail ou senha incorretos', codigo: 'INVALID_CREDENTIALS'));
      expect(
        () => AuthService(api).login(email: 'a@b.com', senha: 'x'),
        throwsA(isA<ApiException>().having((e) => e.codigo, 'codigo', 'INVALID_CREDENTIALS')),
      );
    });
  });

  group('CredencialService', () {
    test('listar manda busca e pasta como query', () async {
      when(() => api.get('/credenciais', query: any(named: 'query'))).thenAnswer((_) async => [Json.credencial()]);
      final lista = await CredencialService(api).listar(busca: ' gm ', pastaId: 3);
      expect(lista.single.titulo, 'Gmail');
      final query = verify(() => api.get('/credenciais', query: captureAny(named: 'query'))).captured.single;
      expect(query, {'busca': 'gm', 'pastaId': 3});
    });

    test('criar sem 2FA propaga TOTP_REQUIRED_TO_ADD (RN07)', () async {
      when(() => api.post('/credenciais', any())).thenThrow(
          const ApiException('Ative a verificação', codigo: 'TOTP_REQUIRED_TO_ADD', status: 403));
      expect(
        () => CredencialService(api).criar(const CredencialInput(titulo: 'x', senha: 'y')),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
      );
    });

    test('revelar devolve a senha', () async {
      when(() => api.get('/credenciais/10/revelar'))
          .thenAnswer((_) async => {'id': 10, 'titulo': 'Gmail', 'login': null, 'senha': 'segredo'});
      final r = await CredencialService(api).revelar(10);
      expect(r.senha, 'segredo');
    });
  });

  group('LixeiraService', () {
    final agora = DateTime(2026, 11, 30);
    test('usa a rota certa para cada tipo de item', () async {
      when(() => api.post(any())).thenAnswer((_) async => {'id': 1, 'nome': 'Trabalho (restaurada)'});
      final service = LixeiraService(api);

      final nome = await service.restaurar(PastaExcluida(id: 1, nome: 'Trabalho', excluidoEm: agora, expiraEm: agora));
      expect(nome, 'Trabalho (restaurada)'); // RN13
      verify(() => api.post('/lixeira/pastas/1/restaurar')).called(1);

      when(() => api.post(any())).thenAnswer((_) async => {'id': 2, 'titulo': 'Netflix', 'pastaId': null});
      await service.restaurar(CredencialExcluida(id: 2, nome: 'Netflix', excluidoEm: agora, expiraEm: agora));
      verify(() => api.post('/lixeira/credenciais/2/restaurar')).called(1);
    });
  });
}
