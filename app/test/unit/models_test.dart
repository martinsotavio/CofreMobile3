import 'package:cofre_mobile/models/ativacao_2fa.dart';
import 'package:cofre_mobile/models/credencial.dart';
import 'package:cofre_mobile/models/lixeira.dart';
import 'package:cofre_mobile/models/log_acesso.dart';
import 'package:cofre_mobile/models/pasta.dart';
import 'package:cofre_mobile/models/usuario.dart';
import 'package:flutter_test/flutter_test.dart';

import '../mocks.dart';

void main() {
  group('Usuario', () {
    test('fromJson lê os campos e o 2FA', () {
      final u = Usuario.fromJson(Json.usuario(totpAtivo: true));
      expect(u.id, 1);
      expect(u.email, 'otavio@teste.com');
      expect(u.totpAtivo, isTrue);
      expect(u.criadoEm, DateTime.utc(2026, 11, 1, 12));
    });

    test('iniciais usam primeiro e último nome', () {
      expect(Usuario.fromJson(Json.usuario()).iniciais, 'OM');
      expect(const Usuario(id: 1, nome: 'ana', email: 'a@a.com', totpAtivo: false).iniciais, 'A');
    });
  });

  group('Credencial', () {
    test('fromJson sem pasta', () {
      final c = Credencial.fromJson(Json.credencial());
      expect(c.titulo, 'Gmail');
      expect(c.pasta, isNull);
      expect(c.pastaId, isNull);
    });

    test('fromJson com pasta', () {
      final c = Credencial.fromJson(Json.credencial(pasta: {'id': 3, 'nome': 'Pessoal'}));
      expect(c.pasta, const Pasta(id: 3, nome: 'Pessoal'));
      expect(c.pastaId, 3);
    });

    test('CredencialInput converte campos vazios em null e omite senha vazia', () {
      const input = CredencialInput(titulo: '  Banco ', url: '', login: ' ', senha: '', notas: 'x', pastaId: null);
      expect(input.toJson(), {'titulo': 'Banco', 'url': null, 'login': null, 'notas': 'x', 'pastaId': null});
    });

    test('CredencialInput envia senha quando informada', () {
      const input = CredencialInput(titulo: 'Banco', senha: 's3nh@');
      expect(input.toJson()['senha'], 's3nh@');
    });
  });

  group('LogAcesso', () {
    test('converte a ação da API no enum', () {
      final log = LogAcesso.fromJson({'id': 1, 'acao': 'REVELAR', 'criadoEm': '2026-11-01T12:00:00.000Z'});
      expect(log.acao, AcaoLog.revelar);
      expect(AcaoLog.fromApi('OUTRA'), AcaoLog.desconhecida);
    });
  });

  group('ConteudoLixeira', () {
    final json = {
      'diasParaExpirar': 30,
      'pastas': [
        {
          'id': 5,
          'nome': 'Trabalho',
          'excluidoEm': '2026-11-20T00:00:00.000Z',
          'expiraEm': '2026-12-20T00:00:00.000Z',
          'criadoEm': '2026-11-01T00:00:00.000Z',
          'credenciais': [
            {'id': 1, 'titulo': 'Slack', 'login': 'eu'},
          ],
        },
      ],
      'credenciais': [
        {
          'id': 2,
          'titulo': 'Netflix',
          'login': null,
          'url': null,
          'excluidoEm': '2026-11-21T00:00:00.000Z',
          'expiraEm': '2026-12-21T00:00:00.000Z',
          'pasta': {'id': 9, 'nome': 'Streaming'},
        },
      ],
    };

    test('separa pastas e credenciais em tipos selados', () {
      final l = ConteudoLixeira.fromJson(json);
      expect(l.vazia, isFalse);
      expect(l.itens, hasLength(2));
      expect(l.itens.first, isA<PastaExcluida>());
      expect((l.itens.first as PastaExcluida).credenciais.single.titulo, 'Slack');
      final c = l.itens.last as CredencialExcluida;
      expect(c.nome, 'Netflix');
      expect(c.nomePasta, 'Streaming');
    });
  });

  group('Ativacao2fa', () {
    test('decodifica o PNG do data URL e formata o segredo', () {
      final a = Ativacao2fa.fromJson({
        'segredo': 'JBSWY3DPEHPK3PXP',
        'otpauthUrl': 'otpauth://totp/Cofre:eu?secret=JBSWY3DPEHPK3PXP',
        'qrCode': 'data:image/png;base64,iVBORw0KGgo=',
      });
      expect(a.qrCodePng.sublist(1, 4), 'PNG'.codeUnits);
      expect(a.segredoFormatado, 'JBSW Y3DP EHPK 3PXP');
    });
  });
}
