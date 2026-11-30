import 'package:dio/dio.dart';

/// Erro de um campo devolvido pela validação (zod) da API.
typedef ErroCampo = ({String campo, String mensagem});

/// Erro padronizado da API. O servidor sempre responde `{ erro, codigo }`.
class ApiException implements Exception {
  const ApiException(this.mensagem, {this.codigo, this.status, this.detalhes = const []});

  final String mensagem;
  final String? codigo;
  final int? status;
  final List<ErroCampo> detalhes;

  /// Códigos que indicam que o token não vale mais e a sessão precisa ser encerrada.
  static const codigosSessaoInvalida = {'TOKEN_EXPIRED', 'TOKEN_INVALID', 'TOKEN_MISSING'};

  bool get sessaoInvalida => codigosSessaoInvalida.contains(codigo);
  bool get semConexao => codigo == 'SEM_CONEXAO';

  factory ApiException.fromDio(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['erro'] is String) {
      final detalhes = (data['detalhes'] as List? ?? const [])
          .whereType<Map>()
          .map((d) => (campo: '${d['campo']}', mensagem: '${d['mensagem']}'))
          .toList();
      return ApiException(
        data['erro'] as String,
        codigo: data['codigo'] as String?,
        status: e.response?.statusCode,
        detalhes: detalhes,
      );
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.connectionError =>
        const ApiException('Não foi possível conectar à API. Verifique a rede.', codigo: 'SEM_CONEXAO'),
      _ => ApiException('Erro inesperado (${e.response?.statusCode ?? e.type.name})', status: e.response?.statusCode),
    };
  }

  /// Mensagem pronta para exibir: inclui o detalhe do primeiro campo inválido, se houver.
  String get mensagemCompleta => detalhes.isEmpty ? mensagem : '$mensagem: ${detalhes.first.mensagem}';

  @override
  String toString() => 'ApiException($status, $codigo): $mensagem';
}
