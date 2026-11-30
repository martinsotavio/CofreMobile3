import '../models/credencial.dart';
import '../models/pasta.dart';
import '../services/credencial_service.dart';
import '../services/pasta_service.dart';
import 'carregavel.dart';

/// Lista do cofre com busca e filtro por pasta.
class CofreState extends Carregavel {
  CofreState(this._credenciais, this._pastas);
  final CredencialService _credenciais;
  final PastaService _pastas;

  List<Credencial> _itens = [];
  List<Pasta> _todasPastas = [];
  String _busca = '';
  Pasta? _filtroPasta;

  List<Credencial> get itens => _itens;
  List<Pasta> get pastas => _todasPastas;
  String get busca => _busca;
  Pasta? get filtroPasta => _filtroPasta;

  Future<void> carregar() => executarCarregamento(() async {
        final (lista, pastas) = await (
          _credenciais.listar(busca: _busca, pastaId: _filtroPasta?.id),
          _pastas.listar(),
        ).wait;
        _itens = lista;
        _todasPastas = pastas;
        // a pasta do filtro pode ter sido excluída em outra aba
        if (_filtroPasta != null && !pastas.contains(_filtroPasta)) {
          _filtroPasta = null;
          _itens = await _credenciais.listar(busca: _busca);
        }
      });

  Future<void> buscar(String texto) {
    _busca = texto;
    return carregar();
  }

  Future<void> filtrarPorPasta(Pasta? pasta) {
    _filtroPasta = pasta;
    return carregar();
  }

  Future<void> excluir(int id) async {
    await _credenciais.excluir(id);
    _itens = _itens.where((c) => c.id != id).toList();
    notifyListeners();
  }
}
