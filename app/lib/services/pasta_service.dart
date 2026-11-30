import '../core/api_client.dart';
import '../models/pasta.dart';

/// `/pastas`
class PastaService {
  PastaService(this._api);
  final ApiClient _api;

  Future<List<Pasta>> listar() async {
    final json = await _api.get('/pastas') as List;
    return json.cast<Map<String, dynamic>>().map(Pasta.fromJson).toList();
  }

  Future<Pasta> criar(String nome) async =>
      Pasta.fromJson(await _api.post('/pastas', {'nome': nome.trim()}) as Map<String, dynamic>);

  Future<Pasta> renomear(int id, String nome) async =>
      Pasta.fromJson(await _api.put('/pastas/$id', {'nome': nome.trim()}) as Map<String, dynamic>);

  /// Manda a pasta e as senhas dela para a lixeira (RN11).
  Future<void> excluir(int id) => _api.delete('/pastas/$id');
}
