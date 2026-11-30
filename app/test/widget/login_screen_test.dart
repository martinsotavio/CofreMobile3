import 'package:cofre_mobile/core/api_exception.dart';
import 'package:cofre_mobile/screens/login/login_screen.dart';
import 'package:cofre_mobile/services/auth_service.dart';
import 'package:cofre_mobile/state/preferencias_state.dart';
import 'package:cofre_mobile/state/sessao_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import '../mocks.dart';

void main() {
  late MockAuthService auth;
  late SessaoState sessao;

  setUp(() {
    auth = MockAuthService();
    final prefsService = MockPreferenciasService();
    when(() => prefsService.biometriaAtiva()).thenAnswer((_) async => false);
    sessao = SessaoState(
      auth: auth,
      usuarios: MockUsuarioService(),
      tokens: MockTokenStorage(),
      biometria: MockBiometriaService(),
      preferencias: PreferenciasState(prefsService),
    );
  });

  Future<void> abrir(WidgetTester tester) => tester.pumpWidget(
        ChangeNotifierProvider.value(value: sessao, child: const MaterialApp(home: LoginScreen())),
      );

  testWidgets('valida e-mail e senha antes de chamar a API', (tester) async {
    await abrir(tester);
    await tester.tap(find.byKey(const Key('login_entrar')));
    await tester.pump();
    expect(find.text('E-mail é obrigatório'), findsOneWidget);
    expect(find.text('Senha é obrigatório'), findsOneWidget);
    verifyNever(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha')));
  });

  testWidgets('mostra o campo de código quando a conta tem 2FA (RN04)', (tester) async {
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenAnswer((_) async => const Precisa2fa());
    await abrir(tester);
    expect(find.byKey(const Key('login_codigo')), findsNothing);

    await tester.enterText(find.byKey(const Key('login_email')), 'otavio@teste.com');
    await tester.enterText(find.byKey(const Key('login_senha')), '12345678');
    await tester.tap(find.byKey(const Key('login_entrar')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_codigo')), findsOneWidget);
    expect(find.text('Verificar'), findsOneWidget);
  });

  testWidgets('erro da API aparece num SnackBar', (tester) async {
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenThrow(const ApiException('E-mail ou senha incorretos', codigo: 'INVALID_CREDENTIALS'));
    await abrir(tester);
    await tester.enterText(find.byKey(const Key('login_email')), 'otavio@teste.com');
    await tester.enterText(find.byKey(const Key('login_senha')), 'errada');
    await tester.tap(find.byKey(const Key('login_entrar')));
    await tester.pump();
    await tester.pump();
    expect(find.text('E-mail ou senha incorretos'), findsOneWidget);
  });
}
