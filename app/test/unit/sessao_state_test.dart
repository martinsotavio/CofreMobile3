import 'package:cofre_mobile/core/api_exception.dart';
import 'package:cofre_mobile/models/usuario.dart';
import 'package:cofre_mobile/services/auth_service.dart';
import 'package:cofre_mobile/state/preferencias_state.dart';
import 'package:cofre_mobile/state/sessao_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks.dart';

void main() {
  late MockAuthService auth;
  late MockUsuarioService usuarios;
  late MockTokenStorage tokens;
  late MockBiometriaService biometria;
  late MockPreferenciasService prefsService;
  late SessaoState sessao;

  final usuario = Usuario.fromJson(Json.usuario());

  Future<void> criar({bool biometriaAtiva = false}) async {
    when(() => prefsService.temaEscuro()).thenAnswer((_) async => null);
    when(() => prefsService.biometriaAtiva()).thenAnswer((_) async => biometriaAtiva);
    final prefs = PreferenciasState(prefsService);
    await prefs.carregar();
    sessao = SessaoState(auth: auth, usuarios: usuarios, tokens: tokens, biometria: biometria, preferencias: prefs);
  }

  setUp(() {
    auth = MockAuthService();
    usuarios = MockUsuarioService();
    tokens = MockTokenStorage();
    biometria = MockBiometriaService();
    prefsService = MockPreferenciasService();
    when(() => tokens.salvar(any())).thenAnswer((_) async {});
    when(() => tokens.apagar()).thenAnswer((_) async {});
  });

  group('iniciar', () {
    test('sem token salvo -> deslogado', () async {
      await criar();
      when(() => tokens.ler()).thenAnswer((_) async => null);
      await sessao.iniciar();
      expect(sessao.status, StatusSessao.deslogado);
    });

    test('token válido -> logado (dados mantidos após fechar o app)', () async {
      await criar();
      when(() => tokens.ler()).thenAnswer((_) async => 'jwt');
      when(() => usuarios.me()).thenAnswer((_) async => usuario);
      await sessao.iniciar();
      expect(sessao.status, StatusSessao.logado);
      expect(sessao.usuario?.nome, 'Otávio Martins');
    });

    test('com biometria ativa -> bloqueado até desbloquear', () async {
      await criar(biometriaAtiva: true);
      when(() => tokens.ler()).thenAnswer((_) async => 'jwt');
      when(() => usuarios.me()).thenAnswer((_) async => usuario);
      when(() => biometria.autenticar(any())).thenAnswer((_) async => true);
      await sessao.iniciar();
      expect(sessao.status, StatusSessao.bloqueado);
      await sessao.desbloquear();
      expect(sessao.status, StatusSessao.logado);
    });

    test('token expirado -> apaga o token e vai para o login', () async {
      await criar();
      when(() => tokens.ler()).thenAnswer((_) async => 'jwt');
      when(() => usuarios.me()).thenThrow(const ApiException('Token expirado', codigo: 'TOKEN_EXPIRED'));
      await sessao.iniciar();
      expect(sessao.status, StatusSessao.deslogado);
      verify(() => tokens.apagar()).called(1);
    });
  });

  test('login salva o token e loga', () async {
    await criar();
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenAnswer((_) async => LoginOk(token: 'jwt', usuario: usuario));
    final r = await sessao.login(' otavio@teste.com ', '12345678');
    expect(r, isA<LoginOk>());
    expect(sessao.status, StatusSessao.logado);
    verify(() => tokens.salvar('jwt')).called(1);
  });

  test('login que pede 2FA não muda a sessão', () async {
    await criar();
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenAnswer((_) async => const Precisa2fa());
    final r = await sessao.login('a@b.com', '12345678');
    expect(r, isA<Precisa2fa>());
    expect(sessao.status, isNot(StatusSessao.logado));
    verifyNever(() => tokens.salvar(any()));
  });

  test('sessão expirada desloga e deixa aviso para o login', () async {
    await criar();
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenAnswer((_) async => LoginOk(token: 'jwt', usuario: usuario));
    await sessao.login('a@b.com', '12345678');
    await sessao.sessaoExpirada();
    expect(sessao.status, StatusSessao.deslogado);
    expect(sessao.consumirAviso(), contains('expirou'));
    expect(sessao.consumirAviso(), isNull);
  });
}
