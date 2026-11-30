import '../models/lixeira.dart';
import '../services/lixeira_service.dart';
import 'carregavel.dart';

class LixeiraState extends Carregavel {
  LixeiraState(this._service);
  final LixeiraService _service;

  ConteudoLixeira _conteudo = const ConteudoLixeira();
  ConteudoLixeira get conteudo => _conteudo;

  Future<void> carregar() => executarCarregamento(() async => _conteudo = await _service.listar());

  /// Devolve o nome com que o item voltou (pode ganhar "(restaurada)").
  Future<String> restaurar(ItemLixeira item) async {
    final nome = await _service.restaurar(item);
    await carregar();
    return nome;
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
