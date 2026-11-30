import 'package:cofre_mobile/core/router.dart';
import 'package:cofre_mobile/models/usuario.dart';
import 'package:cofre_mobile/services/auth_service.dart';
import 'package:cofre_mobile/state/preferencias_state.dart';
import 'package:cofre_mobile/state/sessao_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks.dart';

/// Regressão: ativar o 2FA atualiza o usuário. Se o roteador reagisse a isso, ele
/// recriava a tela do 2FA no meio do `pop` e ela mostrava "2FA já está ativo".
void main() {
  late SessaoState sessao;
  late MudancaDeStatus mudanca;
  late int avisos;

  setUp(() {
    final auth = MockAuthService();
    final tokens = MockTokenStorage();
    when(() => tokens.salvar(any())).thenAnswer((_) async {});
    when(() => tokens.apagar()).thenAnswer((_) async {});
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenAnswer((_) async => LoginOk(token: 't', usuario: Usuario.fromJson(Json.usuario())));
    sessao = SessaoState(
      auth: auth,
      usuarios: MockUsuarioService(),
      tokens: tokens,
      biometria: MockBiometriaService(),
      preferencias: PreferenciasState(MockPreferenciasService()),
    );
    mudanca = MudancaDeStatus(sessao);
    avisos = 0;
    mudanca.addListener(() => avisos++);
  });

  tearDown(() => mudanca.dispose());

  test('avisa o roteador quando a pessoa entra e sai', () async {
    await sessao.login('a@b.com', '12345678');
    expect(avisos, 1);
    await sessao.sair();
    expect(avisos, 2);
  });

  test('NÃO avisa quando só os dados do usuário mudam (ex.: 2FA ativado)', () async {
    await sessao.login('a@b.com', '12345678');
    avisos = 0;
    sessao.atualizarUsuario(Usuario.fromJson(Json.usuario(totpAtivo: true)));
    expect(sessao.usuario!.totpAtivo, isTrue);
    expect(avisos, 0);
  });
}
