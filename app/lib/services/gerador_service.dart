import '../core/api_client.dart';

/// Opções do gerador de senha (RN14).
typedef OpcoesGerador = ({int tamanho, bool maiusculas, bool numeros, bool simbolos});

const opcoesGeradorPadrao = (tamanho: 20, maiusculas: true, numeros: true, simbolos: true);

/// `/gerador`: a API gera a senha com fonte criptográfica.
class GeradorService {
  GeradorService(this._api);
  final ApiClient _api;

  Future<String> gerar([OpcoesGerador op = opcoesGeradorPadrao]) async {
    final json = await _api.get('/gerador', query: {
      'tamanho': op.tamanho,
      'maiusculas': '${op.maiusculas}',
      'numeros': '${op.numeros}',
      'simbolos': '${op.simbolos}',
    }) as Map<String, dynamic>;
    return json['senha'] as String;
  }
}
