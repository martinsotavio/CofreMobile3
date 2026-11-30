import 'package:cofre_mobile/main.dart' as app;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'totp.dart';

/// Teste ponta a ponta contra a API real (rode a API antes: `cd backend && npm run dev`).
///
/// `flutter test integration_test --dart-define=API_URL=http://10.0.2.2:3000`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Bombeia frames até o [finder] aparecer (pumpAndSettle travaria com os spinners).
  Future<void> esperar(WidgetTester tester, Finder finder, {Duration limite = const Duration(seconds: 20)}) async {
    final fim = DateTime.now().add(limite);
    while (DateTime.now().isBefore(fim)) {
      await tester.pump(const Duration(milliseconds: 200));
      if (finder.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Não apareceu a tempo: $finder');
  }

  Future<void> sumir(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(finder, findsNothing);
  }

  Future<void> tocar(WidgetTester tester, Finder finder) async {
    FocusManager.instance.primaryFocus?.unfocus(); // fecha o teclado, que pode cobrir o botão
    await tester.pump(const Duration(milliseconds: 500));
    await esperar(tester, finder); // a tela pode estar recarregando
    await tester.ensureVisible(finder);
    // Espera transições de tela terminarem: durante a animação a rota de baixo ignora toques.
    await esperar(tester, finder.hitTestable());
    await tester.tap(finder.hitTestable());
    await tester.pump(const Duration(milliseconds: 300));
  }

  Finder aba(String nome) => find.descendant(of: find.byType(BottomNavigationBar), matching: find.text(nome));

  testWidgets('cadastro → 2FA → guardar senha → revelar → lixeira → restaurar', (tester) async {
    await const FlutterSecureStorage().deleteAll(); // começa deslogado
    final email = 'e2e${DateTime.now().millisecondsSinceEpoch}@teste.com';
    const senhaSite = 'MinhaSenha#123';

    await app.main();
    await esperar(tester, find.byKey(const Key('login_email')));

    // 1. Cadastro
    await tocar(tester, find.text('Não tem conta? Cadastre-se'));
    await esperar(tester, find.byKey(const Key('registro_nome')));
    await tester.enterText(find.byKey(const Key('registro_nome')), 'Teste E2E');
    await tester.enterText(find.byKey(const Key('registro_email')), email);
    await tester.enterText(find.byKey(const Key('registro_senha')), 'senha-forte-123');
    await tester.enterText(find.byKey(const Key('registro_confirmacao')), 'senha-forte-123');
    await tocar(tester, find.byKey(const Key('registro_cadastrar')));

    // 2. Conta nova cai no cofre sem 2FA: aparece o aviso (RN07)
    await esperar(tester, find.byType(MaterialBanner));
    expect(find.text('Seu cofre está vazio'), findsOneWidget);

    // 3. Ativar 2FA gerando o código como o app autenticador
    await tocar(tester, find.widgetWithText(TextButton, 'Ativar'));
    await esperar(tester, find.text('Ou digite a chave'));
    final segredo = tester.widget<SelectableText>(find.byType(SelectableText).first).data!;
    await tester.enterText(find.byKey(const Key('2fa_codigo')), gerarTotp(segredo));
    await tocar(tester, find.byKey(const Key('2fa_confirmar')));
    await esperar(tester, find.text('Verificação em duas etapas ativada!'));
    await sumir(tester, find.byType(MaterialBanner));

    // 4. Guardar uma senha
    await tocar(tester, find.byKey(const Key('cofre_nova')));
    await esperar(tester, find.byKey(const Key('form_titulo')));
    await tester.enterText(find.byKey(const Key('form_titulo')), 'Gmail');
    await tester.enterText(find.byKey(const Key('form_url')), 'https://mail.google.com');
    await tester.enterText(find.byKey(const Key('form_login')), 'eu@gmail.com');
    await tester.enterText(find.byKey(const Key('form_senha')), senhaSite);
    await tocar(tester, find.byKey(const Key('form_salvar')));
    await esperar(tester, find.text('Gmail'));

    // 5. Revelar a senha e conferir o histórico (RN08, RN09)
    await tocar(tester, find.text('Gmail'));
    await esperar(tester, find.byKey(const Key('detalhe_revelar')));
    expect(find.text(senhaSite), findsNothing);
    await tocar(tester, find.byKey(const Key('detalhe_revelar')));
    await esperar(tester, find.text(senhaSite));
    await esperar(tester, find.text('Senha revelada'));
    expect(find.text('Criada'), findsOneWidget);

    // 6. Excluir -> vai para a lixeira
    await tocar(tester, find.byTooltip('Excluir'));
    await esperar(tester, find.text('Excluir credencial'));
    await tocar(tester, find.widgetWithText(FilledButton, 'Excluir'));
    await esperar(tester, find.text('Seu cofre está vazio'));

    // 7. Restaurar da lixeira
    await tocar(tester, aba('Lixeira'));
    await esperar(tester, find.text('Restaurar'));
    expect(find.text('Gmail'), findsOneWidget);
    await tocar(tester, find.text('Restaurar'));
    await esperar(tester, find.text('"Gmail" restaurada'));

    // 8. Volta para o cofre
    await tocar(tester, aba('Cofre'));
    await esperar(tester, find.text('Gmail'));
  });
}
