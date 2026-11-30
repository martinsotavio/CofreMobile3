import 'package:cofre_mobile/core/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _erroHttp(int status, Object data) {
  final req = RequestOptions(path: '/x');
  return DioException(
    requestOptions: req,
    response: Response(requestOptions: req, statusCode: status, data: data),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  test('lê { erro, codigo } da API', () {
    final e = ApiException.fromDio(_erroHttp(401, {'erro': 'Token expirado', 'codigo': 'TOKEN_EXPIRED'}));
    expect(e.mensagem, 'Token expirado');
    expect(e.codigo, 'TOKEN_EXPIRED');
    expect(e.status, 401);
    expect(e.sessaoInvalida, isTrue);
  });

  test('inclui o detalhe da validação na mensagem completa', () {
    final e = ApiException.fromDio(_erroHttp(400, {
      'erro': 'Dados inválidos',
      'codigo': 'VALIDATION_ERROR',
      'detalhes': [
        {'campo': 'url', 'mensagem': 'URL inválida'},
      ],
    }));
    expect(e.detalhes.single.campo, 'url');
    expect(e.mensagemCompleta, 'Dados inválidos: URL inválida');
    expect(e.sessaoInvalida, isFalse);
  });

  test('falha de conexão vira SEM_CONEXAO', () {
    final e = ApiException.fromDio(
      DioException(requestOptions: RequestOptions(path: '/'), type: DioExceptionType.connectionError),
    );
    expect(e.semConexao, isTrue);
  });
}
