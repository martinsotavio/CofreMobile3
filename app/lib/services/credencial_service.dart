import '../core/api_client.dart';
import '../models/credencial.dart';
import '../models/log_acesso.dart';

/// `/credenciais`: o cofre de senhas.
class CredencialService {
  CredencialService(this._api);
  final ApiClient _api;

  Future<List<Credencial>> listar({String? busca, int? pastaId}) async {
    final json = await _api.get('/credenciais', query: {
      if (busca != null && busca.trim().isNotEmpty) 'busca': busca.trim(),
      'pastaId': ?pastaId,
    }) as List;
    return json.cast<Map<String, dynamic>>().map(Credencial.fromJson).toList();
  }

  Future<Credencial> buscar(int id) async =>
      Credencial.fromJson(await _api.get('/credenciais/$id') as Map<String, dynamic>);

  Future<Credencial> criar(CredencialInput dados) async =>
      Credencial.fromJson(await _api.post('/credenciais', dados.toJson()) as Map<String, dynamic>);

  Future<Credencial> atualizar(int id, CredencialInput dados) async =>
      Credencial.fromJson(await _api.put('/credenciais/$id', dados.toJson()) as Map<String, dynamic>);

  /// Manda para a lixeira (fica 30 dias).
  Future<void> excluir(int id) => _api.delete('/credenciais/$id');

  /// Única forma de ver a senha. Fica registrado no histórico (RN09).
  Future<SenhaRevelada> revelar(int id) async {
    final j = await _api.get('/credenciais/$id/revelar') as Map<String, dynamic>;
    return (id: j['id'] as int, titulo: j['titulo'] as String, login: j['login'] as String?, senha: j['senha'] as String);
  }

  Future<List<LogAcesso>> historico(int id) async {
    final json = await _api.get('/credenciais/$id/logs') as List;
    return json.cast<Map<String, dynamic>>().map(LogAcesso.fromJson).toList();
  }
}
