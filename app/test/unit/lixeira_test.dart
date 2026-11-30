import 'package:cofre_mobile/core/api_exception.dart';
import 'package:cofre_mobile/core/formatters.dart';
import 'package:cofre_mobile/models/lixeira.dart';
import 'package:cofre_mobile/screens/lixeira/lixeira_screen.dart';
import 'package:cofre_mobile/state/lixeira_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks.dart';

/// Regras da lixeira (RN11–RN13) do lado do app.
void main() {
  final agora = DateTime(2026, 11, 30);

  final jsonLixeira = {
    'diasParaExpirar': 30,
    'pastas': [
      {
        'id': 1,
        'nome': 'Trabalho',
        'excluidoEm': '2026-11-20T12:00:00.000Z',
        'expiraEm': '2026-12-20T12:00:00.000Z',
        'credenciais': [
          {'id': 5, 'titulo': 'Slack', 'login': 'eu@empresa.com'},
          {'id': 6, 'titulo': 'Jira', 'login': null},
        ],
      },
    ],
    'credenciais': [
      {
        'id': 9,
        'titulo': 'Netflix',
        'login': 'eu@gmail.com',
        'url': null,
        'excluidoEm': '2026-11-29T12:00:00.000Z',
        'expiraEm': '2026-12-29T12:00:00.000Z',
        'pasta': {'id': 3, 'nome': 'Lazer'},
      },
    ],
  };

  group('ConteudoLixeira.fromJson', () {
    test('pasta excluída traz as senhas que foram junto (RN11)', () {
      final c = ConteudoLixeira.fromJson(jsonLixeira);
      expect(c.pastas.single.nome, 'Trabalho');
      expect(c.pastas.single.credenciais.map((e) => e.titulo), ['Slack', 'Jira']);
      expect(c.pastas.single.expiraEm, DateTime.utc(2026, 12, 20, 12));
    });

    test('senha excluída sozinha guarda o nome da pasta', () {
      final c = ConteudoLixeira.fromJson(jsonLixeira);
      expect(c.credenciais.single.nome, 'Netflix');
      expect(c.credenciais.single.nomePasta, 'Lazer');
      expect(c.itens, hasLength(2));
      expect(c.vazia, isFalse);
    });

    test('lixeira vazia', () {
      final c = ConteudoLixeira.fromJson({'pastas': [], 'credenciais': []});
      expect(c.vazia, isTrue);
      expect(c.diasParaExpirar, 30);
    });
  });

  group('Formatters.diasRestantes (RN12: 30 dias)', () {
    test('conta os dias até apagar', () {
      expect(Formatters.diasRestantes(agora.add(const Duration(days: 30)), agora: agora), 'expira em 30 dias');
      expect(Formatters.diasRestantes(agora.add(const Duration(days: 1, hours: 2)), agora: agora), 'expira em 1 dia');
    });

    test('no último dia ou vencido diz "expira hoje"', () {
      expect(Formatters.diasRestantes(agora.add(const Duration(hours: 5)), agora: agora), 'expira hoje');
      expect(Formatters.diasRestantes(agora.subtract(const Duration(days: 1)), agora: agora), 'expira hoje');
    });
  });

  group('textos da tela', () {
    test('descreverPasta lista até 3 senhas', () {
      expect(descreverPasta([]), 'Pasta vazia');
      expect(descreverPasta(['Gmail']), 'Pasta com 1 senha: Gmail');
      expect(descreverPasta(['A', 'B', 'C', 'D']), 'Pasta com 4 senhas: A, B, C…');
    });

    test('mensagemRestauracao cobre os casos da RN13', () {
      final pasta = PastaExcluida(id: 1, nome: 'Trabalho', excluidoEm: agora, expiraEm: agora);
      final senha = CredencialExcluida(id: 2, nome: 'Netflix', excluidoEm: agora, expiraEm: agora, nomePasta: 'Lazer');

      expect(mensagemRestauracao(pasta, (nome: 'Trabalho', semPasta: false)), '"Trabalho" restaurada');
      expect(mensagemRestauracao(pasta, (nome: 'Trabalho (restaurada)', semPasta: false)),
          'Restaurada como "Trabalho (restaurada)"');
      expect(mensagemRestauracao(senha, (nome: 'Netflix', semPasta: true)),
          '"Netflix" restaurada sem pasta: a pasta "Lazer" está na lixeira');
    });
  });

  group('LixeiraState', () {
    late MockLixeiraService service;
    late LixeiraState estado;
    final conteudo = ConteudoLixeira.fromJson(jsonLixeira);

    setUp(() {
      service = MockLixeiraService();
      estado = LixeiraState(service);
      registerFallbackValue(PastaExcluida(id: 0, nome: '', excluidoEm: agora, expiraEm: agora));
    });

    test('carregar preenche o conteúdo', () async {
      when(() => service.listar()).thenAnswer((_) async => conteudo);
      await estado.carregar();
      expect(estado.conteudo.itens, hasLength(2));
      expect(estado.erro, isNull);
    });

    test('erro da API vira mensagem, sem quebrar', () async {
      when(() => service.listar()).thenThrow(const ApiException('Sem conexão com o servidor'));
      await estado.carregar();
      expect(estado.erro, contains('Sem conexão'));
      expect(estado.carregando, isFalse);
    });

    test('restaurar recarrega a lista e devolve o resultado', () async {
      when(() => service.restaurar(any())).thenAnswer((_) async => (nome: 'Trabalho (restaurada)', semPasta: false));
      when(() => service.listar()).thenAnswer((_) async => const ConteudoLixeira());
      final r = await estado.restaurar(conteudo.pastas.single);
      expect(r.nome, 'Trabalho (restaurada)');
      verify(() => service.listar()).called(1);
      expect(estado.conteudo.vazia, isTrue);
    });

    test('esvaziar limpa sem precisar buscar de novo', () async {
      when(() => service.listar()).thenAnswer((_) async => conteudo);
      when(() => service.esvaziar()).thenAnswer((_) async {});
      await estado.carregar();
      await estado.esvaziar();
      expect(estado.conteudo.vazia, isTrue);
      verify(() => service.listar()).called(1);
    });
  });
}
