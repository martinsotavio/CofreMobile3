import '../models/lixeira.dart';
import '../services/lixeira_service.dart';
import 'carregavel.dart';

class LixeiraState extends Carregavel {
  LixeiraState(this._service);
  final LixeiraService _service;

  ConteudoLixeira _conteudo = const ConteudoLixeira();
  ConteudoLixeira get conteudo => _conteudo;

  Future<void> carregar() => executarCarregamento(() async => _conteudo = await _service.listar());

  /// Devolve como o item voltou (pode ganhar "(restaurada)" ou voltar sem pasta).
  Future<Restauracao> restaurar(ItemLixeira item) async {
    final resultado = await _service.restaurar(item);
    await carregar();
    return resultado;
  }

  Future<void> excluirDeVez(ItemLixeira item) async {
    await _service.excluirDeVez(item);
    await carregar();
  }

  Future<void> esvaziar() async {
    await _service.esvaziar();
    _conteudo = const ConteudoLixeira();
    notifyListeners();
  }
}
