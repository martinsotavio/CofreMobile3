import 'package:cofre_mobile/models/credencial.dart';
import 'package:cofre_mobile/models/usuario.dart';
import 'package:cofre_mobile/screens/cofre/cofre_screen.dart';
import 'package:cofre_mobile/services/auth_service.dart';
import 'package:cofre_mobile/state/cofre_state.dart';
import 'package:cofre_mobile/state/preferencias_state.dart';
import 'package:cofre_mobile/state/sessao_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import '../mocks.dart';

void main() {
  late MockCredencialService credenciais;
  late MockPastaService pastas;

  setUp(() {
    credenciais = MockCredencialService();
    pastas = MockPastaService();
    when(() => pastas.listar()).thenAnswer((_) async => []);
  });

  Future<void> abrir(WidgetTester tester, {required bool totpAtivo}) async {
    final auth = MockAuthService();
    final tokens = MockTokenStorage();
    when(() => tokens.salvar(any())).thenAnswer((_) async {});
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenAnswer((_) async => LoginOk(token: 't', usuario: Usuario.fromJson(Json.usuario(totpAtivo: totpAtivo))));
    final sessao = SessaoState(
      auth: auth,
      usuarios: MockUsuarioService(),
      tokens: tokens,
      biometria: MockBiometriaService(),
      preferencias: PreferenciasState(MockPreferenciasService()),
    );
    await sessao.login('a@b.com', '12345678');

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sessao),
        ChangeNotifierProvider(create: (_) => CofreState(credenciais, pastas)),
      ],
      child: const MaterialApp(home: CofreScreen()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('lista as credenciais da API', (tester) async {
    when(() => credenciais.listar(busca: any(named: 'busca'), pastaId: any(named: 'pastaId')))
        .thenAnswer((_) async => [Credencial.fromJson(Json.credencial())]);
    await abrir(tester, totpAtivo: true);
    expect(find.text('Gmail'), findsOneWidget);
    expect(find.textContaining('otavio@gmail.com'), findsOneWidget);
  });

  testWidgets('cofre vazio mostra mensagem', (tester) async {
    when(() => credenciais.listar(busca: any(named: 'busca'), pastaId: any(named: 'pastaId')))
        .thenAnswer((_) async => []);
    await abrir(tester, totpAtivo: true);
    expect(find.text('Seu cofre está vazio'), findsOneWidget);
  });

  testWidgets('sem 2FA, "Nova senha" mostra aviso em vez de abrir o formulário (RN07)', (tester) async {
    when(() => credenciais.listar(busca: any(named: 'busca'), pastaId: any(named: 'pastaId')))
        .thenAnswer((_) async => []);
    await abrir(tester, totpAtivo: false);
    expect(find.byType(MaterialBanner), findsOneWidget);

    await tester.tap(find.byKey(const Key('cofre_nova')));
    await tester.pumpAndSettle();
    expect(find.text('Ative a verificação em duas etapas'), findsOneWidget);
    expect(find.text('Ativar 2FA'), findsOneWidget);
  });
}
