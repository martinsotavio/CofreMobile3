import 'package:cofre_mobile/models/lixeira.dart';
import 'package:cofre_mobile/models/usuario.dart';
import 'package:cofre_mobile/screens/lixeira/lixeira_screen.dart';
import 'package:cofre_mobile/services/auth_service.dart';
import 'package:cofre_mobile/state/lixeira_state.dart';
import 'package:cofre_mobile/state/preferencias_state.dart';
import 'package:cofre_mobile/state/sessao_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import '../mocks.dart';

void main() {
  late MockLixeiraService service;
  final daqui30 = DateTime.now().add(const Duration(days: 30, hours: 1));

  final pasta = PastaExcluida(
    id: 1,
    nome: 'Trabalho',
    excluidoEm: DateTime.now(),
    expiraEm: daqui30,
    credenciais: const [(id: 5, titulo: 'Slack', login: null)],
  );
  final senha = CredencialExcluida(
    id: 9,
    nome: 'Netflix',
    excluidoEm: DateTime.now(),
    expiraEm: daqui30,
    login: 'eu@gmail.com',
    nomePasta: 'Lazer',
  );

  setUp(() {
    service = MockLixeiraService();
    registerFallbackValue(pasta);
  });

  Future<void> abrir(WidgetTester tester, ConteudoLixeira conteudo) async {
    when(() => service.listar()).thenAnswer((_) async => conteudo);
    final auth = MockAuthService();
    final tokens = MockTokenStorage();
    when(() => tokens.salvar(any())).thenAnswer((_) async {});
    when(() => auth.login(email: any(named: 'email'), senha: any(named: 'senha'), codigo: any(named: 'codigo')))
        .thenAnswer((_) async => LoginOk(token: 't', usuario: Usuario.fromJson(Json.usuario(totpAtivo: true))));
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
        ChangeNotifierProvider(create: (_) => LixeiraState(service)),
      ],
      child: const MaterialApp(home: LixeiraScreen()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('mostra pasta com as senhas dela, senha avulsa e prazo de 30 dias', (tester) async {
    await abrir(tester, ConteudoLixeira(pastas: [pasta], credenciais: [senha]));
    expect(find.text('Trabalho'), findsOneWidget);
    expect(find.textContaining('Pasta com 1 senha: Slack'), findsOneWidget); // RN11
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.textContaining('em Lazer'), findsOneWidget);
    expect(find.textContaining('expira em 30 dias'), findsNWidgets(2)); // RN12
  });

  testWidgets('lixeira vazia não mostra o botão Esvaziar', (tester) async {
    await abrir(tester, const ConteudoLixeira());
    expect(find.text('Esvaziar'), findsNothing);
    expect(find.text('Restaurar'), findsNothing);
  });

  testWidgets('restaurar pasta com nome repetido avisa o novo nome (RN13)', (tester) async {
    await abrir(tester, ConteudoLixeira(pastas: [pasta]));
    when(() => service.restaurar(any())).thenAnswer((_) async => (nome: 'Trabalho (restaurada)', semPasta: false));
    when(() => service.listar()).thenAnswer((_) async => const ConteudoLixeira());

    await tester.tap(find.text('Restaurar'));
    await tester.pumpAndSettle();
    expect(find.text('Restaurada como "Trabalho (restaurada)"'), findsOneWidget);
  });

  testWidgets('restaurar senha com a pasta na lixeira avisa que voltou sem pasta (RN13)', (tester) async {
    await abrir(tester, ConteudoLixeira(credenciais: [senha]));
    when(() => service.restaurar(any())).thenAnswer((_) async => (nome: 'Netflix', semPasta: true));
    when(() => service.listar()).thenAnswer((_) async => const ConteudoLixeira());

    await tester.tap(find.text('Restaurar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('restaurada sem pasta'), findsOneWidget);
  });

  testWidgets('excluir agora pede confirmação; cancelar não apaga', (tester) async {
    await abrir(tester, ConteudoLixeira(credenciais: [senha]));
    when(() => service.excluirDeVez(any())).thenAnswer((_) async {});

    await tester.tap(find.text('Excluir agora'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir definitivamente'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    verifyNever(() => service.excluirDeVez(any()));

    await tester.tap(find.text('Excluir agora'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();
    verify(() => service.excluirDeVez(senha)).called(1);
    expect(find.text('Excluída definitivamente'), findsOneWidget);
  });

  testWidgets('esvaziar confirma e limpa a tela', (tester) async {
    await abrir(tester, ConteudoLixeira(pastas: [pasta], credenciais: [senha]));
    when(() => service.esvaziar()).thenAnswer((_) async {});

    await tester.tap(find.text('Esvaziar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Esvaziar'));
    await tester.pumpAndSettle();
    verify(() => service.esvaziar()).called(1);
    expect(find.text('Lixeira esvaziada'), findsOneWidget);
    expect(find.text('Netflix'), findsNothing);
  });
}
