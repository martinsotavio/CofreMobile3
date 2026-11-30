import 'package:cofre_mobile/core/formatters.dart';
import 'package:cofre_mobile/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('sem-arroba'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
    });

    test('senha da conta: 8 a 128 caracteres', () {
      expect(Validators.senhaConta('1234567'), isNotNull);
      expect(Validators.senhaConta('12345678'), isNull);
      expect(Validators.senhaConta('x' * 129), isNotNull);
    });

    test('código 2FA: exatamente 6 dígitos', () {
      expect(Validators.codigo2fa('12345'), isNotNull);
      expect(Validators.codigo2fa('12345a'), isNotNull);
      expect(Validators.codigo2fa('123456'), isNull);
    });

    test('URL opcional', () {
      expect(Validators.urlOpcional(''), isNull);
      expect(Validators.urlOpcional('https://site.com'), isNull);
      expect(Validators.urlOpcional('site.com'), isNotNull);
    });
  });

  test('dias restantes na lixeira', () {
    final agora = DateTime(2026, 11, 30);
    expect(Formatters.diasRestantes(DateTime(2026, 12, 10), agora: agora), 'expira em 10 dias');
    expect(Formatters.diasRestantes(DateTime(2026, 12, 1), agora: agora), 'expira em 1 dia');
    expect(Formatters.diasRestantes(DateTime(2026, 11, 30, 5), agora: agora), 'expira hoje');
  });
}
