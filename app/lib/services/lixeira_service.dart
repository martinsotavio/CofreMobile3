import '../core/api_client.dart';
import '../models/lixeira.dart';

/// `/lixeira`
class LixeiraService {
  LixeiraService(this._api);
  final ApiClient _api;

  Future<ConteudoLixeira> listar() async =>
      ConteudoLixeira.fromJson(await _api.get('/lixeira') as Map<String, dynamic>);

  /// Devolve o nome final: ganha " (restaurada)" se já houver pasta com o mesmo nome (RN13).
  Future<String> restaurar(ItemLixeira item) async {
    final json = await _api.post('${_caminho(item)}/restaurar') as Map<String, dynamic>;
    return (json['nome'] ?? json['titulo']) as String;
  }

  Future<void> excluirDeVez(ItemLixeira item) => _api.delete(_caminho(item));

  Future<void> esvaziar() => _api.delete('/lixeira');

  String _caminho(ItemLixeira item) => switch (item) {
        PastaExcluida(:final id) => '/lixeira/pastas/$id',
        CredencialExcluida(:final id) => '/lixeira/credenciais/$id',
      };
}
