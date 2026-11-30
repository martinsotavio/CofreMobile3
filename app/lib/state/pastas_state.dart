import '../models/pasta.dart';
import '../services/pasta_service.dart';
import 'carregavel.dart';

class PastasState extends Carregavel {
  PastasState(this._service);
  final PastaService _service;

  List<Pasta> _itens = [];
  List<Pasta> get itens => _itens;

  Future<void> carregar() => executarCarregamento(() async => _itens = await _service.listar());

  Future<void> criar(String nome) async {
    await _service.criar(nome);
    await carregar();
  }

  Future<void> renomear(Pasta pasta, String nome) async {
    await _service.renomear(pasta.id, nome);
    await carregar();
  }

  Future<void> excluir(Pasta pasta) async {
    await _service.excluir(pasta.id);
    _itens = _itens.where((p) => p.id != pasta.id).toList();
    notifyListeners();
  }
}
