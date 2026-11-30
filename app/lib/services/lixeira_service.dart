import '../core/api_client.dart';
import '../models/lixeira.dart';

/// Resultado de restaurar um item da lixeira.
typedef Restauracao = ({String nome, bool semPasta});

/// `/lixeira`
class LixeiraService {
  LixeiraService(this._api);
  final ApiClient _api;

  Future<ConteudoLixeira> listar() async =>
      ConteudoLixeira.fromJson(await _api.get('/lixeira') as Map<String, dynamic>);

  /// Restaura e diz como o item voltou (RN13):
  /// - pasta com nome repetido volta como "Nome (restaurada)";
  /// - senha cuja pasta também está na lixeira volta sem pasta.
  Future<Restauracao> restaurar(ItemLixeira item) async {
    final json = await _api.post('${_caminho(item)}/restaurar') as Map<String, dynamic>;
    return (
      nome: (json['nome'] ?? json['titulo']) as String,
      semPasta: item is CredencialExcluida && item.nomePasta != null && json['pastaId'] == null,
    );
  }

  Future<void> excluirDeVez(ItemLixeira item) => _api.delete(_caminho(item));

  Future<void> esvaziar() => _api.delete('/lixeira');

  String _caminho(ItemLixeira item) => switch (item) {
        PastaExcluida(:final id) => '/lixeira/pastas/$id',
        CredencialExcluida(:final id) => '/lixeira/credenciais/$id',
      };
}
